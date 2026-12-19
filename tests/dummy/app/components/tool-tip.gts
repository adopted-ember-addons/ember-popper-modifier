import type { TOC } from '@ember/component/template-only';
import { array, hash } from '@ember/helper';
import type { Placement as PopperPlacement } from '@popperjs/core';
import popperTooltip from 'ember-popper-modifier/modifiers/popper-tooltip';
import popperModifier from 'ember-popper-modifier/helpers/popper-modifier';

export interface ToolTipSignature {
  Args: {
    attachTo: HTMLElement;
    placement?: PopperPlacement;
  };
  Blocks: {
    default: [];
  };
  Element: HTMLSpanElement;
}

const ToolTip: TOC<ToolTipSignature> = <template>
  <span
    {{popperTooltip
      @attachTo
      placement=(if @placement @placement "top")
      modifiers=(popperModifier "offset" options=(hash offset=(array 0 8)))
    }}
    id="tooltip"
    ...attributes
  >
    <div id="arrow" data-popper-arrow></div>
    {{yield}}
  </span>
</template>;

export default ToolTip;

declare module '@glint/environment-ember-loose/registry' {
  export default interface Registry {
    ToolTip: typeof ToolTip;
  }
}
