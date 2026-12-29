import { getOwner } from '@ember/owner';
import Service, { service } from '@ember/service';
import { v4 as uuidv4 } from 'uuid';
import type IntlService from 'ember-intl/services/intl';
import { removePropertiesOfDeletedNodes } from '@lblod/ember-rdfa-editor/plugins/remove-properties-of-deleted-nodes';
import { defaultAttributeValueGeneration } from '@lblod/ember-rdfa-editor/plugins/default-attribute-value-generation';
import { rdfaInfoPlugin } from '@lblod/ember-rdfa-editor/plugins/rdfa-info';

import {
  PNode,
  ProsePlugin,
  SayController,
  Schema,
  type NodeViewConstructor,
} from '@lblod/ember-rdfa-editor';
import {
  em,
  strikethrough,
  strong,
  subscript,
  superscript,
  underline,
} from '@lblod/ember-rdfa-editor/plugins/text-style';
import {
  blockRdfaWithConfig,
  docWithConfig,
  hard_break,
  horizontal_rule,
  invisibleRdfaWithConfig,
  paragraph,
  repairedBlockWithConfig,
  text,
} from '@lblod/ember-rdfa-editor/nodes';
import {
  tableKeymap,
  tableNodes,
  tablePlugins,
} from '@lblod/ember-rdfa-editor/plugins/table';
import {
  date,
  dateView,
  codelist,
  codelist_option,
  codelistView,
  number,
  numberView,
  location,
  locationView,
  text_variable,
  textVariableView,
  person_variable,
  personVariableView,
  autofilled_variable,
  autofilledVariableView,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/variables';
import {
  legacy_codelist,
  legacyCodelistView,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/variables/legacy-codelist';
import {
  osloLocation,
  osloLocationView,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/node';
import {
  bulletListWithConfig,
  listItemWithConfig,
  orderedListWithConfig,
} from '@lblod/ember-rdfa-editor/plugins/list';
import { placeholder } from '@lblod/ember-rdfa-editor/plugins/placeholder';
import { headingWithConfig } from '@lblod/ember-rdfa-editor/plugins/heading';
import { blockquote } from '@lblod/ember-rdfa-editor/plugins/blockquote';
import { code_block } from '@lblod/ember-rdfa-editor/plugins/code';
import { image, imageView } from '@lblod/ember-rdfa-editor/plugins/image';
import {
  createInvisiblesPlugin,
  hardBreak,
  heading as headingInvisible,
  paragraph as paragraphInvisible,
} from '@lblod/ember-rdfa-editor/plugins/invisibles';
import {
  templateComment,
  templateCommentView,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/template-comments-plugin';
import {
  roadsign_regulation,
  trafficMeasureModelMigration,
  trafficSignalMigration,
} from '@lblod/say-roadsign-regulation-plugin/plugin/nodes';
import {
  link,
  linkView,
  linkPasteHandler,
} from '@lblod/ember-rdfa-editor/plugins/link';
import { highlight } from '@lblod/ember-rdfa-editor/plugins/highlight/marks/highlight';
import { color } from '@lblod/ember-rdfa-editor/plugins/color/marks/color';

import ENV from 'frontend-gelinkt-notuleren/config/environment';
import {
  regulatoryStatementNode,
  regulatoryStatementNodeView,
} from '../../editor-plugins/regulatory-statements-plugin';
import {
  GEMEENTE,
  OCMW,
} from '../../utils/bestuurseenheid-classificatie-codes';
import {
  structureWithConfig,
  structureViewWithConfig,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/structure-plugin/node';
import {
  inlineRdfaWithConfig,
  inlineRdfaWithConfigView,
} from '@lblod/ember-rdfa-editor/nodes/inline-rdfa';

import {
  mandatee_table,
  mandateeTableView,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/mandatee-table-plugin/node';

import {
  snippetPlaceholder,
  snippetPlaceholderView,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/snippet-plugin/nodes/snippet-placeholder';
import {
  snippet,
  snippetView,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/snippet-plugin/nodes/snippet';
import { BlockRDFaView } from '@lblod/ember-rdfa-editor/nodes/block-rdfa';

import { IVGR_TAGS, RMW_TAGS } from '../../config/mandatee-table-config';
import { variableAutofillerPlugin } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/plugins/autofiller';
import { emberApplication } from '@lblod/ember-rdfa-editor/plugins/ember-application';
import { EditorState, ProseParser } from '@lblod/ember-rdfa-editor';
import { htmlToDoc } from '@lblod/ember-rdfa-editor/utils/_private/html-utils';
import { citationPlugin } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/citation-plugin';
import { isRdfaAttrs } from '@lblod/ember-rdfa-editor/core/schema';
import type { TransactionCombinatorResult } from '@lblod/ember-rdfa-editor/utils/transaction-utils';
import SaySerializer from '@lblod/ember-rdfa-editor/core/say-serializer';
import { BESLUIT } from '@lblod/ember-rdfa-editor-lblod-plugins/utils/constants';
import { unwrap } from '@lblod/ember-rdfa-editor-lblod-plugins/utils/option';
import type CurrentSessionService from 'frontend-gelinkt-notuleren/services/current-session';
import configurationPerAdminUnit from '../../config/configuration-per-admin-unit';
import type BestuurseenheidClassificatieCodeModel from 'frontend-gelinkt-notuleren/models/bestuurseenheid-classificatie-code';
import type BestuurseenheidModel from 'frontend-gelinkt-notuleren/models/bestuurseenheid';
import { onChangedPlugin } from '@lblod/ember-rdfa-editor/plugins/on-changed/plugin';
import {
  insertArticleContainerAtCursor,
  insertDescriptionAtCursor,
  insertMotivationAtCursor,
  insertTitleAtCursor,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/document-validation-plugin/common-fixes';
import { documentValidationPlugin } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/document-validation-plugin';
import { documentValidationTab } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/document-validation-plugin/tab';
import { insertTab } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import { insertCitation } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/citation-plugin/insert-entry';
import { insertArticle } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/decision-plugin/insert-entry';
import { insertLmb } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/lmb-plugin/insert-entry';
import { insertLocation } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/insert-location-entry';
import { insertLpdc } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/lpdc-plugin/insert-entry';
import { insertMandateeTable } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/mandatee-table-plugin/insert-entry';
import { insertRoadsignRegulation } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/roadsign-regulation-plugin/insert-entry';
import { insertDate } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/date/insert-entry';
import { insertWorship } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/worship-plugin/insert-entry';
import { insertSnippetRdfa } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/snippet-plugin/insert-snippet-rdfa-entry';
import { insertTemplateComment } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/template-comments-plugin/insert-entry';
import type Features from 'ember-feature-flags';
import { decisionShape } from 'frontend-gelinkt-notuleren/utils/decision-shape';
import {
  isResourceAttrs,
  type ModelMigration,
  type ModelMigrationGenerator,
} from '@lblod/ember-rdfa-editor/core/rdfa-types';
import { slashCommandsPlugin } from '@lblod/ember-rdfa-editor/plugins/slash-commands/index';
import { getPlaceDescriptionActionGroups } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/contextual-actions/place-description';
import { getCodelistActionGroups } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/contextual-actions/codelist';
import type { GetContextualActionGroups } from '@lblod/ember-rdfa-editor/plugins/contextual-actions';
import type { EditorTab } from '@lblod/ember-rdfa-editor/components/editor-tabs';
import { locationModalsPlugin } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin';
import { getContextualActionGroups as locationActionsGroups } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/contextual-actions';
import { emptyBlockPlaceholder } from '@lblod/ember-rdfa-editor/plugins/empty-block-placeholder';
import { getPersonActionGroups } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/contextual-actions/person';
import { lmbModalsPlugin } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/lmb-plugin';
import {
  MEASURE_V1,
  MEASURE_V2,
} from '@lblod/say-ar-design-plugin/plugin/constants';
import type { MeasureVersion } from '@lblod/say-ar-design-plugin/plugin/types';

const removeBlankNodes: ModelMigrationGenerator = (attrs) => {
  if (
    !isResourceAttrs(attrs) ||
    !attrs.subject.startsWith('http://example.org/')
  ) {
    return false;
  }
  return {
    getAttrs: (element) => {
      const about = element.getAttribute('about');
      if (about && /^[a-zA-Z]+_[0-9]+_[0-9]+$/.test(about)) {
        // Don't match
        return false;
      }
      return attrs;
    },
  } satisfies ModelMigration;
};

export default class AgendapointEditorService extends Service {
  @service declare intl: IntlService;
  @service declare currentSession: CurrentSessionService;
  @service declare features: Features;

  get measureVersion(): MeasureVersion {
    const envVersion = ENV.measureVersion;
    if (envVersion === MEASURE_V2) {
      return MEASURE_V2;
    } else return MEASURE_V1;
  }

  get locationOptions() {
    return {
      endpoint: ENV.fallbackCodelistEndpoint,
      zonalLocationCodelistUri: ENV.zonalLocationCodelistUri,
      nonZonalLocationCodelistUri: ENV.nonZonalLocationCodelistUri,
    };
  }

  contextualActionGroupGetters = [
    getPlaceDescriptionActionGroups(this.locationOptions),
    locationActionsGroups(),
    getCodelistActionGroups(this.codelistEditOptions),
    getPersonActionGroups(this.config.lmb),
  ];

  get config() {
    const classificatie = this.currentSession.classificatie;
    const administrativeUnit = this.currentSession.group;

    const articleUriGenerator = () =>
      `http://data.lblod.info/artikels/${uuidv4()}`;
    return {
      date: {
        formats: [
          {
            label: this.intl.t('date-format.short-date'),
            key: 'short',
            dateFormat: 'dd/MM/yy',
            dateTimeFormat: 'dd/MM/yy HH:mm',
          },
          {
            label: this.intl.t('date-format.long-date'),
            key: 'long',
            dateFormat: 'EEEE dd MMMM yyyy',
            dateTimeFormat: 'PPPPp',
          },
        ],
        allowCustomFormat: true,
      },
      citation: {
        type: 'nodes',
        activeInNode(node: PNode) {
          const { attrs } = node;
          if (!isRdfaAttrs(attrs)) {
            return false;
          }
          const match = attrs.backlinks.find((bl) =>
            BESLUIT('motivering').matches(bl.predicate),
          );
          return Boolean(match);
        },
        endpoint: '/codex/sparql',
        decisionsEndpoint: ENV['publicatieEndpoint'],
        defaultDecisionsGovernmentName: administrativeUnit?.naam as string,
      },
      link: {
        interactive: true,
        rdfaAware: true,
      },
      roadsignRegulation: {
        endpoint: ENV['mowRegistryEndpoint'],
        imageBaseUrl: ENV['roadsignImageBaseUrl'],
        articleUriGenerator,
      },
      besluitType: {
        endpoint: 'https://centrale-vindplaats.lblod.info/sparql',
        classificatieUri: classificatie?.uri as string,
      },
      besluitTopic: {
        endpoint: 'https://data.vlaanderen.be/sparql',
      },
      besluitTargetGroup: {
        endpoint: 'https://centrale-vindplaats.lblod.info/sparql',
      },
      worship: {
        endpoint: 'https://data.lblod.info/sparql',
        defaultAdministrativeUnit: administrativeUnit
          ? {
              label: administrativeUnit.fullName,
              uri: administrativeUnit.uri,
            }
          : undefined,
      },

      snippet: {
        endpoint: ENV['regulatoryStatementEndpoint'] ?? '',
      },
      location: {
        defaultPointUriRoot:
          'https://publicatie.gelinkt-notuleren.vlaanderen.be/id/geometrie/',
        defaultPlaceUriRoot:
          'https://publicatie.gelinkt-notuleren.vlaanderen.be/id/plaats/',
        defaultAddressUriRoot:
          'https://publicatie.gelinkt-notuleren.vlaanderen.be/id/adres/',
        subjectTypesToLinkTo: [BESLUIT('Artikel'), BESLUIT('Besluit')],
      },
      lpdc: {
        endpoint: '/lpdc-service/doc/instantie',
      },
      mandateeTable: {
        tags: [...IVGR_TAGS, ...RMW_TAGS],
        defaultTag: IVGR_TAGS[0],
      },
      lmb: {
        endpoint: '/sparql',
        defaultAdminUnit: administrativeUnit
          ? {
              label: administrativeUnit.fullName,
              uri: administrativeUnit.uri,
            }
          : undefined,
      },
      autofilledVariable: {
        autofilledValues: administrativeUnit?.naam
          ? {
              administrativeUnit: administrativeUnit.naam,
            }
          : ({} as Record<string, string>),
      },
      insertArticle: {
        uriGenerator: articleUriGenerator,
      },
      documentValidation: {
        rules: [
          {
            shaclRule:
              'https://data.vlaanderen.be/shacl/besluit-publicatie#besluit-title-validation',
            violations: {
              'http://www.w3.org/ns/shacl#MaxCountConstraintComponent': {
                helpText: this.intl.t(
                  'document-validation.helptext.too-many-title',
                ),
              },
              'http://www.w3.org/ns/shacl#MinCountConstraintComponent': {
                action: (controller: SayController) =>
                  insertTitleAtCursor(controller, this.intl),
                buttonTitle: this.intl.t(
                  'document-validation.actions.insert-title',
                ),
              },
            },
          },
          {
            shaclRule:
              'https://data.vlaanderen.be/shacl/besluit-publicatie#besluit-description-validation',
            violations: {
              'http://www.w3.org/ns/shacl#MaxCountConstraintComponent': {
                helpText: this.intl.t(
                  'document-validation.helptext.too-many-description',
                ),
              },
              'http://www.w3.org/ns/shacl#MinCountConstraintComponent': {
                action: (controller: SayController) =>
                  insertDescriptionAtCursor(controller, this.intl),
                buttonTitle: this.intl.t(
                  'document-validation.actions.insert-description',
                ),
              },
            },
          },
          {
            shaclRule:
              'https://data.vlaanderen.be/shacl/besluit-publicatie#besluit-motivering-validation',
            violations: {
              'http://www.w3.org/ns/shacl#MaxCountConstraintComponent': {
                helpText: this.intl.t(
                  'document-validation.helptext.too-many-motivation',
                ),
              },
              'http://www.w3.org/ns/shacl#MinCountConstraintComponent': {
                action: (controller: SayController) =>
                  insertMotivationAtCursor(controller, this.intl),
                buttonTitle: this.intl.t(
                  'document-validation.actions.insert-motivation',
                ),
              },
            },
          },
          {
            shaclRule:
              'https://data.vlaanderen.be/shacl/besluit-publicatie#besluit-article-container-validation',
            violations: {
              'http://www.w3.org/ns/shacl#MaxCountConstraintComponent': {
                helpText: this.intl.t(
                  'document-validation.helptext.too-many-article-container',
                ),
              },
              'http://www.w3.org/ns/shacl#MinCountConstraintComponent': {
                action: (controller: SayController) =>
                  insertArticleContainerAtCursor(controller, this.intl),
                buttonTitle: this.intl.t(
                  'document-validation.actions.insert-article-container',
                ),
              },
            },
          },
        ],
        //We use a custom shape because we had to hide temporaly the language validation
        documentShape: decisionShape,
      },
      ...this.adminUnitConfig,
    };
  }

  get defaultMunicipality():
    | BestuurseenheidModel
    | { uri: undefined; naam: undefined } {
    const classificatie = this.currentSession
      .classificatie as BestuurseenheidClassificatieCodeModel;
    if (classificatie?.uri === GEMEENTE || classificatie?.uri === OCMW) {
      return this.currentSession.group as BestuurseenheidModel;
    } else {
      // Return empty object instead of null so can be used safely in template
      return { uri: undefined, naam: undefined };
    }
  }

  get adminUnitConfig() {
    return (
      configurationPerAdminUnit[this.defaultMunicipality.uri as string] || {
        structure: undefined,
      }
    );
  }

  get codelistEditOptions() {
    return {
      endpoint: ENV['fallbackCodelistEndpoint'],
    };
  }

  get editorTabs(): EditorTab[] {
    const entries = [
      {
        type: 'group' as const,
        title: this.intl.t('agendapoint.insert-tab.structures'),
        actions: [
          insertArticle({ intl: this.intl }),
          insertArticle({
            intl: this.intl,
            label: this.intl.t('agendapoint.insert-tab.insert-article-freely'),
            options: { insertFreely: true },
          }),
        ],
      },
      insertCitation({ config: this.config.citation }),
      insertRoadsignRegulation({ options: this.config.roadsignRegulation }),
      insertTemplateComment({ intl: this.intl }),
      insertLocation({
        config: this.config.location,
        locationTypes: ['place', 'address', 'area'],
        defaultMunicipality: this.defaultMunicipality.naam,
        insertPlaceholder: true,
      }),
      insertDate({ intl: this.intl }),
      insertLpdc({ config: this.config.lpdc }),
      insertSnippetRdfa({ config: this.config.snippet }),
    ];
    if (this.features.isEnabled('mandateeTableEditor')) {
      entries.push(
        insertMandateeTable({
          intl: this.intl,
          defaultTag: this.config.mandateeTable.defaultTag,
        }),
      );
    }
    if (this.currentSession.may('insert-editor-worship')) {
      entries.push(insertWorship({ config: this.config.worship }));
    }
    if (this.currentSession.may('insert-editor-lmb')) {
      entries.push(insertLmb({ config: this.config.lmb }));
    }
    return [
      insertTab({
        intl: this.intl,
        enableSearch: true,
        entries,
      }),
      documentValidationTab({
        config: this.config.documentValidation,
        intl: this.intl,
      }),
    ];
  }

  get locationEditOptions() {
    return {
      endpoint: ENV['fallbackCodelistEndpoint'],
      zonalLocationCodelistUri: ENV['zonalLocationCodelistUri'],
      nonZonalLocationCodelistUri: ENV['nonZonalLocationCodelistUri'],
    };
  }

  get nodeViews() {
    return (controller: SayController) => {
      return {
        regulatoryStatementNode: regulatoryStatementNodeView(controller),
        link: linkView(this.config.link)(controller),
        image: imageView(controller),
        oslo_location: osloLocationView(this.config.location)(controller),
        date: dateView(this.config.date)(controller),
        number: numberView(controller),
        text_variable: textVariableView(controller),
        location: locationView(controller),
        codelist: codelistView(controller),
        legacy_codelist: legacyCodelistView(controller),
        templateComment: templateCommentView(controller),
        inline_rdfa: inlineRdfaWithConfigView({ rdfaAware: true })(controller),
        block_rdfa: (...args: Parameters<NodeViewConstructor>) =>
          new BlockRDFaView(args, controller),

        snippet_placeholder: snippetPlaceholderView(this.config.snippet)(
          controller,
        ),
        snippet: snippetView(this.config.snippet)(controller),
        structure: structureViewWithConfig(this.config.structure)(controller),
        mandatee_table: mandateeTableView(controller),
        person_variable: personVariableView(controller),
        autofilled_variable: autofilledVariableView(controller),
      };
    };
  }

  /**
   * Get the schema and plugins for the editor.
   * @param {boolean} isHeadless - Whether this is for a headless editor, as this requires
   * different config to work correctly
   **/
  getSchemaAndPlugins(isHeadless: boolean): {
    schema: Schema;
    plugins: ProsePlugin[];
    contextualActionGroupGetters: GetContextualActionGroups;
  } {
    const schema = new Schema({
      nodes: {
        doc: docWithConfig({ rdfaAware: true }),
        paragraph,
        repaired_block: repairedBlockWithConfig({ rdfaAware: true }),
        structure: structureWithConfig(this.config.structure),
        list_item: listItemWithConfig({ enableHierarchicalList: true }),
        ordered_list: orderedListWithConfig({ enableHierarchicalList: true }),
        bullet_list: bulletListWithConfig({ enableHierarchicalList: true }),
        placeholder,
        ...tableNodes({ tableGroup: 'block', cellContent: 'block+' }),
        date: date(this.config.date),
        regulatoryStatementNode,
        templateComment,
        text_variable,
        number,
        oslo_location: osloLocation(this.config.location),
        location,
        codelist,
        codelist_option,
        legacy_codelist,
        roadsign_regulation,
        mandatee_table,
        heading: headingWithConfig({ rdfaAware: false }),
        blockquote,
        snippet_placeholder: snippetPlaceholder(this.config.snippet),
        snippet: snippet(this.config.snippet),
        horizontal_rule,
        code_block,
        text,
        image,
        hard_break,
        block_rdfa: blockRdfaWithConfig({
          rdfaAware: true,
          modelMigrations: [trafficMeasureModelMigration],
        }),
        invisible_rdfa: invisibleRdfaWithConfig({
          rdfaAware: true,
          modelMigrations: [removeBlankNodes],
        }),
        inline_rdfa: inlineRdfaWithConfig({
          rdfaAware: true,
          modelMigrations: [trafficSignalMigration, removeBlankNodes],
        }),
        link: link(this.config.link),
        person_variable,
        autofilled_variable,
      },
      marks: {
        em,
        strong,
        underline,
        strikethrough,
        subscript,
        superscript,
        highlight,
        color,
      },
    });

    const plugins = [
      ...tablePlugins,
      tableKeymap,
      citationPlugin(this.config.citation),
      createInvisiblesPlugin(
        [hardBreak, paragraphInvisible, headingInvisible],
        {
          shouldShowInvisibles: false,
        },
      ),
      linkPasteHandler(schema.nodes.link),
      documentValidationPlugin(this.config.documentValidation),

      emberApplication({ application: unwrap(getOwner(this)) }),
      slashCommandsPlugin({
        intl: this.intl,
        getGroups: this.contextualActionGroupGetters,
      }),
      locationModalsPlugin(),
      emptyBlockPlaceholder(),
      lmbModalsPlugin(),
    ];

    // The autofiller plugin messes with the headless editor by appending a transaction just
    // before the desired transactions run, meaning that the transactions are attempted to be
    // applied to a different state than intended.
    if (!isHeadless) {
      plugins.push(variableAutofillerPlugin(this.config.autofilledVariable));
    }

    return {
      schema,
      plugins,
      contextualActionGroupGetters: this.contextualActionGroupGetters,
    };
  }

  getState = (html: string) => {
    const { schema, plugins } = this.getSchemaAndPlugins(true);
    const parser = ProseParser.fromSchema(schema);
    const doc = htmlToDoc(html, {
      schema: schema,
      parser,
    });

    const state = EditorState.create({
      doc,
      // We need to configure some additional (default) plugins for the headless editor
      // (they are already configured by default on the headful one)
      plugins: [
        defaultAttributeValueGeneration([
          {
            attribute: '__guid',
            generator() {
              return uuidv4();
            },
          },
          {
            attribute: '__rdfaId',
            generator() {
              return uuidv4();
            },
          },
        ]),
        removePropertiesOfDeletedNodes(),
        rdfaInfoPlugin(),
        onChangedPlugin,
        ...plugins,
      ],
    });
    return state;
  };

  /**
   * Use a headless prosemirror instance to load the given HTML and pass back the result of running
   * the callback on that editor state
   */
  extractFromDocumentHeadlessly = <R = void>(
    html: string,
    callback: (state: EditorState) => R,
  ): R => {
    const state = this.getState(html);
    return callback(state);
  };

  // TODO ideally this function would be pulled into the editor. This way it could be unified with
  // the copy that exists in embeddable. This would require ideally passing in the schema and
  // plugins, but it could also be getState() that is passed in.
  /**
   * Use a headless prosemirror instance to load the given HTML, pass the state to the generator to
   * produce some transactions, then apply those transactions to the instance and pass back the
   * resulting HTML
   */
  processDocumentHeadlessly = (
    html: string,
    transactionGenerator: (
      state: EditorState,
    ) => TransactionCombinatorResult<boolean>,
  ): string => {
    let state = this.getState(html);
    const combResult = transactionGenerator(state);
    if (combResult.result.every((ok) => ok)) {
      state = state.applyTransaction(combResult.transaction).state;
    }
    const serializer = SaySerializer.fromSchema(state.schema, () => state);
    const div = document.createElement('div');
    const doc = serializer.serializeNode(state.doc, undefined);
    div.appendChild(doc);

    return div.innerHTML;
  };
}
