import Component from '@glimmer/component';
import { action } from '@ember/object';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
// @ts-expect-error No types
import applyDevTools from 'prosemirror-dev-tools';
import { modifier } from 'ember-modifier';
import type Features from 'ember-feature-flags';
import { firefoxCursorFix } from '@lblod/ember-rdfa-editor/plugins/firefox-cursor-fix';
import { lastKeyPressedPlugin } from '@lblod/ember-rdfa-editor/plugins/last-key-pressed';
import recreateUuidsOnPaste from '@lblod/ember-rdfa-editor/plugins/recreateUuidsOnPaste';
import { chromeHacksPlugin } from '@lblod/ember-rdfa-editor/plugins/chrome-hacks-plugin';
import {
  editableNodePlugin,
  getActiveEditableNode,
} from '@lblod/ember-rdfa-editor/plugins/_private/editable-node';
import EditorContainer from '@lblod/ember-rdfa-editor/components/editor-container';
import Editor from '@lblod/ember-rdfa-editor/components/editor';
import Sidebar from '@lblod/ember-rdfa-editor/components/sidebar';
import ResponsiveToolbar from '@lblod/ember-rdfa-editor/components/responsive-toolbar';

import NodeControlsCard from '@lblod/ember-rdfa-editor/components/_private/node-controls/card';
import DocImportedResourceEditorCard from '@lblod/ember-rdfa-editor/components/_private/doc-imported-resource-editor/card';
import ImportedResourceLinkerCard from '@lblod/ember-rdfa-editor/components/_private/imported-resource-linker/card';
import ExternalTripleEditorCard from '@lblod/ember-rdfa-editor/components/_private/external-triple-editor/card';
import RelationshipEditorCard from '@lblod/ember-rdfa-editor/components/_private/relationship-editor/card';
import {
  combineConfigs,
  documentConfig,
  lovConfig,
} from '@lblod/ember-rdfa-editor/components/_private/relationship-editor/configs';
import AttributeEditor from '@lblod/ember-rdfa-editor/components/_private/attribute-editor';
import DebugInfo from '@lblod/ember-rdfa-editor/components/_private/debug-info';

import type {
  NodeViewConstructor,
  Plugin,
  SayController,
  Schema,
} from '@lblod/ember-rdfa-editor';
import TextStyleSubscript from '@lblod/ember-rdfa-editor/components/plugins/text-style/subscript';
import TextStyleSuperscript from '@lblod/ember-rdfa-editor/components/plugins/text-style/superscript';
import TextStyleHighlight from '@lblod/ember-rdfa-editor/components/plugins/text-style/highlight';
import TextStyleColor from '@lblod/ember-rdfa-editor/components/plugins/text-style/color';
import IndentationMenu from '@lblod/ember-rdfa-editor/components/plugins/indentation/indentation-menu';
import LinkMenu from '@lblod/ember-rdfa-editor/components/plugins/link/link-menu';
import ImageInsertMenu from '@lblod/ember-rdfa-editor/components/plugins/image/insert-menu';
import TableMenu from '@lblod/ember-rdfa-editor/components/plugins/table/table-menu';
import HeadingMenu from '@lblod/ember-rdfa-editor/components/plugins/heading/heading-menu';
import AlignmentMenu from '@lblod/ember-rdfa-editor/components/plugins/alignment/alignment-menu';
import { type Option } from '@lblod/ember-rdfa-editor-lblod-plugins/utils/option';
import type EditorDocumentModel from 'frontend-gelinkt-notuleren/models/editor-document';
import type { Context } from 'frontend-gelinkt-notuleren/config/editor-document-default-context';
// @ts-expect-error no types yet
import ToolbarList from 'frontend-gelinkt-notuleren/components/toolbar/list';
// @ts-expect-error no types yet
import ToolbarStyling from 'frontend-gelinkt-notuleren/components/toolbar/styling';
// @ts-expect-error no types yet
import ToolbarHistory from 'frontend-gelinkt-notuleren/components/toolbar/history';
import AuBodyContainer from '@appuniversum/ember-appuniversum/components/au-body-container';
import AuLoader from '@appuniversum/ember-appuniversum/components/au-loader';
import t from 'ember-intl/helpers/t';
import { hash } from '@ember/helper';
import HtmlEditorMenu from '@lblod/ember-rdfa-editor/components/plugins/html-editor/menu';
import ToolbarDropdown from '@lblod/ember-rdfa-editor/components/toolbar/dropdown';
import FormatTextIcon from '@lblod/ember-rdfa-editor/components/icons/format-text';
import { PlusIcon } from '@appuniversum/ember-appuniversum/components/icons/plus';
import { ThreeDotsIcon } from '@appuniversum/ember-appuniversum/components/icons/three-dots';
import FormattingToggle from '@lblod/ember-rdfa-editor/components/plugins/formatting/formatting-toggle';
import { restartableTask, timeout } from 'ember-concurrency';
import type {
  OptionGeneratorConfig,
  PredicateOptionGeneratorArgs,
  TargetOptionGeneratorArgs,
} from '@lblod/ember-rdfa-editor/components/_private/relationship-editor/types';
import ContextualActionsContainer from '@lblod/ember-rdfa-editor/components/plugins/contextual-actions/container';
import type { GetContextualActionGroups } from '@lblod/ember-rdfa-editor/plugins/contextual-actions';
import type { EditorTab } from '@lblod/ember-rdfa-editor/components/editor-tabs';
import { devToolsTab } from '@lblod/ember-rdfa-editor/plugins/dev-tools/tab';
import { not } from 'ember-truth-helpers';

