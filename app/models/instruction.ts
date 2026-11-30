import Model, { attr } from '@ember-data/model';
import type { Type } from '@warp-drive/core-types/symbols';

export default class Instruction extends Model {
  declare [Type]: 'instruction';

  @attr('string') declare uri: string;
  @attr('string') declare value: string;
  @attr('string') declare preview: string;
}
