# TypeScript profile

npm with an exact Node version in `.nvmrc`, Vite for apps, `tsc` for type
checking, Biome for formatting and linting, Vitest for tests.

## Summary

| Concern | Tool | Why |
| --- | --- | --- |
| Runtime | Node.js LTS, exact version in `.nvmrc` | nvm, fnm, Volta and `actions/setup-node` all read `.nvmrc`. |
| Packages | npm with `package-lock.json` | Ships with Node; nothing extra to install. pnpm works too (see below). |
| App scaffold and bundler | [Vite](https://vite.dev) (`create-vite`) | Official templates, fast dev server. |
| Types | `tsc` | The compiler is the type checker; bundlers only strip types. |
| Format and lint | [Biome](https://biomejs.dev) | One fast binary, one config file, no plugin version matrix. |
| Tests | [Vitest](https://vitest.dev) | Uses the Vite pipeline, so tests understand the same imports as the app. |

### Why Biome instead of ESLint and Prettier

ESLint with typescript-eslint has more rules, including type-aware ones. But
typescript-eslint 8.75 (current when this profile was written) supports
TypeScript below 6.1, while `create-vite` now scaffolds TypeScript 7. Biome
has no peer dependency on the compiler, formats and lints in one pass, and
needs one config file. If you need type-aware lint rules, use ESLint
(`eslint.config.js` flat config with typescript-eslint) plus Prettier, keep
TypeScript at a version typescript-eslint supports, and replace the `biome`
step in `tools/check.d/50-typescript.sh` with `eslint .` and
`prettier --check .`. Do not run both setups.

## Scaffold

A web app (other templates: `react-ts`, `vue-ts`, `svelte-ts`, `solid-ts`,
`preact-ts`, `lit-ts`, `qwik-ts`):

```bash
npm create vite@latest example-app -- --template vanilla-ts
cd example-app
npm install
```

A library or Node tool without a bundler:

```bash
mkdir render-core && cd render-core
npm init -y
# renovate: datasource=npm depName=typescript
npm install --save-dev --save-exact typescript@7.0.2
npx tsc --init
```

`tsc --init` writes a strict, modern `tsconfig.json` (`strict`,
`noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`,
`module: nodenext`). Set `"type": "module"` in `package.json` and add
`"rootDir": "src"` and `"outDir": "dist"` to the compiler options.

Then, for either, add the pinned dev tools:

```bash
# renovate: datasource=npm depName=@biomejs/biome
npm install --save-dev --save-exact @biomejs/biome@2.6.10
# renovate: datasource=npm depName=vitest
npm install --save-dev --save-exact vitest@5.1.2
```

`--save-exact` writes `2.6.10`, not `^2.6.10`, so a formatter update cannot
arrive without a pull request. Neither scaffolder creates a git repository;
run `git init`. `npm init` does not write a `.gitignore` (see below).

## Layout

```text
example-app/
├── .nvmrc               from the kit
├── biome.json           from the kit
├── package.json
├── package-lock.json    commit it
├── tsconfig.json
├── index.html           Vite apps only
├── public/              static assets, copied as-is
└── src/
    ├── main.ts
    └── *.test.ts        Vitest picks up *.test.ts and *.spec.ts
```

## Tooling

- **Node:** the kit's `.nvmrc` pins the current LTS release:

  ```text
  26.15.0
  ```

  Renovate's `nvm` manager bumps it. Vite 8 needs Node 20.19+ or 22.12+;
  Vitest 5 needs Node 22.12+, 24 or 26+. Older Node versions fail in
  confusing ways (native bindings skipped), so match `.nvmrc` locally.
- **TypeScript:** `create-vite` pins a tilde range (`~7.0.2`); that is fine
  because `package-lock.json` holds the exact version.
- **Biome:** the kit's `biome.json` uses the `recommended` rule preset,
  2-space indentation and 100 columns, organizes imports, respects
  `.gitignore`, and makes `noNonNullAssertion` a warning. It skips `public/`
  (assets copied as-is, such as SVG icons that fail accessibility rules) and
  Markdown (Biome formats Markdown, which would rewrite the playbook's
  generated files).
- **pnpm instead of npm:** fine. Commit `pnpm-lock.yaml`, set
  `"packageManager"` in `package.json`, and change `npm ci` to
  `pnpm install --frozen-lockfile` in CI.

## Kit overlay

`tools/kit.sh add common typescript` adds:

| File | Purpose | Adapt |
| --- | --- | --- |
| `.nvmrc` | Exact Node LTS version. | Nothing; Renovate bumps it. |
| `biome.json` | Formatter and linter settings. | Rule changes with a comment in the pull request. Keep `$schema` pointing at `node_modules` so editors match the installed version. |
| `tools/check.d/50-typescript.sh` | The check below. | Set `TS_DIR` if `package.json` is not at the root. |
| `tools/fmt.d/50-typescript.sh` | `biome check --write .` (format, safe fixes, import order). | Same `TS_DIR`. |
| `.github/workflows/ci-typescript.yml` | Thin Linux CI. | Path filters if TypeScript lives in a subdirectory. |

## Checks

`tools/check.d/50-typescript.sh`, from `TS_DIR` (default: repository root).
It uses the tools in `node_modules/.bin`, so the locked versions always run:

1. `biome ci .`: formatting, lint and import order, without writing.
   Fails when Biome is not installed, because the profile requires it.
2. `tsc --noEmit`, or `tsc -b` when `tsconfig.json` has `"references"`
   (the solution-style config some templates generate).
3. `vitest run --passWithNoTests`, when Vitest is installed.

Exit 3 (skipped) when `node` is not installed. Exit 1 when `package.json` is
missing or `node_modules` has not been installed (`npm ci`).

## CI

`.github/workflows/ci-typescript.yml` runs on `ubuntu-latest`:
`actions/setup-node@v7` with `node-version-file: .nvmrc` and npm caching,
`npm ci`, `extractions/setup-just@v4`, then `just check`. Browser end-to-end
tests (Playwright) belong in a separate workflow; they are slow and need
browsers installed.

## .gitignore additions

`create-vite` writes a `.gitignore` covering `node_modules`, `dist` and logs;
nothing to add. For an `npm init` project, write one:

```gitignore
node_modules/
dist/
coverage/
*.log
```

Then append the lines from `kit/common/.gitignore`.

## Platform notes

- **macOS, Linux:** install Node with a version manager that reads `.nvmrc`
  (nvm, fnm, Volta), not a system package that lags behind.
- **Windows:** fnm or Volta work natively. `just check` needs Git Bash. Some
  dependencies ship native binaries per platform; always install with
  `npm ci` on the machine that runs the code, never copy `node_modules`.

## Updating

- Renovate bumps `.nvmrc` and the `package.json` dev dependencies (npm
  manager). After a Biome update, run `npx @biomejs/biome migrate --write`
  if it reports configuration changes, then `just fmt`.
- `npm outdated` lists what is behind; `npm update` stays within ranges.
- Major Vite or TypeScript updates: read the migration guide and update in a
  pull request of its own.