interface Sig {
  Args: {
    editorDocument?: Option<EditorDocumentModel>;
    prefix?: Context['prefix'];
    rdfaEditorInit?: (controller: SayController) => void;
    // TODO should this be PluginConfig[]?
    plugins?: Plugin[];
    schema: Schema;
    nodeViews?: (
      controller: SayController,
    ) => Record<string, NodeViewConstructor>;
    typeOfWrappingDiv?: string;
    busy?: boolean;
    busyText?: string;
    shouldEditRdfa?: boolean;
    property?: string;
    contextualActionGroupGetters?: GetContextualActionGroups;
    editorTabs?: EditorTab[];
  };
  Blocks: {
    toolbar: [{ controller: SayController }];
    sidebarCollapsible: [{ controller: SayController }];
    sidebar: [{ controller: SayController }];
  };
}

export default class RdfaEditorContainerComponent extends Component<Sig> {
  @service declare features: Features;
  @tracked controller?: SayController;
  @tracked ready = false;

  /**
   * this is a workaround because emberjs does not allow us to assign the prefix attribute in the template
   * see https://github.com/emberjs/ember.js/issues/19369
   */
  setUpPrefixAttr = modifier((element) => {
    element.setAttribute(
      'prefix',
      this.prefixToAttrString(this.documentContext.prefix),
    );
    this.ready = true;
    return () => {
      this.ready = false;
    };
  });

  get plugins(): Plugin[] {
    const plugins = this.args.plugins || [];
    return plugins
      .concat(
        firefoxCursorFix(),
        lastKeyPressedPlugin,
        chromeHacksPlugin(),
        editableNodePlugin(),
        recreateUuidsOnPaste,
      )
      .filter((nullCheck) => nullCheck);
  }

  get schema() {
    return this.args.schema;
  }

  get nodeViews() {
    return this.args.nodeViews;
  }

  get documentContext(): Context {
    if (this.args.editorDocument) {
      try {
        // TODO should validate this
        return JSON.parse(this.args.editorDocument.context ?? '') as Context;
      } catch (e) {
        console.warn(
          'Error encountered during parsing of document context. ' +
            'Reverting to default context.',
          e,
        );
      }
    }
    return {
      prefix: this.args.prefix ?? {},
      typeof: '',
      vocab: '',
    };
  }

  get vocab() {
    return this.documentContext['vocab'];
  }

  get activeNode() {
    if (this.controller) {
      return getActiveEditableNode(this.controller.activeEditorState);
    }
    return null;
  }

  @action
  rdfaEditorInit(editor: SayController) {
    if (this.features.isEnabled('prosemirror-dev-tools')) {
      // eslint-disable-next-line @typescript-eslint/no-unsafe-call
      applyDevTools(editor.mainEditorView);
    }
    if (this.args.rdfaEditorInit) {
      this.args.rdfaEditorInit(editor);
    }
    this.controller = editor;
  }

  prefixToAttrString(prefix: Context['prefix']) {
    let attrString = '';
    Object.keys(prefix).forEach((key) => {
      const uri = prefix[key];
      attrString += `${key}: ${uri} `;
    });
    return attrString;
  }

  get optionGeneratorConfig(): OptionGeneratorConfig | undefined {
    if (this.controller) {
      return combineConfigs(documentConfig(this.controller), lovConfig());
    }
  }

