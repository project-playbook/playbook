# Stack profiles

A profile says how to start and maintain a project in one language stack.

Each profile is three things:

1. **The official scaffolder.** `uv init`, `cargo new`, `swift package
   init`, `flutter create`, `npm create vite`. CMake has no official
   scaffolder, so the C++ profile gives a small skeleton instead. We do not
   keep template repositories: scaffolders are maintained by the people who
   own the language, and templates go stale.
2. **The tooling.** One formatter, one linter, one type checker where the
   language has a separate one, one test runner. Versions are pinned exactly,
   so every machine and CI get the same result.
3. **A kit overlay.** The files in `kit/<stack>/`, copied after the scaffolder
   with `tools/kit.sh add common <stack>`. See [the kit README](../kit/README.md).

| Stack | Profile | Scaffolder | Format | Lint / types | Tests |
| --- | --- | --- | --- | --- | --- |
| Python | [python.md](python.md) | `uv init` | ruff format | ruff, mypy | pytest |
| Rust | [rust.md](rust.md) | `cargo new` | rustfmt | clippy | cargo test |
| Swift | [swift.md](swift.md) | `swift package init` | swift-format | swift-format lint, compiler | Swift Testing / XCTest |
| C++ | [cpp.md](cpp.md) | CMake skeleton | clang-format | clang-tidy, compiler warnings | CTest |
| Flutter | [flutter.md](flutter.md) | `flutter create` | dart format | flutter analyze | flutter test |
| TypeScript | [typescript.md](typescript.md) | `npm create vite` / `npm init` | Biome | Biome, tsc | Vitest |

## Order of steps

```mermaid
flowchart LR
  A[Official scaffolder] --> B[git init]
  B --> C["tools/kit.sh add common &lt;stack&gt;"]
  C --> D[Resolve TODO kit markers]
  D --> E[just fmt once]
  E --> F[just check]
```

Run the scaffolder first. The kit never overwrites an existing file without
`--force`, so files the scaffolder creates (`.gitignore`, `pyproject.toml`,
`analysis_options.yaml`, `tsconfig.json`) stay as the scaffolder wrote them.
That is why stack overlays do not ship those files.

One consequence: when the scaffolder writes `.gitignore`, the common kit's
`.gitignore` is not copied. Append the lines from `kit/common/.gitignore` to
the scaffolder's file. Each profile lists the stack lines to add only when the
scaffolder does not create them.

Run `just fmt` once after adding the kit. The kit's formatter settings (for
example 4-space Swift indentation or a 100-column limit) can differ from what
the scaffolder emitted.

## How a stack plugs in

The common kit's `tools/check.sh` runs common checks, then every executable
`tools/check.d/*.sh`. `tools/fmt.sh` does the same with `tools/fmt.d/*.sh`.
Each stack adds `50-<stack>.sh` to both. A stack script:

- runs from the repository root, whatever the caller's directory;
- exits 0 (pass), 1 (fail) or 3 (skipped: toolchain missing on this host);
- prints one summary line, for example `rust: ok (fmt clippy test)`;
- prints a failing tool's output to stderr, above the summary.

A missing toolchain is a skip, not a failure. So `just check` works on every
machine: it runs what the host supports and reports what it skipped. A
machine without Flutter reports `flutter: skipped`, and the summary says so.

## Combining stacks in one repository

Add more than one layer: `tools/kit.sh add common rust typescript`. Each
stack's check script runs in turn. When a stack lives in a subdirectory, set
its directory variable at the top of its script (marked `TODO(kit):`):

| Stack | Variable | Example |
| --- | --- | --- |
| Python | `PYTHON_DIR` | `PYTHON_DIR=${PYTHON_DIR:-engine}` |
| Rust | `RUST_DIR` | `RUST_DIR=${RUST_DIR:-render-core}` |
| Swift | `SWIFT_DIR` | `SWIFT_DIR=${SWIFT_DIR:-app}` |
| C++ | `CPP_DIR` | `CPP_DIR=${CPP_DIR:-engine}` |
| Flutter | `FLUTTER_DIR` | `FLUTTER_DIR=${FLUTTER_DIR:-app}` |
| TypeScript | `TS_DIR` | `TS_DIR=${TS_DIR:-web}` |

Set the same value in the matching `tools/fmt.d/` script and in the path
filters of `.github/workflows/ci-<stack>.yml`. To run the same stack twice
(two Rust workspaces, say), copy the script to `51-rust-tools.sh` and change
the directory. See
[monorepo with several stacks](../patterns/composition/monorepo-multi-stack.md)
for layout and build-order advice.

## CI

Each overlay ships `.github/workflows/ci-<stack>.yml`: one Linux job on pull
requests into `develop` and on `v*` tags, filtered to that stack's paths,
with `cancel-in-progress` concurrency. It sets up the toolchain and runs
`just check`. Local hooks and `just check` stay the main gate; CI confirms.

The common kit also ships `.github/workflows/ci.yml`. In a single-stack
project, either add the stack's setup steps to `ci.yml` and delete
`ci-<stack>.yml`, or keep `ci-<stack>.yml` and narrow `ci.yml` with
`paths-ignore` so the same check does not run twice. In a multi-stack
project, keeping one workflow per stack gives path filtering for free; each
job skips the stacks whose toolchain it did not install.

Add a macOS or Windows job only when that platform is a release target.
Hosted macOS minutes cost about ten times Linux minutes on private
repositories.

## Version pins

Tool versions are exact, never ranges, in every config file that allows it.
Renovate opens pull requests to move them. Where a file format has no native
Renovate support, a comment annotates the version:

```yaml
# renovate: datasource=pypi depName=clang-format
CLANG_FORMAT_VERSION: "23.1.5"
```

The convention: a `# renovate: datasource=<datasource> depName=<name>`
comment, optionally followed by ` versioning=<scheme>`, on the line directly
above the line holding the version. Renovate updates the first `x.y.z` on that
next line. Use it in YAML, TOML, shell scripts and fenced code blocks in these
profiles. JSON has no comments: use files Renovate understands natively
(`package.json`, `.nvmrc`) or keep the version out of JSON (for example Biome's
`$schema` points into `node_modules`).

In this repository, [`renovate.json`](../renovate.json) applies that rule to
`kit/`, `profiles/`, `tools/` and `.github/workflows/`. In a project, the
common kit's `renovate.json` does the same for the files a project carries.

Weekly, and on every pull request that changes `kit/` or `profiles/`, the
[samples workflow](../.github/workflows/samples.yml) runs
`tools/sample.sh <stack> <dir>`. It scaffolds a fresh project with the
official scaffolder, adds the kit, runs `tools/fmt.sh` once and then
`tools/check.sh`. A Renovate bump that breaks a stack fails there first.

## Updating a project

Profiles change when tools change. To bring a project up to date:

1. `just kit status` shows which kit files you changed since copying.
2. `just kit update` replaces unchanged files and 3-way merges changed ones.
3. Read the profile's "Updating" section for steps the kit cannot do (for
   example raising a pinned dev dependency in `pyproject.toml`).
4. `just fmt`, then `just check`.
