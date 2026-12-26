import { on } from '@ember/modifier';
import type { Placement } from '@popperjs/core';
import WithToolTip from '../components/with-tool-tip.gts';
import didInsert from '../modifiers/did-insert.ts';

const placements: Placement[] = ['top', 'bottom', 'left', 'right'];

<template>
  {{#each placements as |placement|}}
    <WithToolTip
      @content="Tooltip rendered at {{placement}}"
      @placement={{placement}}
      as |register show hide|
    >
      <button
        type="button"
        {{didInsert register}}
        {{on "mouseover" show}}
        {{on "mouseleave" hide}}
      >
        Hover me!
      </button>
    </WithToolTip>
  {{/each}}
</template>
