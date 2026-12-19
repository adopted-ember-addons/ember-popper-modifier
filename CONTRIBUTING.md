# How To Contribute

## Installation

- `git clone <repository-url>`
- `cd ember-popper-modifier`
- `pnpm install`

The Node.js version used for development and CI is pinned in `.node-version`. Version managers such as fnm, mise and nodenv pick it up automatically (asdf does with `legacy_version_file = yes`).

## Linting

- `pnpm lint`
- `pnpm lint:fix`

## Building the addon

- `pnpm build`

## Running tests

- `pnpm test` – Runs the test suite on the current Ember version

To run the test suite against another Ember version, apply one of the
scenarios defined in `.try.mjs` (list them with `pnpm dlx @embroider/try list`):

```sh
pnpm dlx @embroider/try apply ember-lts-5.12
pnpm install --no-lockfile
ENABLE_COMPAT_BUILD=true pnpm test # only for scenarios that set ENABLE_COMPAT_BUILD
```

Applying a scenario changes `package.json`. Revert it with `git checkout package.json` afterwards.

## Running the demo application

- `pnpm start`
- Visit the URL Vite prints (by default [http://localhost:5173](http://localhost:5173)).
