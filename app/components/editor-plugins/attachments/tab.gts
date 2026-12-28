import { AttachmentIcon } from '@appuniversum/ember-appuniversum/components/icons/attachment';
import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { EditorTab } from '@lblod/ember-rdfa-editor/components/editor-tabs';
import type IntlService from 'ember-intl/services/intl';
import type DocumentContainerModel from 'frontend-gelinkt-notuleren/models/document-container';
import type { AttachmentDecision } from 'frontend-gelinkt-notuleren/components/document-attachments';
import AttachmentsTabUI from './tab-ui';

export const attachmentsTab = ({
  intl,
  documentContainer,
  decisions,
}: {
  intl: IntlService;
  documentContainer: DocumentContainerModel;
  decisions: AttachmentDecision[];
}): EditorTab => ({
  id: 'attachments',
  title: intl.t('attachments-plugin.tab-title'),
  icon: AttachmentIcon,
  badge: () => {
    const count = documentContainer.attachments.length;
    return count > 0 ? { number: count, skin: 'action' } : undefined;
  },
  panelContent: <template>
    <AttachmentsTabUI
      @controller={{@controller}}
      @documentContainer={{documentContainer}}
      @decisions={{decisions}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
