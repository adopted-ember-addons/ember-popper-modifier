import { modifier } from 'ember-modifier';

/**
 * Minimal stand-in for `{{did-insert}}` from `@ember/render-modifiers`:
 * calls the given callback with the element once it is inserted.
 */
const didInsert = modifier<{
  Element: HTMLElement;
  Args: { Positional: [callback: (element: HTMLElement) => void] };
}>((element, [callback]) => {
  callback(element);
});

export default didInsert;
