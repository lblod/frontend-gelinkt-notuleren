import Component from '@glimmer/component';
import { task } from 'ember-concurrency';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { trackedFunction } from 'reactiveweb/function';
import { REGULATORY_TYPE_ID } from 'frontend-gelinkt-notuleren/utils/constants';

export default class DocumentAttachmentsComponent extends Component {
  constructor(...args) {
    super(...args);
    this.store.findRecord('concept', REGULATORY_TYPE_ID);
  }

  @service store;
  @service intl;
  @tracked decisions;
  regulatoryTypeId = REGULATORY_TYPE_ID;

  attachmentData = trackedFunction(this, async () => {
    return this.args.documentContainer.attachments;
  });

  get attachments() {
    return this.attachmentData.value ?? [];
  }

  updateAttachmentIsRegulatory = task(async (attachment, isRegulatory) => {
    if (!isRegulatory) {
      attachment.type = null;
    } else {
      const concept = await this.store.findRecord(
        'concept',
        REGULATORY_TYPE_ID,
      );
      attachment.type = concept;
    }
    await attachment.save();
  });

  onSelectDecision = task(async (attachment, event) => {
    const selectedId = event.target.value;
    attachment.decision = selectedId;
    await attachment.save();
  });

  uploadedAttachement = task(async (fileId) => {
    const file = await this.store.findRecord('file', fileId);
    const documentContainer = await this.args.documentContainer;
    const newAttachment = await this.store.createRecord('attachment');

    newAttachment.file = file;
    newAttachment.documentContainer = documentContainer;
    if (this.args.decisions.length === 1) {
      newAttachment.decision = this.args.decisions[0].uri;
    }

    await newAttachment.save();
  });

  deleteAttachment = task(async (attachment) => {
    const file = await attachment.file;
    file.destroyRecord();
    await attachment.destroyRecord();
  });
}
