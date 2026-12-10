# State machine

Model a lifecycle as a finite set of named states and allowed transitions,
so illegal sequences cannot happen and behaviour in each state is explicit.

## Use when / Avoid when

Use when:

- An entity or process has a lifecycle: connection, job, order, download,
  worker process, document, device session.
- Bugs come from flag combinations (`is_running && !is_stopping && error == nil`).
- Events can arrive in any order and some must be ignored or rejected in
  certain states.
- The lifecycle must be persisted and resumed after a restart.

Avoid when:

- There are two states and one transition. A boolean is fine.
- The flow is a straight sequence with no branching or waiting. Write it as
  sequential code.

## Structure

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Connecting: connect
    Connecting --> Connected: handshake ok
    Connecting --> Backoff: error
    Backoff --> Connecting: timer
    Connected --> Disconnecting: close
    Connected --> Backoff: connection lost
    Disconnecting --> Idle: closed
```

Parts:

- **States**: a closed set. Data that only exists in one state lives in that
  state (for example `Connected { session }`), not in nullable fields.
- **Events**: inputs that may cause a transition.
- **Transition function**: `(state, event) -> (new state, effects)`. Keep it
  pure. It returns effects to perform (send, start timer, log) rather than
  performing them.
- **Effect runner**: executes effects and feeds results back as events.
- **Unhandled events**: decide per machine whether they are ignored, logged,
  or errors. Never let them silently corrupt state.

Hierarchical states (statecharts) help when many states share transitions
such as `cancel`. Add them only when the flat machine repeats itself.

## Boundaries and contracts

- Keep the diagram in `docs/architecture/` next to the code and update both in
  the same change. Generating the diagram from the transition table avoids
  drift.
- When states are persisted or sent to other components, the state names are
  part of a contract. Add new states carefully: older readers must handle
  unknown states.
- Use one owner per machine instance. Concurrent mutation needs a lock, an
  actor, or a single event queue.
- Store a version with persisted state for migrations.

## Language notes

### Python

Use an `enum.Enum` for simple states, or a union of frozen dataclasses for
states with data, and `match` statements (3.10+) in the transition function.
Type checkers can verify exhaustiveness with `assert_never`. Libraries such as
`transitions` exist; a hand-written function is often clearer.

### Rust

An `enum` with data per variant and a `match` in `fn next(self, event) -> (State, Vec<Effect>)`.
The compiler enforces exhaustiveness. For compile-time-checked transitions on
a single value, use the typestate pattern (one type per state, transitions
consume `self`).

### Swift

An `enum` with associated values and an exhaustive `switch`. Put the machine
in an `actor` when events come from several tasks. Swift's `~Copyable` types
can express typestate, but plain enums are usually enough.

### C++

`std::variant` of state structs and `std::visit` with an overload set.
Boost.SML and Boost.MSM provide declarative tables for larger machines. Mark
the transition function `noexcept` where possible and keep effects outside.

### Dart (Flutter)

`sealed class` hierarchy with an exhaustive `switch` expression (Dart 3).
Bloc models event-to-state transitions directly and suits UI lifecycles.

### TypeScript

A discriminated union (`{ kind: "connected"; session: Session }`) and a
`switch` on `kind` with a `never` check for exhaustiveness. XState provides
statecharts, visualisation, and actors for complex flows.

## Testing

- Table-driven tests over the transition function: for each state and event,
  expected next state and effects. Cheap because the function is pure.
- A test that every state is reachable and every non-final state has a way out.
- Property-based tests (Hypothesis, `proptest`, `fast-check`) sending random
  event sequences and checking invariants.
- Effect-runner tests with fake timers and I/O.

## Pitfalls

- Booleans that shadow the state (`state == Connected` but `socket == null`).
- Effects performed inside the transition, which makes tests slow and order
  fragile.
- A default branch that swallows new events or states. Prefer exhaustive
  matching so the compiler flags them.
- Timers that fire after the state has moved on. Tag timers with the state
  entry they belong to and ignore stale ones.

## Related

- [Supervisor and workers](supervisor-and-workers.md)
- [Event-driven](event-driven.md)
- [Data access](data-access.md)
