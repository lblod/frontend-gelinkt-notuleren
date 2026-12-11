import Service from '@ember/service';
import { service } from '@ember/service';
import type StoreService from 'frontend-gelinkt-notuleren/services/gn-store';
import type EditorDocumentModel from 'frontend-gelinkt-notuleren/models/editor-document';
import {
  DRAFT_STATUS_ID,
  PUBLISHED_STATUS_ID,
  SCHEDULED_STATUS_ID,
} from 'frontend-gelinkt-notuleren/utils/constants';

import { createArDesignQuery } from '@lblod/say-ar-design-plugin/plugin/query/ar-design-data';

export default class ArDesignLoaderService extends Service {
  @service declare store: StoreService;
  query = createArDesignQuery({
    baseUrl: '/ar-designs',
    usage: async (design) => {
      return this.store
        .query<EditorDocumentModel>('editor-document', {
          filter: {
            'includes-ar-designs': design.uri,
            'document-container': {
              'current-version': { 'includes-ar-designs': design.uri },
              status: {
                id: `${DRAFT_STATUS_ID},${SCHEDULED_STATUS_ID},${PUBLISHED_STATUS_ID}`,
              },
            },
          },
          fields: { 'editor-documents': 'uri' },
        })
        .then((docs) => docs.length);
    },
  });
}
