// qunit-wait-for ships types, but they can't be resolved through its
// package.json#exports. Remove when fixed upstream:
// https://github.com/alexlafroscia/qunit-wait-for/issues/300
//
// This file intentionally has no top-level import/export, so that its
// declarations are ambient (global).

/// <reference types="qunit" />

declare module 'qunit-wait-for' {
  export function installWaitFor(QUnit: QUnit): void;
}

interface Assert {
  waitFor(
    callback: () => Promise<void> | void,
    options?: { timeout: number },
  ): Promise<void>;
}
