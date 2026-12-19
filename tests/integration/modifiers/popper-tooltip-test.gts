import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { find, render } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { getPopperForElement } from 'ember-popper-modifier';
import popperTooltip from 'ember-popper-modifier/modifiers/popper-tooltip';
import didInsert from 'dummy/modifiers/did-insert';

class State {
  @tracked referenceElement: HTMLElement | null = null;

  setReferenceElement = (element: HTMLElement) => {
    this.referenceElement = element;
  };
}

module('Integration | Modifier | popper-tooltip', function (hooks) {
  setupRenderingTest(hooks);

  test('it attaches a tooltip to an element', async function (assert) {
    const state = new State();

    await render(
      <template>
        <span data-test-tooltip {{popperTooltip state.referenceElement}}>
          Tooltip!
        </span>
        <span data-test-reference {{didInsert state.setReferenceElement}}>
          Reference!
        </span>
      </template>,
    );

    // Check that the tooltip has Popper styles applied
    assert.dom('[data-test-tooltip]').hasStyle({ position: 'absolute' });
  });

  test('handles reference element being null', async function (assert) {
    await render(
      <template>
        <span data-test-tooltip {{popperTooltip null}}>
          Tooltip!
        </span>
      </template>,
    );

    // Check that the tooltip does not have Popper styles applied
    assert
      .dom('[data-test-tooltip]')
      .doesNotHaveStyle({ position: 'absolute' });
  });

  test('the popper instance for the element can be looked up', async function (assert) {
    const state = new State();

    await render(
      <template>
        <span data-test-tooltip {{popperTooltip state.referenceElement}}>
          Tooltip!
        </span>
        <span data-test-reference {{didInsert state.setReferenceElement}}>
          Reference!
        </span>
      </template>,
    );

    const element = find('[data-test-tooltip]');
    if (!element) {
      throw new Error('Ember did not rendered the template in test correctly');
    }

    const popper = getPopperForElement(element);

    assert.ok(popper, 'Returns a Popper instance');
  });
});
