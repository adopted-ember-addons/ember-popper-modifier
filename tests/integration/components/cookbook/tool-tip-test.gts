import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, triggerEvent } from '@ember/test-helpers';
import { on } from '@ember/modifier';
import { tracked } from '@glimmer/tracking';
import ToolTip from '../../../../demo-app/components/tool-tip.gts';
import WithToolTip from '../../../../demo-app/components/with-tool-tip.gts';
import didInsert from '../../../../demo-app/modifiers/did-insert.ts';

class State {
  @tracked buttonElement: HTMLElement | undefined;
  @tracked showTooltip = false;

  handleMouseOver = () => {
    this.showTooltip = true;
  };

  handleMouseLeave = () => {
    this.showTooltip = false;
  };

  setButtonElement = (element: HTMLElement) => {
    this.buttonElement = element;
  };
}

module('Integration | Component | cookbook/tool-tip', function (hooks) {
  setupRenderingTest(hooks);

  test('rendering a tooltip', async function (assert) {
    const state = new State();

    await render(
      <template>
        <button
          type="button"
          data-test-button
          {{didInsert state.setButtonElement}}
          {{on "mouseover" state.handleMouseOver}}
          {{on "mouseleave" state.handleMouseLeave}}
        >
          Hover me!
        </button>

        {{#if state.showTooltip}}
          {{#if state.buttonElement}}
            <ToolTip @attachTo={{state.buttonElement}} data-test-tooltip>
              More Information
            </ToolTip>
          {{/if}}
        {{/if}}
      </template>,
    );

    assert.dom('[data-test-tooltip]').doesNotExist();

    await triggerEvent('[data-test-button]', 'mouseover');

    assert.dom('[data-test-tooltip]').exists();

    await triggerEvent('[data-test-button]', 'mouseleave');

    assert.dom('[data-test-tooltip]').doesNotExist();
  });

  test('wrapping an element with a tooltip component', async function (assert) {
    await render(
      <template>
        <WithToolTip
          @content="More Information"
          data-test-tooltip
          as |register show hide|
        >
          <button
            type="button"
            data-test-button
            {{didInsert register}}
            {{on "mouseover" show}}
            {{on "mouseleave" hide}}
          >
            Hover me!
          </button>
        </WithToolTip>
      </template>,
    );

    assert.dom('[data-test-tooltip]').doesNotExist();

    await triggerEvent('[data-test-button]', 'mouseover');

    assert.dom('[data-test-tooltip]').exists();

    await triggerEvent('[data-test-button]', 'mouseleave');

    assert.dom('[data-test-tooltip]').doesNotExist();
  });
});
