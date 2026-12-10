# Build orchestration

Give a multi-stack project one entry point, `just`, that delegates to each
stack's own build system and per-stack check scripts, and reach for a
dedicated build tool only when the repo outgrows it.

## Use when / Avoid when

Use when:

- A repo or workspace mixes stacks (for example Rust plus Swift, Python plus
  TypeScript, C++ plus Flutter).
- People and agents should not need to remember each stack's commands.
- Checks must run the same way in git hooks, on a laptop, and in CI.

Avoid when:

- The repo has one stack whose native tool already does everything (`cargo`,
  `npm`). Still add `just check` for consistency, but keep it a one-liner.
- The repo is very large, with many hundreds of packages and long builds that
  need remote caching and fine-grained dependency tracking. See "When to use a
  build system instead" below.

## Structure

```mermaid
flowchart TB
    J["just check"] --> C["tools/check.sh"]
    C --> COMMON["common checks: shellcheck, AGENTS.md size, work files"]
    C --> D1["tools/check.d/50-rust.sh: cargo fmt --check, clippy, test"]
    C --> D2["tools/check.d/50-swift.sh: swift-format lint, swift test"]
    C --> D3["tools/check.d/60-contracts.sh: schema + fixtures"]
    C --> D4["tools/check.d/90-smoke.sh: run combination"]
    D1 --> R["summary table: pass / fail / skipped"]
    D2 --> R
    D3 --> R
    D4 --> R
```

- **`justfile`** recipes are thin wrappers: `check`, `fmt`, `setup`, plus a
  few project tasks. Logic lives in scripts.
- **`tools/check.sh`** runs common checks, then every executable
  `tools/check.d/*.sh` in sorted order. Number prefixes give order: stacks at
  `50-`, cross-stack checks (contracts, schema drift) at `60-`, smoke tests at
  `90-`.
- Each check script exits **0** pass, **1** fail, or **3** skipped (tool missing
  or host unsupported, for example Swift UI tests on Linux) and prints one
  summary line. Skips are reported, never silent.
- **`tools/fmt.d/*.sh`** does the same for formatters.
- In multi-directory repos, scripts `cd` into their stack's directory and call
  the native tool there (`cargo`, `swift`, `uv`, `cmake --preset`, `flutter`,
  `npm`).

## Boundaries and contracts

- Native build systems stay authoritative for their stack. `just` never
  re-implements dependency resolution or compilation.
- Cross-stack build order (for example: build the Rust FFI library, then the
  Swift package that links it) lives in one script with explicit steps, not
  in hidden hook side effects.
- The script interface (exit codes 0/1/3, one summary line) is shared by all
  stacks. See the kit's `tools/check.sh`.
- Scripts are POSIX-friendly bash that runs on bash 3.2 and Linux bash, and
  passes `shellcheck`. Windows uses Git Bash.

**Caching.** Rely on each tool's own cache first: Cargo `target/`, SwiftPM
`.build/`, CMake build dirs with Ninja, `uv` cache, npm cache, Flutter
`.dart_tool/`. Add `sccache` or `ccache` for Rust and C++ compile caching.
In CI, cache those directories keyed by lockfile hashes. Skip unchanged stacks
with path filters rather than custom caching.

## When to use a build system instead

| Tool | Choose when |
| --- | --- |
| Bazel (or Buck2) | Many languages, hermetic builds, remote cache and execution, large teams. High setup and maintenance cost. |
| Nx | Mostly JavaScript/TypeScript monorepo with some other stacks; affected-project detection and caching. |
| Turborepo | JavaScript/TypeScript workspaces needing task caching and pipelines; lighter than Nx. |
| Pants | Large Python-centric monorepos with some Go, Java, or shell. |

Moving to one of these is a hard-to-reverse choice. Record it in an ADR.
`just` can still be the entry point that calls them.

## Language notes

### Python

`uv sync` then `uv run ruff check`, `uv run ruff format --check`, type checker,
`uv run pytest`. `uv` workspaces cover multi-package Python.

### Rust

`cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`,
`cargo test`. Cargo workspaces handle multi-crate builds; `build.rs` can
compile small C/C++ parts with the `cc` crate.

### Swift

`swift build` and `swift test` for packages (Linux and macOS). App targets
need `xcodebuild` on macOS; the script exits 3 elsewhere.

### C++

`cmake --preset <name>`, `cmake --build --preset <name>`,
`ctest --preset <name>`. Presets (`CMakePresets.json`) keep commands short.
Run `clang-tidy` through the compile database.

### Dart (Flutter)

`dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test`.
Platform builds need their SDKs; skip with exit 3 when absent.

### TypeScript

`npm ci` (or `pnpm install --frozen-lockfile`), then `npm run lint`,
`npm run typecheck`, `npm test`. Workspaces run scripts across packages with
`--workspaces`.

## Testing

- Run `just check` on a clean clone on each supported OS at least weekly.
- Test the check scripts themselves for the skip path (tool missing).
- Make sure CI calls the same scripts, not a parallel set of commands.

## Pitfalls

- Logic duplicated between CI YAML and local scripts.
- Silent skips that hide missing tools.
- A `justfile` that grows into a build system.
- Global tool versions on developer machines instead of pinned ones.

## Related

- [Monorepo multi-stack](monorepo-multi-stack.md)
- [Multi-repo workspace](multi-repo-workspace.md)
- [Shared schema](shared-schema.md)
- [In-process bridge](in-process-bridge.md)
