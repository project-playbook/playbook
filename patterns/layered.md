# Layered

Split an application into presentation, application, domain, and
infrastructure layers, where each layer depends only on the layers below it.

## Use when / Avoid when

Use when:

- The application has real business rules that deserve a home of their own.
- Several entry points (UI, CLI, HTTP) share the same use cases.
- The team wants a structure that most developers and agents recognise at once.

Avoid when:

- The program is a small script or a thin wrapper around one library. Layers
  add files without adding clarity.
- The domain must be fully isolated from frameworks and storage. Use
  [ports and adapters](ports-and-adapters.md), which inverts the dependency on
  infrastructure.
- Features change independently and teams own them. Slice by feature first
  ([modular monolith](modular-monolith.md)) and layer inside each feature.

## Structure

```mermaid
flowchart TD
    P["Presentation (UI, CLI, HTTP handlers)"] --> A["Application (use cases)"]
    A --> D["Domain (entities, rules)"]
    A --> I["Infrastructure (DB, files, network)"]
    I --> D
```

- **Presentation** turns input into calls on use cases and turns results into
  output. No business rules.
- **Application** coordinates one use case: load data, call domain logic,
  save, emit results. It owns transactions and authorisation checks.
- **Domain** holds entities, value objects, and rules. It has no I/O.
- **Infrastructure** talks to databases, files, clocks, and networks.

In the strict form each layer calls only the next layer down. In the relaxed
form a layer may call any layer below it. Pick one and write it down in
`docs/architecture/`. The relaxed form is the common choice.

A typical layout:

```text
src/
  presentation/   cli.*, http.*
  application/    create_order.*, list_orders.*
  domain/         order.*, money.*
  infrastructure/ order_store_sqlite.*, clock.*
```

## Boundaries and contracts

- Dependencies point down. A lower layer never imports an upper one.
- Data crossing the presentation boundary uses plain request and response
  types, not domain objects or ORM rows.
- Errors from infrastructure are translated into application errors before
  they reach presentation.
- Enforce the direction with a tool, not only with review (see language notes).

## Language notes

### Python

Use one package per layer under `src/<pkg>/`. Enforce direction with
`import-linter` and a `layers` contract in `pyproject.toml`. Keep the domain
free of framework imports so it runs in plain `pytest` without fixtures.

### Rust

Use modules (`mod domain; mod application;`) in one crate for small apps. For
hard enforcement split layers into crates in a Cargo workspace; the compiler
then rejects upward imports because the dependency does not exist.

### Swift

Make each layer a SwiftPM target (`Domain`, `Application`, `Infrastructure`,
`App`) and declare dependencies in `Package.swift`. Targets cannot import
undeclared targets, so the direction is enforced by the build. Keep `Domain`
free of `Foundation` networking and UI frameworks.

### C++

Make each layer a CMake library target and link with
`target_link_libraries(application PUBLIC domain)`. Put public headers under
`include/<layer>/`. Use `PRIVATE` linkage for infrastructure details so they
do not leak into dependants.

### Dart (Flutter)

Use folders under `lib/src/` for small apps, or separate packages in a
workspace for larger ones. Widgets are presentation; keep state management
(Bloc, Riverpod, or `ChangeNotifier`) in the application layer. Check imports
with a custom lint or a simple test that scans `import` lines.

### TypeScript

Use folders or workspace packages per layer. Enforce direction with
`eslint-plugin-boundaries`, `dependency-cruiser`, or the
`import/no-restricted-paths` rule. Path aliases (`@domain/*`) make imports
readable but do not enforce anything by themselves.

## Testing

- Domain: fast unit tests with no I/O. Most tests live here.
- Application: tests with fake infrastructure (in-memory stores, fixed clock).
- Infrastructure: integration tests against the real dependency (a temporary
  SQLite file, a container) kept small in number.
- Presentation: a few end-to-end tests through the real entry point.

## Pitfalls

- Anaemic domain: all logic ends up in application services and the domain is
  bags of fields. Move rules next to the data they guard.
- Leaking ORM or HTTP types upward or downward.
- Pass-through layers that only forward calls. Skip a layer when it adds
  nothing; the relaxed form allows this.
- One huge `services` module. Split use cases into one file each.

## Related

- [Ports and adapters](ports-and-adapters.md)
- [Modular monolith](modular-monolith.md)
- [Data access](data-access.md)
- [Core library with front ends](core-library-with-frontends.md)
