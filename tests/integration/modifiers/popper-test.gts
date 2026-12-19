import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, render, rerender } from '@ember/test-helpers';
import { array } from '@ember/helper';
import { tracked } from '@glimmer/tracking';
import type { Placement as PopperPlacement } from '@popperjs/core';
import {
  getPopperForElement,
  type CustomPopperOptions,
} from 'ember-popper-modifier';
import popper from 'ember-popper-modifier/modifiers/popper';
import popperTooltip from 'ember-popper-modifier/modifiers/popper-tooltip';
import popperModifier from 'ember-popper-modifier/helpers/popper-modifier';
import didInsert from 'dummy/modifiers/did-insert';

class State {
  @tracked distance = 0;
  @tracked placement: PopperPlacement = 'right';
  @tracked popperOptions: Partial<CustomPopperOptions> = {};
  @tracked referenceElement: HTMLElement | null = null;
  @tracked tooltipElement: HTMLElement | null = null;

  setReferenceElement = (element: HTMLElement) => {
    this.referenceElement = element;
  };

  setTooltipElement = (element: HTMLElement) => {
    this.tooltipElement = element;
  };

  /**
   * The reference element, asserting that it has been rendered.
   */
  get renderedReferenceElement(): HTMLElement {
    if (!this.referenceElement) {
      throw new Error('Reference element has not been rendered');
    }

    return this.referenceElement;
  }
}

