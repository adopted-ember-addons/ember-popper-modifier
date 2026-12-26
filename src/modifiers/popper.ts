import BasePopperModifier from '../-base-popper-modifier.ts';

export default class PopperModifier extends BasePopperModifier {
  get tooltipElement(): HTMLElement | null {
    return this.secondaryElement;
  }

  get referenceElement(): HTMLElement | null {
    return this.primaryElement;
  }
}
