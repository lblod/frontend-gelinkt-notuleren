import Service, { service } from '@ember/service';
import fetchBesluitTypes, {
  type BesluitType,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/besluit-type-plugin/utils/fetchBesluitTypes';
import AgendapointEditorService from './editor/agendapoint';

export default class DecisionService extends Service {
  @service('editor/agendapoint')
  declare agendapointEditor: AgendapointEditorService;

  decisionTypes: BesluitType[] | null = null;

  async loadDecisionTypes() {
    const { classificatieUri, endpoint } =
      this.agendapointEditor.config.besluitType;
    if (!classificatieUri) return;

    this.decisionTypes = await fetchBesluitTypes(classificatieUri, endpoint);
  }
}
