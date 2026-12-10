# Core library with front ends

Put all behaviour in a core library and keep each front end (CLI, GUI,
service, bindings) a thin adapter over it.

## Use when / Avoid when

Use when:

- The same capability is needed from more than one surface: a CLI and a GUI,
  a desktop app and a server, a library for others and a tool for you.
- You want the logic testable without a terminal, window, or network.
- Front ends may be written in a different language from the core.

Avoid when:

- There is only one front end and no realistic second one. Keep one package,
  but still keep I/O at the edges.
- The "front end" holds most of the behaviour (for example a UI-heavy app with
  little logic). Separate state management inside the app instead.

## Structure

```mermaid
flowchart TB
    CLI["cli: args, exit codes, text output"] --> CORE
    GUI["gui: windows, view models"] --> CORE
    SVC["service: HTTP or IPC API"] --> CORE
    BIND["bindings: Python, Node, Swift"] --> CORE
    CORE["core library: domain, use cases, public API"]
    CORE --> PORTS["ports: storage, clock, network"]
```

- The **core** exposes a documented public API. It does not print, read
  arguments, exit the process, or assume a working directory.
- Each **front end** parses input, calls the core, and formats output. It
  owns presentation concerns only: flags, exit codes, colours, widgets,
  HTTP status codes.
- Platform services the core needs are passed in as
  [ports](ports-and-adapters.md).

Typical layouts:

```text
# Rust (Cargo workspace)
crates/render-core/  crates/render-cli/  crates/render-ffi/

# Python (uv workspace or one package with extras)
packages/engine/  packages/engine-cli/   # or src/engine/ + src/engine/cli.py

# Swift (one package, several targets)
Sources/EngineCore/  Sources/engine-cli/  Sources/EngineApp/

# TypeScript (workspaces)
packages/core/  packages/cli/  packages/web/
```

## Boundaries and contracts

- The core's public API is a contract. Version it with semver if anything
  outside the repo uses it.
- Front ends depend on the core; the core never depends on a front end.
- Errors leave the core as typed values. Each front end maps them to its own
  form (exit code, dialog, HTTP status).
- Long operations report progress through a callback or stream the core
  defines, not by printing.
- Cancellation is part of the API (token, context, task cancellation).

## Language notes

### Python

Put the core in `src/<pkg>/` with no `print` or `sys.exit`. Add the CLI as a
`[project.scripts]` entry point using `argparse`, Click, or Typer. Offer the
CLI as an optional extra (`pip install engine[cli]`) if its dependencies are
heavy.

### Rust

Core as a library crate, CLI as a binary crate using `clap`. Use `thiserror`
for typed errors in the core and `anyhow` (or `miette`) only in binaries.
For other languages, add an FFI crate (see
[in-process bridge](composition/in-process-bridge.md)).

### Swift

A library target for the core and an executable target for the CLI with
`swift-argument-parser`. The app target (SwiftUI or AppKit) depends on the
core target. Keep the core building on Linux by avoiding UI frameworks in it.

### C++

A library target for the core and executables for front ends. Use CLI11 or
cxxopts for argument parsing. Export the core with an install rule and a
`<name>Config.cmake` so other CMake projects can `find_package` it.

### Dart (Flutter)

A pure Dart package for the core (no `flutter` dependency) so it runs in
`dart test` and on servers. The Flutter app and any `dart` CLI (using
`package:args`) depend on it.

### TypeScript

A core package with no Node-only or DOM-only APIs, or with those behind
ports. A CLI package using `commander` or `yargs` with a `bin` entry, and a
web package. Publish types with the core.

## Testing

- Most tests target the core API directly.
- Each front end has a few tests that check parsing and output mapping,
  using a fake or a small real core.
- CLI: snapshot tests of `--help` and of output for fixed inputs.
- Run one end-to-end test per front end in CI.

## Pitfalls

- Logic creeping into the CLI because it is the first front end.
- The core reading environment variables or config files directly. Pass
  configuration in (see [configuration layering](configuration-layering.md)).
- Global state or singletons in the core that break when two front ends run in
  one process (for example GUI plus embedded server).
- Core API shaped for one front end only.

## Related

- [Ports and adapters](ports-and-adapters.md)
- [Client-server API](client-server-api.md)
- [In-process bridge](composition/in-process-bridge.md)
- [Process boundary contract](composition/process-boundary-contract.md)
