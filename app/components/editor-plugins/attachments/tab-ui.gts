import type { TOC } from '@ember/component/template-only';
import type SayController from '@lblod/ember-rdfa-editor/core/say-controller';

interface Sig {
  Args: {
    controller?: SayController;
  };
  Element: HTMLParagraphElement;
}

const AttachmentsTabUI = <template>
  {{! template-lint-disable no-bare-strings }}
  <p>attachments</p>
</template> satisfies TOC<Sig>;

export default AttachmentsTabUI;
