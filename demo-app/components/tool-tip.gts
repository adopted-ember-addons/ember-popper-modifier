import type { TOC } from '@ember/component/template-only';
import { array, hash } from '@ember/helper';
import type { Placement as PopperPlacement } from '@popperjs/core';
import popperTooltip from '#src/modifiers/popper-tooltip.ts';
import popperModifier from '#src/helpers/popper-modifier.ts';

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
