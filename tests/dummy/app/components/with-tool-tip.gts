import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { type Placement } from '@popperjs/core';
import ToolTip, { type ToolTipSignature } from './tool-tip';

export interface WithToolTipSignature {
  Args: {
    content: string;
    placement?: Placement;
  };
  Blocks: {
    default: [
      setReferenceElement: (element: HTMLElement) => void,
      showTooltip: () => void,
      hideTooltip: () => void,
    ];
  };
  Element: ToolTipSignature['Element'];
}

export default class WithToolTip extends Component<WithToolTipSignature> {
  @tracked tooltipVisible: boolean = false;
  @tracked referenceElement: HTMLElement | null = null;

  setReferenceElement = (element: HTMLElement): void => {
    this.referenceElement = element;
  };

  showTooltip = (): void => {
    this.tooltipVisible = true;
  };

  hideTooltip = (): void => {
    this.tooltipVisible = false;
  };

  <template>
    {{yield this.setReferenceElement this.showTooltip this.hideTooltip}}

    {{#if this.tooltipVisible}}
      {{#if this.referenceElement}}
        <ToolTip
          @attachTo={{this.referenceElement}}
          @placement={{@placement}}
          ...attributes
        >
          {{@content}}
        </ToolTip>
      {{/if}}
    {{/if}}
  </template>
}

declare module '@glint/environment-ember-loose/registry' {
  export default interface Registry {
    WithToolTip: typeof WithToolTip;
  }
}
