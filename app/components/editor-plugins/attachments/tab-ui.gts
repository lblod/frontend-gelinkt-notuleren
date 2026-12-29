import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { task } from 'ember-concurrency';
import perform from 'ember-concurrency/helpers/perform';
import t from 'ember-intl/helpers/t';
import { eq } from 'ember-truth-helpers';
import AuAlert from '@appuniversum/ember-appuniversum/components/au-alert';
import AuButton from '@appuniversum/ember-appuniversum/components/au-button';
import AuFileUpload from '@appuniversum/ember-appuniversum/components/au-file-upload';
import AuLabel from '@appuniversum/ember-appuniversum/components/au-label';
import AuToolbar from '@appuniversum/ember-appuniversum/components/au-toolbar';
import AuToggleSwitch from '@appuniversum/ember-appuniversum/components/au-toggle-switch';
import PowerSelect from 'ember-power-select/components/power-select';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import { REGULATORY_TYPE_ID } from 'frontend-gelinkt-notuleren/utils/constants';
import type AttachmentModel from 'frontend-gelinkt-notuleren/models/attachment';
import type ConceptModel from 'frontend-gelinkt-notuleren/models/concept';
import type DocumentContainerModel from 'frontend-gelinkt-notuleren/models/document-container';
import type FileModel from 'frontend-gelinkt-notuleren/models/file';
import type StoreService from 'frontend-gelinkt-notuleren/services/gn-store';

export interface AttachmentDecision {
  uri: string;
  title?: string;
}

interface AttachmentsTabUISignature {
  Args: {
    controller?: SayController;
    documentContainer: DocumentContainerModel;
    decisions: AttachmentDecision[];
  };
  Element: HTMLDivElement;
}

export default class AttachmentsTabUI extends Component<AttachmentsTabUISignature> {
  @service declare store: StoreService;

  @tracked attachments?: AttachmentModel[];

  constructor(owner: unknown, args: AttachmentsTabUISignature['Args']) {
    super(owner, args);
    void this.fetchAttachments.perform();
  }

  updateAttachmentIsRegulatory = task(
    async (attachment: AttachmentModel, isRegulatory: boolean) => {
      if (!isRegulatory) {
        attachment.set('type', null);
      } else {
        const concept = await this.store.findRecord<ConceptModel>(
          'concept',
          REGULATORY_TYPE_ID,
        );
        attachment.set('type', concept);
      }
      await attachment.save();
    },
  );

  onSelectDecision = task(
    async (attachment: AttachmentModel, decision?: AttachmentDecision) => {
      attachment.decision = decision?.uri ?? '';
      await attachment.save();
    },
  );

  fetchAttachments = task(async () => {
    this.attachments = await this.store.query<AttachmentModel>('attachment', {
      'page[size]': 100,
      'filter[document-container][:id:]': this.args.documentContainer.id,
      include: ['type'],
    });
  });

  uploadedAttachment = task(async (fileId: number) => {
    const file = await this.store.findRecord<FileModel>('file', fileId);
    const documentContainer = this.args.documentContainer;
    const newAttachment = this.store.createRecord<AttachmentModel>(
      'attachment',
      {},
    );

    newAttachment.set('file', file);
    newAttachment.set('documentContainer', documentContainer);
    if (this.args.decisions.length === 1) {
      newAttachment.decision = this.args.decisions[0]?.uri;
    }

    await newAttachment.save();

    //there has to be a better way to do this
    await this.fetchAttachments.perform();
  });

  deleteAttachment = task(async (attachment: AttachmentModel) => {
    const file = await attachment.file;
    await attachment.destroyRecord();
    await file?.destroyRecord();
  });

  getSelectedDecision = (attachment: AttachmentModel) =>
    this.args.decisions.find(
      (decision) => decision.uri === attachment.decision,
    );

  decisionSelectId = (attachment: AttachmentModel) =>
    `attachment-decision-${attachment.id}`;

  get hasAttachments() {
    return !!this.attachments?.length;
  }

  <template>
    <div class='au-o-box au-o-box--small'>
      <AuFileUpload
        @title={{t 'attachments.attach'}}
        @helpTextDragDrop={{t 'attachments.drag'}}
        @endPoint='/files'
        @onFinishUpload={{perform this.uploadedAttachment}}
        @maxFileSizeMB={{1024}}
        @multiple={{true}}
      />
    </div>

    {{#if this.hasAttachments}}
      <div class='attachments-tab--attachment-container'>
        {{#each this.attachments as |attachment|}}
          <div class='attachments-tab--attachment'>
            {{#let attachment.file.content as |file|}}
              {{#if file}}
                <div
                  class='au-u-flex au-u-flex--between au-u-flex--vertical-center au-u-margin-bottom-tiny'
                >
                  <span class='au-u-flex au-u-flex--spaced-tiny'>
                    <a
                      href={{file.downloadLink}}
                      target='_blank'
                      rel='noopener noreferrer'
                      class='au-c-link'
                    >
                      {{file.name}}
                    </a>
                    <span class='au-u-muted'>({{file.humanReadableSize}})</span>
                  </span>
                  <AuButton
                    @skin='link'
                    @alert={{true}}
                    @icon='bin'
                    @hideText={{true}}
                    {{on 'click' (perform this.deleteAttachment attachment)}}
                  >
                    {{t 'attachments.delete'}}
                  </AuButton>
                </div>
              {{/if}}
            {{/let}}
            <AuLabel for={{this.decisionSelectId attachment}}>
              {{t 'attachments.decision'}}
            </AuLabel>
            <PowerSelect
              id={{this.decisionSelectId attachment}}
              @options={{@decisions}}
              @selected={{this.getSelectedDecision attachment}}
              @onChange={{perform this.onSelectDecision attachment}}
              @allowClear={{true}}
              @placeholder={{t 'attachments.type-placeholder'}}
              class='au-u-1-1'
              as |decision|
            >
              {{decision.title}}
            </PowerSelect>
            <AuLabel class='au-u-margin-top-small'>{{t
                'attachments.type'
              }}</AuLabel>
            <AuToggleSwitch
              @checked={{eq attachment.type.id REGULATORY_TYPE_ID}}
              @onChange={{perform this.updateAttachmentIsRegulatory attachment}}
            >
              {{t 'attachments.regulatory'}}
            </AuToggleSwitch>
          </div>
        {{/each}}
      </div>
    {{/if}}

    {{#unless @decisions.length}}
      <AuToolbar @border='top' @nowrap={{true}} @size='small'>
        <AuAlert
          @icon='alert-triangle'
          @title={{t 'attachments.no-decisions-found'}}
          @skin='warning'
          class='au-u-margin-bottom-none au-u-1-1'
        >
          <p>{{t 'attachments.decision-required'}}</p>
        </AuAlert>
      </AuToolbar>
    {{/unless}}
  </template>
}
