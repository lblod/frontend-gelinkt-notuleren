import Component from '@glimmer/component';
import type { SayController } from '@lblod/ember-rdfa-editor';
import type EditorDocumentModel from 'frontend-gelinkt-notuleren/models/editor-document';
import { getCurrentBesluitRange } from '@lblod/ember-rdfa-editor-lblod-plugins/utils/decision-utils';
import { DECISION_TYPES_TO_LINK } from 'frontend-gelinkt-notuleren/utils/besluit-types';
import LinkedDecisionSelect from './linked-decision-select';
import setLinkedDecision, {
  extractLinkedDecisionUris,
} from 'frontend-gelinkt-notuleren/utils/setLinkedDecision';
import DocumentInformationTab from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/document-information/tab';
import type { BesluitTypeInstance } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-type-plugin/utils/besluit-type-instances';
import type { BesluitTypePluginOptions } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-type-plugin';
import type { BesluitTopicPluginOptions } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-topic-plugin';
import type { BesluitTargetGroupPluginOptions } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-target-group-plugin/types';
import type { LinkedDecisionOption } from './document-creator/metadata-form';

type Sig = {
  Args: {
    controller: SayController;
    editorDocument: EditorDocumentModel;
    besluitTypeOptions: BesluitTypePluginOptions;
    besluitTopicOptions: BesluitTopicPluginOptions;
    besluitTargetGroupOptions: BesluitTargetGroupPluginOptions;
  };
};

export default class AgendapointDocumentInformationTab extends Component<Sig> {
  get controller() {
    return this.args.controller;
  }

  get currentBesluitRange() {
    return getCurrentBesluitRange(this.controller);
  }

  get currentLinkedDecision() {
    if (!this.currentBesluitRange) {
      return;
    }
    return extractLinkedDecisionUris(this.controller.mainEditorState)[0];
  }

  showLinkedDecisionField = (selectedTypeInstance?: BesluitTypeInstance) => {
    return (
      selectedTypeInstance &&
      DECISION_TYPES_TO_LINK.includes(selectedTypeInstance.parent.uri)
    );
  };

  updateDocumentLinkedDecision = (
    linkedDecisionOption?: LinkedDecisionOption,
  ) => {
    this.controller.doCommand((state, dispatch) => {
      if (!dispatch) {
        return false;
      }
      const { result, transaction } = setLinkedDecision(
        state,
        linkedDecisionOption?.uri,
      );
      if (result.every((ok) => ok)) {
        dispatch(transaction);
        return true;
      }
      return false;
    });
  };

  <template>
    <DocumentInformationTab
      @controller={{@controller}}
      @requireBesluitType={{true}}
      @besluitTypeOptions={{@besluitTypeOptions}}
      @besluitTopicOptions={{@besluitTopicOptions}}
      @besluitTargetGroupOptions={{@besluitTargetGroupOptions}}
      as |DIM|
    >
      <DIM.BesluitType />
      <DIM.BesluitTopic />
      <DIM.BesluitTargetGroup />
      {{#if (this.showLinkedDecisionField DIM.selectedTypeInstance)}}
        <LinkedDecisionSelect
          @linkedDecisionUri={{this.currentLinkedDecision}}
          @updateLinkedDecision={{this.updateDocumentLinkedDecision}}
        />
      {{/if}}
    </DocumentInformationTab>
  </template>
}
