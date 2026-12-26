import type PopperModifier from './modifiers/popper.ts';
import type PopperModifierHelper from './helpers/popper-modifier.ts';
import type PopperTooltipModifier from './modifiers/popper-tooltip.ts';

export default interface PopperModifierRegistry {
  popper: typeof PopperModifier;
  'popper-modifier': typeof PopperModifierHelper;
  'popper-tooltip': typeof PopperTooltipModifier;
}
