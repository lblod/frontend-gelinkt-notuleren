import StandardTemplateCard from '@lblod/ember-rdfa-editor-lblod-plugins/components/standard-template-plugin/card';
import type StandardTemplate from '@lblod/ember-rdfa-editor-lblod-plugins/models/template';
import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';

export const insertStandardTemplates = (
  templates: StandardTemplate[],
): InsertPaneAction => ({
  type: 'action' as const,
  keywords: ['sjabloon', 'template'],
  customComponent: <template>
    <ul class='au-c-list au-c-list--vertical au-c-list--divider'>
      <StandardTemplateCard
        @controller={{@controller}}
        @templates={{templates}}
      />
    </ul>
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
