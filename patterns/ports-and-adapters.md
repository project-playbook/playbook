# Ports and adapters

Keep the core of an application free of I/O by talking to the outside world
only through interfaces (ports) that the core owns, implemented by swappable
adapters.

Also called hexagonal architecture.

## Use when / Avoid when

Use when:

- The core logic must outlive its frameworks, databases, or transports.
- The same core runs with different infrastructure (desktop and server, local
  file and cloud store, real and simulated hardware).
- You want most tests to run without network, disk, or clocks.

Avoid when:

- The application is mostly CRUD over one database. A plain
  [layered](layered.md) design with a [repository](data-access.md) is enough.
- There is only one adapter per port and no plan for a second, and the extra
  interface makes code harder to follow. Add the port when the second adapter
  or the test need appears.

## Structure

```mermaid
flowchart LR
    subgraph Driving["Driving adapters"]
        CLI["CLI"]
        HTTP["HTTP handler"]
    end
    subgraph Core["Core"]
        IN["Inbound port: use case API"]
        LOGIC["Domain and use cases"]
        OUT["Outbound ports: Store, Clock, Notifier"]
    end
    subgraph Driven["Driven adapters"]
        DB["SQL store"]
        MEM["In-memory store"]
        MAIL["Email notifier"]
    end
    CLI --> IN
    HTTP --> IN
    IN --> LOGIC
    LOGIC --> OUT
    DB -. implements .-> OUT
    MEM -. implements .-> OUT
    MAIL -. implements .-> OUT
```

- **Inbound (driving) ports** are the operations the core offers.
- **Outbound (driven) ports** are what the core needs from the world. The core
  defines them in its own terms (`OrderStore.save(order)`, not `INSERT`).
- **Adapters** translate between a technology and a port.
- **Composition root**: one place (usually `main`) builds adapters and passes
  them into the core. Nothing else chooses implementations.

```text
core/        domain, use cases, port interfaces
adapters/    sql_store, http_api, cli, email
app/         main: wires adapters into core
```

## Boundaries and contracts

- The core depends on nothing outside itself except the language standard
  library and small pure libraries.
- Ports are owned by the core. Adapters depend on the core, never the reverse.
- Each port has a documented behaviour: errors, ordering, idempotency, and
  thread safety. Write a shared test suite for that behaviour (see Testing).
- Pass dependencies in through constructors or function arguments. Avoid
  global service locators.

## Language notes

### Python

Define ports as `typing.Protocol` classes (structural, no inheritance needed)
or `abc.ABC` when you want runtime checks on registration. Wire in a small
`main.py`; a DI framework is rarely needed. Run `mypy` or `pyright` so
adapters are checked against the protocol.

### Rust

Ports are traits. Use generics (`fn run<S: OrderStore>(s: &S)`) for zero-cost
static dispatch or `Box<dyn OrderStore>` / `Arc<dyn OrderStore>` when chosen at
runtime. Async traits work natively since Rust 1.75 for static dispatch; for
`dyn` use the `async-trait` crate. Put the core in its own crate so it cannot
depend on adapter crates.

### Swift

Ports are protocols. Use `any Store` existentials or generics with
`some Store`. Mark ports `Sendable` when adapters cross actor boundaries. Put
the core in a SwiftPM target with no dependency on adapter targets.

### C++

Ports are abstract classes with pure virtual functions and a virtual
destructor, held through `std::unique_ptr` or references. For static
dispatch, use templates constrained by C++20 concepts. Keep the core a CMake
library that links no adapter targets.

### Dart (Flutter)

Ports are `abstract class` or `abstract interface class` (Dart 3). Adapters
`implements` them. Inject through constructors; packages such as `get_it` or
Riverpod providers can serve as the composition root in Flutter apps.

### TypeScript

Ports are `interface` types. Adapters are classes or plain objects that
satisfy them structurally. Wire in `main.ts`; DI containers (InversifyJS,
tsyringe) are optional. Put the core in its own workspace package with no
dependency on Node or browser APIs.

## Testing

- Test the core through inbound ports with in-memory or fake adapters.
- Write one **port contract test suite** and run it against every adapter,
  including the fake. This keeps fakes honest.
- Test each real adapter against the real technology in a small set of
  integration tests.

## Pitfalls

- Ports shaped like the technology (`execute_sql`) instead of the domain need.
- Leaking adapter errors (`sqlite3.Error`) through the port.
- Wiring scattered across the codebase instead of one composition root.
- Too many tiny ports. Group by capability, not by method.

## Related

- [Layered](layered.md)
- [Data access](data-access.md)
- [Plugin modules](plugin-modules.md)
- [Core library with front ends](core-library-with-frontends.md)
