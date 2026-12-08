import Model, { attr, hasMany } from '@ember-data/model';
import type { Type } from '@warp-drive/core-types/symbols';
import type RoadSignCategory from './road-sign-category';
import type Instruction from './instruction';

export default class TrafficSignalConcept extends Model {
  declare [Type]: 'traffic-signal-concept';

  @attr('string') declare uri: string;
  @attr('string') declare code: string;
  @attr('string') declare image: string;
  @attr('string') declare regulatoryNotation?: string;
  @attr('string') declare type: string;
  @attr('string-array') declare mainSigns: string[];

  @hasMany('road-sign-category', {
    async: false,
    inverse: null,
  })
  declare categories: RoadSignCategory[];

  @hasMany('instruction', {
    async: false,
    inverse: null,
  })
  declare instructions: Instruction[];
}
