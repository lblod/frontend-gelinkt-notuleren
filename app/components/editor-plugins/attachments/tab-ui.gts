import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import DocumentAttachments from 'frontend-gelinkt-notuleren/components/document-attachments';
import type DocumentContainerModel from 'frontend-gelinkt-notuleren/models/document-container';

export interface AttachmentDecision {
  uri: string;
  title?: string;
}

interface Sig {
  Args: {
    controller?: SayController;
    documentContainer: DocumentContainerModel;
    decisions: AttachmentDecision[];
  };
  Element: HTMLDivElement;
}

const AttachmentsTabUI = <template>
  <DocumentAttachments
    @documentContainer={{@documentContainer}}
    @decisions={{@decisions}}
  />
</template> satisfies TOC<Sig>;

export default AttachmentsTabUI;