module('Integration | Modifier | popper', function (hooks) {
  setupRenderingTest(hooks);

  test('it attaches a tooltip to an element', async function (assert) {
    const state = new State();

    await render(
      <template>
        <span {{didInsert state.setTooltipElement}}>
          Tooltip!
        </span>
        <span {{popper state.tooltipElement}}>
          Reference!
        </span>
      </template>,
    );

    // Check that the tooltip has Popper styles applied
    assert.dom(state.tooltipElement).hasStyle({ position: 'absolute' });
  });

  test('handles tooltip element being null', async function (assert) {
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

  test('it can configure named options on the Popper', async function (assert) {
    const state = new State();
    state.placement = 'right';

    await render(
      <template>
        <span {{didInsert state.setTooltipElement}}>
          Tooltip!
        </span>
        <span {{popper state.tooltipElement placement=state.placement}}>
          Reference!
        </span>
      </template>,
    );

    await assert.waitFor(() => {
      assert
        .dom(state.tooltipElement)
        .hasAttribute(
          'data-popper-placement',
          state.placement,
          'Passed placement configuration to Popper',
        );
    });

    state.placement = 'bottom-start';
    await rerender();

    await assert.waitFor(() => {
      assert
        .dom(state.tooltipElement)
        .hasAttribute(
          'data-popper-placement',
          state.placement,
          'Updated Popper options',
        );
    });
  });

  test('the popper instance for the element can be looked up', async function (assert) {
    const state = new State();

    await render(
      <template>
        <span {{didInsert state.setTooltipElement}}>
          Tooltip!
        </span>
        <span
          {{didInsert state.setReferenceElement}}
          {{popper state.tooltipElement}}
        >
          Reference!
        </span>
      </template>,
    );

    const popperInstance = getPopperForElement(state.renderedReferenceElement);

    assert.ok(popperInstance, 'Returns a Popper instance');
  });

  test('it can configure positional options on the Popper', async function (assert) {
    const state = new State();
    state.popperOptions = { placement: 'right' };

    await render(
      <template>
        <span {{didInsert state.setTooltipElement}}>
          Tooltip!
        </span>
        <span {{popper state.tooltipElement state.popperOptions}}>
          Reference!
        </span>
      </template>,
    );

    await assert.waitFor(() => {
      assert
        .dom(state.tooltipElement)
        .hasAttribute(
          'data-popper-placement',
          state.popperOptions.placement ?? '',
          'Passed placement configuration to Popper',
        );
    });

    state.popperOptions = { placement: 'bottom-start' };
    await rerender();

    await assert.waitFor(() => {
      assert
        .dom(state.tooltipElement)
        .hasAttribute(
          'data-popper-placement',
          state.popperOptions.placement ?? '',
          'Updated Popper options',
        );
    });
  });

  test('it destroys the popper instance with the modifier', async function (assert) {
    const state = new State();

    await render(
      <template>
        <span {{didInsert state.setTooltipElement}}>
          Tooltip!
        </span>
        <span
          {{didInsert state.setReferenceElement}}
          {{popper state.tooltipElement}}
        >
          Reference!
        </span>
      </template>,
    );

    const popperInstance = getPopperForElement(state.renderedReferenceElement);

    const originalDestroy = popperInstance.destroy.bind(popperInstance);
    let destroyCalls = 0;
    popperInstance.destroy = () => {
      destroyCalls++;
    };

    await clearRender();

    assert.strictEqual(
      destroyCalls,
      1,
      'Destroyed the Popper instance when un-mounting',
    );

    // Make sure we _actually_ destroy the popper instance
    originalDestroy();
  });

  module('adding modifiers', function () {
    test('can apply a single modifier', async function (assert) {
      const state = new State();

      await render(
        <template>
          <span {{didInsert state.setTooltipElement}}>
            Tooltip!
          </span>
          <span
            {{didInsert state.setReferenceElement}}
            {{popper
              state.tooltipElement
              modifiers=(popperModifier "offset" offset=(array 0 2))
            }}
          >
            Reference!
          </span>
        </template>,
      );

      const popperInstance = getPopperForElement(
        state.renderedReferenceElement,
      );
      const offsetModifier = popperInstance.state.orderedModifiers.find(
        (mod) => mod.name === 'offset',
      );

      assert.deepEqual(
        offsetModifier?.options?.['offset'],
        [0, 2],
        'Offset modifier applied',
      );
    });

    test('can apply an array of modifiers', async function (assert) {
      const state = new State();

      await render(
        <template>
          <span {{didInsert state.setTooltipElement}}>
            Tooltip!
          </span>
          <span
            {{didInsert state.setReferenceElement}}
            {{popper
              state.tooltipElement
              modifiers=(array (popperModifier "offset" offset=(array 0 2)))
            }}
          >
            Reference!
          </span>
        </template>,
      );

      const popperInstance = getPopperForElement(
        state.renderedReferenceElement,
      );
      const offsetModifier = popperInstance.state.orderedModifiers.find(
        (mod) => mod.name === 'offset',
      );

      assert.deepEqual(
        offsetModifier?.options?.['offset'],
        [0, 2],
        'Offset modifier applied',
      );
    });

    test('can apply modifiers as positional params', async function (assert) {
      const state = new State();

      await render(
        <template>
          <span {{didInsert state.setTooltipElement}}>
            Tooltip!
          </span>
          <span
            {{didInsert state.setReferenceElement}}
            {{popper
              state.tooltipElement
              (popperModifier "offset" offset=(array 0 2))
            }}
          >
            Reference!
          </span>
        </template>,
      );

      const popperInstance = getPopperForElement(
        state.renderedReferenceElement,
      );
      const offsetModifier = popperInstance.state.orderedModifiers.find(
        (mod) => mod.name === 'offset',
      );

      assert.deepEqual(
        offsetModifier?.options?.['offset'],
        [0, 2],
        'Offset modifier applied',
      );
    });

    test('popper is updated when a modifier configuration is updated', async function (assert) {
      const state = new State();
      state.distance = 0;

      await render(
        <template>
          <span {{didInsert state.setTooltipElement}}>
            Tooltip!
          </span>
          <span
            {{didInsert state.setReferenceElement}}
            {{popper
              state.tooltipElement
              modifiers=(popperModifier
                "offset" offset=(array 0 state.distance)
              )
            }}
          >
            Reference!
          </span>
        </template>,
      );

      const popperInstance = getPopperForElement(
        state.renderedReferenceElement,
      );
      let offsetModifier = popperInstance.state.orderedModifiers.find(
        (mod) => mod.name === 'offset',
      );

      assert.deepEqual(
        offsetModifier?.options?.['offset'],
        [0, 0],
        'Offset modifier applied with initial configuration',
      );

      state.distance = 10;
      await rerender();

      offsetModifier = popperInstance.state.orderedModifiers.find(
        (mod) => mod.name === 'offset',
      );

      assert.deepEqual(
        offsetModifier?.options?.['offset'],
        [0, 10],
        'Offset modifier updated to reflect new configuration',
      );
    });
  });
});
