# Modular monolith

Build one deployable application out of feature modules that talk only
through declared public interfaces, with boundaries enforced by tooling.

## Use when / Avoid when

Use when:

- The application has several distinct features or subdomains (billing,
  catalogue, accounts) that change at different rates.
- You want the option to extract a service later without paying for
  distributed systems now.
- More than one person or agent works in parallel and needs clear ownership.

Avoid when:

- The application is small enough to hold in your head. Use
  [layered](layered.md).
- Modules must be deployed, scaled, or released independently today. Use
  separate services with a [process boundary contract](composition/process-boundary-contract.md).
- Third parties must add features without rebuilding. Use
  [plugin modules](plugin-modules.md).

## Structure

```mermaid
flowchart TB
    APP["app: composition root"] --> ORD["orders module"]
    APP --> CAT["catalogue module"]
    APP --> ACC["accounts module"]
    ORD -- "public API only" --> CAT
    ORD -- "public API only" --> ACC
    subgraph ORDI["orders internals"]
        OD["domain"]
        OS["storage"]
    end
    ORD --> ORDI
    SH["shared kernel: ids, money, errors"]
    ORD --> SH
    CAT --> SH
    ACC --> SH
```

- Each **module** owns a feature end to end: its domain, use cases, and
  storage tables. Inside, it may use [layered](layered.md) or
  [ports and adapters](ports-and-adapters.md).
- Each module exposes a small **public API** (functions, types, events).
  Everything else is internal.
- A **shared kernel** holds a few stable types. Keep it tiny.
- The **app** wires modules together and owns process start-up.

```text
modules/
  orders/     api.*  internal/...
  catalogue/  api.*  internal/...
  accounts/   api.*  internal/...
shared/       ids.*, money.*
app/          main.*
```

## Boundaries and contracts

- No module reads another module's tables. Ask through its API or listen to
  its events.
- Dependencies between modules form a directed acyclic graph. Cycles are a
  sign that a boundary is wrong.
- Cross-module calls use module-owned request and response types.
- Prefer in-process [events](event-driven.md) for "something happened" and
  direct API calls for "do this and tell me the result".
- Record module boundaries and allowed dependencies in
  `docs/architecture/modules.md` with a Mermaid diagram.

## Language notes

### Python

One package per module under `src/<app>/modules/`. Mark internals with a
leading underscore package (`_internal`) and expose `api.py`. Enforce with
`import-linter` contracts (`independence`, `forbidden`, `layers`). For hard
isolation use a uv workspace with one project per module.

### Rust

One crate per module in a Cargo workspace. Use `pub` only on the API and
`pub(crate)` elsewhere. The crate graph enforces the dependency rules; cycles
are impossible at the crate level. Share versions with
`[workspace.dependencies]`.

### Swift

One SwiftPM target per module. Mark the API `public` and the rest `internal`
(the default). Use `package` access (Swift 5.9+) for symbols shared across
targets in the same package but not with outside users.

### C++

One CMake library target per module with `include/<module>/` for the public
headers and `src/` for private ones. Use `target_include_directories(... PRIVATE src)`
so other modules cannot include internals. C++20 modules can help but tooling
support still varies; headers plus targets are the portable choice.

### Dart (Flutter)

One package per module in a pub workspace (Dart 3.6+) or a Melos-managed
repo. Put internals under `lib/src/` and export the API from `lib/<module>.dart`;
the `implementation_imports` lint flags imports of another package's `src/`.

### TypeScript

One workspace package per module (npm, pnpm, or Yarn workspaces). Use the
`exports` field in `package.json` to hide internals. Add `dependency-cruiser`
or Nx module boundary rules to catch cycles and forbidden imports. Project
references (`tsc -b`) speed up builds and enforce declared dependencies.

## Testing

- Unit and use-case tests live inside each module and use only its API and
  fakes for other modules.
- A boundary test (the linter or crate graph) runs in `just check`.
- A thin set of application tests exercises modules wired together.

## Pitfalls

- A growing shared kernel that becomes a dumping ground.
- Shared database tables, which couple modules more than shared code does.
- Modules cut by technical layer (`controllers`, `models`) instead of feature.
- Calling internals "just this once". Boundary checks must fail the build.

## Related

- [Layered](layered.md)
- [Event-driven](event-driven.md)
- [Plugin modules](plugin-modules.md)
- [Monorepo multi-stack](composition/monorepo-multi-stack.md)