  subjectOptionGeneratorTask = restartableTask(
    async (args?: TargetOptionGeneratorArgs) => {
      await timeout(200);
      const result = (await this.optionGeneratorConfig?.subjects?.(args)) ?? [];
      return result;
    },
  );
  predicateOptionGeneratorTask = restartableTask(
    async (args?: PredicateOptionGeneratorArgs) => {
      await timeout(200);
      const result =
        (await this.optionGeneratorConfig?.predicates?.(args)) ?? [];
      return result;
    },
  );
  objectOptionGeneratorTask = restartableTask(
    async (args?: TargetOptionGeneratorArgs) => {
      await timeout(200);
      const result = (await this.optionGeneratorConfig?.objects?.(args)) ?? [];
      return result;
    },
  );

  optionGeneratorConfigTaskified: OptionGeneratorConfig = {
    subjects: this.subjectOptionGeneratorTask.perform.bind(this),
    predicates: this.predicateOptionGeneratorTask.perform.bind(this),
    objects: this.objectOptionGeneratorTask.perform.bind(this),
  };

  get contextualActionGroupGetters() {
    return this.args.contextualActionGroupGetters ?? [];
  }

  get editorTabs() {
    const tabs = [...(this.args.editorTabs ?? [])];
    if (this.args.shouldEditRdfa) {
      tabs.push(this.devToolsTab);
    }
    return tabs;
  }

  get hasEditorTabs() {
    return Boolean(this.args.editorTabs);
  }

  get devToolsTab() {
    return devToolsTab({
      optionGeneratorConfig: this.optionGeneratorConfigTaskified,
    });
  }

