# Monorepo multi-stack

Keep several stacks in one repository with a clear top-level layout, native
tooling per stack, one shared entry point, and CI that runs only what a change
affects.

## Use when / Avoid when

Use when:

- Components in different languages change together often (engine plus app,
  service plus web client plus schema).
- They release together or the team wants atomic commits across them.
- Visibility and licence are the same for all components.

Avoid when:

- Some components must be public and others private, or have different
  licences. Use a [multi-repo workspace](multi-repo-workspace.md).
- Components are reused by unrelated projects that should not clone the rest.
- The repo would exceed what plain git and per-stack tools handle well and you
  are not ready to adopt Bazel, Nx, or similar (see
  [build orchestration](build-orchestration.md)).

## Structure

```mermaid
flowchart TB
    ROOT["repo root: justfile, AGENTS.md, tools/, docs/"]
    ROOT --> CON["contracts/: schemas, fixtures"]
    ROOT --> ENG["engine/ (Rust workspace)"]
    ROOT --> APP["app/ (Flutter or Swift)"]
    ROOT --> WEB["web/ (TypeScript)"]
    ROOT --> PY["tools-py/ (Python, uv)"]
    CON --> ENG
    CON --> APP
    CON --> WEB
```

```text
repo/
  justfile
  AGENTS.md            CLAUDE.md -> @AGENTS.md
  tools/
    check.sh
    check.d/50-rust.sh 50-flutter.sh 50-typescript.sh 60-contracts.sh 90-smoke.sh
    fmt.d/...
  contracts/           shared schemas + fixtures (see shared-schema)
  engine/              Cargo.toml (workspace), crates/...
  app/                 pubspec.yaml or Package.swift
  web/                 package.json, tsconfig.json
  docs/architecture/   one diagram of how the parts connect
  .github/workflows/   ci-rust.yml ci-flutter.yml ci-typescript.yml
```

- One top-level directory per deployable or per stack. Each is a normal
  project for its tool: you can `cd engine && cargo test` without the rest.
- Native tool configs live at the stack root (`engine/rustfmt.toml`,
  `web/eslint.config.js`). Repo-wide configs (`.editorconfig`, `lefthook.yml`,
  `.gitignore`) live at the root.
- Shared contracts and schemas live in one neutral directory, owned by the
  provider named in `docs/contracts/`.

## Boundaries and contracts

- Stacks talk through [process boundary contracts](process-boundary-contract.md),
  [in-process bridges](in-process-bridge.md), or a
  [shared schema](shared-schema.md). No reaching into another stack's source.
- A cross-stack change is one branch and one PR, with the provider side and
  consumer side in separate logical commits.
- Use a CODEOWNERS file if different people review different stacks.
- `AGENTS.md` lists each stack's directory and its check command. Keep
  stack-specific details in nested `AGENTS.md` files inside each stack
  directory; most agent tools read the nearest one.

**Path-filtered CI.** One thin workflow per stack, triggered only when its
paths change:

```yaml
on:
  pull_request:
    branches: [develop]
    paths:
      - "engine/**"
      - "contracts/**"
      - ".github/workflows/ci-rust.yml"
concurrency:
  group: ci-rust-${{ github.ref }}
  cancel-in-progress: true
```

Include `contracts/**` in every consumer's filter so schema changes test all
sides. If branch protection requires a check, add a small always-running job
that reports success when filters skip the stack, because skipped workflows do
not report status.

## Language notes

### Python

A `uv` workspace at the Python root (`[tool.uv.workspace]`), not at the repo
root, unless Python is the main stack.

### Rust

A Cargo workspace at `engine/` with `[workspace.dependencies]`. Keep
`target/` inside it and ignored.

### Swift

`Package.swift` at the Swift root. Xcode projects can reference the local
package by path.

### C++

Top-level `CMakeLists.txt` in the C++ directory with `CMakePresets.json`.
Avoid a repo-root CMake that tries to drive other stacks.

### Dart (Flutter)

A pub workspace (Dart 3.6+) or Melos for several Dart packages. Flutter
expects `pubspec.yaml` at the app root.

### TypeScript

npm or pnpm workspaces rooted at the TypeScript directory. A root-level
`package.json` is fine only if TypeScript is the main stack.

## Testing

- `just check` at the root runs every stack that the host supports.
- Per-stack CI runs on path changes; a contracts change runs all consumers.
- A smoke test (`tools/check.d/90-smoke.sh`) runs the parts together.

## Pitfalls

- Root-level tool configs that one stack's tool picks up by accident.
- Required checks that never report because path filters skipped them.
- A shared `utils/` directory used by every stack in different languages.
- CI that always builds everything, which wastes minutes and slows reviews.

## Related

- [Build orchestration](build-orchestration.md)
- [Multi-repo workspace](multi-repo-workspace.md)
- [Shared schema](shared-schema.md)
- [Modular monolith](../modular-monolith.md)