  <template>
    <AuBodyContainer
      {{!@glint-expect-error glint doesn't know about rdfa (yet)}}
      vocab={{this.vocab}}
      {{this.setUpPrefixAttr}}
      {{!@glint-expect-error glint doesn't know about rdfa (yet)}}
      typeof='{{@typeOfWrappingDiv}}'
      {{!@glint-expect-error glint doesn't know about rdfa (yet)}}
      property='{{@property}}'
      {{!@glint-expect-error glint doesn't know about rdfa (yet)}}
      resource='#'
    >
      {{#if @busy}}
        <div class='au-c-scanner'>
          <div class='au-c-scanner__text'>
            <AuLoader>{{if
                @busyText
                @busyText
                (t 'rdfa-editor-container.default-busy-text')
              }}
            </AuLoader>
          </div>
          <span class='au-c-scanner__bar'></span>
        </div>
      {{/if}}
      {{#if this.ready}}
        <EditorContainer
          @controller={{this.controller}}
          @editorOptions={{hash
            showPaper=true
            showToolbarBottom=false
            showSidebarLeft=this.hasEditorTabs
            showSidebarRight=(not this.hasEditorTabs)
          }}
        >
          <:toolbar as |container|>
            <ResponsiveToolbar>
              <:main as |Tb|>
                <Tb.Group>
                  <ToolbarHistory @controller={{container.controller}} />
                </Tb.Group>
                <div class='rdfa-editor-container__small-screen'>
                  <Tb.Group>
                    <ToolbarDropdown
                      @icon={{FormatTextIcon}}
                      @direction='horizontal'
                      @title={{t 'rdfa-editor-container.toolbar.format-text'}}
                      as |Menu|
                    >
                      <ToolbarStyling
                        @controller={{container.controller}}
                        @onActivate={{Menu.closeDropdown}}
                      />
                      <TextStyleSuperscript
                        @controller={{container.controller}}
                        @onActivate={{Menu.closeDropdown}}
                      />
                      <TextStyleSubscript
                        @controller={{container.controller}}
                        @onActivate={{Menu.closeDropdown}}
                      />
                      <HeadingMenu
                        @controller={{container.controller}}
                        @onActivate={{Menu.closeDropdown}}
                      />
                    </ToolbarDropdown>
                    <TextStyleColor
                      @controller={{container.controller}}
                      @defaultColor='#000000'
                    />
                    <TextStyleHighlight
                      @controller={{container.controller}}
                      @defaultColor='#FFEA00'
                    />
                  </Tb.Group>
                </div>
                <div class='rdfa-editor-container__big-screen'>
                  <Tb.Group>
                    <ToolbarStyling @controller={{container.controller}} />
                    <TextStyleSuperscript
                      @controller={{container.controller}}
                    />
                    <TextStyleSubscript @controller={{container.controller}} />
                    <HeadingMenu @controller={{container.controller}} />
                    <TextStyleColor
                      @controller={{container.controller}}
                      @defaultColor='#000000'
                    />
                    <TextStyleHighlight
                      @controller={{container.controller}}
                      @defaultColor='#FFEA00'
                    />
                  </Tb.Group>
                </div>
                <Tb.Group>
                  <TableMenu @controller={{container.controller}} />
                </Tb.Group>
                <Tb.Group>
                  <ToolbarList @controller={{container.controller}} />
                </Tb.Group>
                <Tb.Group>
                  <AlignmentMenu @controller={{container.controller}} />
                </Tb.Group>
                <Tb.Group>
                  <IndentationMenu @controller={{container.controller}} />
                </Tb.Group>
                <div class='rdfa-editor-container__small-screen'>
                  <Tb.Group>

                    <ToolbarDropdown
                      @icon={{PlusIcon}}
                      @direction='horizontal'
                      @title={{t 'rdfa-editor-container.toolbar.insert'}}
                      as |Menu|
                    >
                      <LinkMenu
                        @controller={{container.controller}}
                        @onActivate={{Menu.closeDropdown}}
                      />
                      <ImageInsertMenu
                        @controller={{container.controller}}
                        @onActivate={{Menu.closeDropdown}}
                      />
                    </ToolbarDropdown>
                  </Tb.Group>
                </div>
                <div class='rdfa-editor-container__big-screen'>
                  <Tb.Group>
                    <LinkMenu @controller={{container.controller}} />
                    <ImageInsertMenu @controller={{container.controller}} />
                  </Tb.Group>
                </div>
              </:main>
              <:side as |Tb|>
                {{yield (hash controller=container.controller) to='toolbar'}}
                <Tb.Group>
                  <ToolbarDropdown
                    @icon={{ThreeDotsIcon}}
                    @direction='horizontal'
                    @title={{t 'rdfa-editor-container.toolbar.more'}}
                    as |Menu|
                  >
                    <HtmlEditorMenu
                      @controller={{container.controller}}
                      @onActivate={{Menu.closeDropdown}}
                    />
                    <FormattingToggle @controller={{container.controller}} />
                  </ToolbarDropdown>

                </Tb.Group>
              </:side>
            </ResponsiveToolbar>
          </:toolbar>
          <:default>
            <Editor
              @plugins={{this.plugins}}
              @schema={{this.schema}}
              @nodeViews={{this.nodeViews}}
              @rdfaEditorInit={{this.rdfaEditorInit}}
              @notificationToaster={{false}}
            />
            {{#if this.controller}}
              <ContextualActionsContainer
                @controller={{this.controller}}
                @getGroups={{this.contextualActionGroupGetters}}
              />
            {{/if}}
          </:default>
          <:sidebarLeft as |container|>
            {{#if this.hasEditorTabs}}
              <Sidebar
                @useNew={{true}}
                @controller={{container.controller}}
                @tabs={{this.editorTabs}}
                @panelPlacement='right'
              />
            {{/if}}
          </:sidebarLeft>
          <:sidebarRight as |container|>
            {{#unless this.hasEditorTabs}}
              <Sidebar as |Sidebar|>
                {{#if (has-block 'sidebarCollapsible')}}
                  <Sidebar.Collapsible
                    @title={{t 'utils.insert'}}
                    @expanded={{true}}
                  >
                    {{yield
                      (hash controller=container.controller)
                      to='sidebarCollapsible'
                    }}
                  </Sidebar.Collapsible>
                {{/if}}
                {{yield (hash controller=container.controller) to='sidebar'}}
                {{#if @shouldEditRdfa}}
                  <div
                    class='au-u-flex au-u-flex--column au-u-flex--spaced-tiny'
                  >
                    {{#if this.activeNode}}
                      <NodeControlsCard
                        @node={{this.activeNode}}
                        @controller={{container.controller}}
                      />
                      <RelationshipEditorCard
                        @node={{this.activeNode}}
                        @controller={{container.controller}}
                        @optionGeneratorConfig={{this.optionGeneratorConfigTaskified}}
                      />
                      <DocImportedResourceEditorCard
                        @controller={{container.controller}}
                        @optionGeneratorConfig={{this.optionGeneratorConfigTaskified}}
                      />
                      <ImportedResourceLinkerCard
                        @node={{this.activeNode}}
                        @controller={{container.controller}}
                      />
                      <ExternalTripleEditorCard
                        @node={{this.activeNode}}
                        @controller={{container.controller}}
                      />
                      <DebugInfo @node={{this.activeNode}} />
                      <AttributeEditor
                        @node={{this.activeNode}}
                        @controller={{container.controller}}
                      />
                    {{/if}}
                  </div>
                {{/if}}
              </Sidebar>
            {{/unless}}
          </:sidebarRight>
        </EditorContainer>
      {{/if}}
    </AuBodyContainer>
  </template>
}
