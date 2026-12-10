# Event-driven

Components announce facts as events and other components react to them,
either through an in-process event bus or an external message broker.

## Use when / Avoid when

Use when:

- Several components must react to the same fact and the producer should not
  know who they are (audit log, search index, notifications).
- Modules in a [modular monolith](modular-monolith.md) need loose coupling.
- Work can happen later or elsewhere, and the producer must not wait.
- Services need to exchange data across processes or machines with buffering.

Avoid when:

- The caller needs an answer now. Use a direct call or
  [client-server API](client-server-api.md).
- The flow has a fixed sequence of steps. A [pipeline](pipeline.md) or a
  plain function is easier to follow and debug.
- There is one producer and one consumer in the same process. Call the
  function.

## Structure

```mermaid
flowchart LR
    subgraph InProcess["In-process bus"]
        P1["orders module"] -->|"OrderPlaced"| BUS["event bus"]
        BUS --> H1["billing handler"]
        BUS --> H2["audit handler"]
    end
    subgraph Distributed["External broker"]
        P2["service A"] -->|"publish"| OUTBOX["outbox table"]
        OUTBOX -->|"relay"| BRK["broker topic"]
        BRK --> C1["service B consumer"]
        BRK --> C2["service C consumer"]
    end
```

**Events vs commands.**

- An **event** states a fact in the past tense: `OrderPlaced`. It has zero or
  more subscribers. The producer does not care what happens next.
- A **command** asks one receiver to do something: `ChargeCard`. It has
  exactly one handler and may fail.

Do not disguise commands as events. If the producer needs the outcome, it is a
command.

**In-process bus vs broker.**

| Concern | In-process bus | External broker |
| --- | --- | --- |
| Delivery | Function calls, same process | Network, at-least-once |
| Durability | Lost on crash unless persisted | Durable topics or queues |
| Ordering | Call order | Per partition or queue only |
| Tools | Language primitives | NATS, Kafka, RabbitMQ, Redis Streams, cloud queues |

Start in-process. Move to a broker when you need durability across restarts,
cross-process delivery, or independent scaling.

## Boundaries and contracts

- Each event type has an owner (the producer) and a versioned schema. Treat
  published events as a [contract](../practices/contracts.md); use a
  [shared schema](composition/shared-schema.md) across languages.
- Events carry an id, type, version, timestamp, and the minimum data
  consumers need. CloudEvents is a reasonable envelope standard.
- **Ordering**: guaranteed only within a key (for example per order id). Do
  not depend on global order.
- **Idempotency**: brokers deliver at least once. Consumers store processed
  event ids or make handlers naturally idempotent.
- **Atomic publish**: write the event to an outbox table in the same
  transaction as the state change, then relay it. Otherwise a crash between
  the two loses or invents events.
- Handlers in-process must not throw into the producer. Catch, log, and retry
  or dead-letter.

## Language notes

### Python

A small dict of type to handler list is often enough. `blinker` provides
signals. For async, dispatch with `asyncio.TaskGroup` (3.11+). Broker clients:
`nats-py`, `confluent-kafka`, `aio-pika`. Define events as frozen
`dataclasses` or Pydantic models.

### Rust

Use `tokio::sync::broadcast` for fan-out or `mpsc` per subscriber. Model
events as an `enum` so handlers match exhaustively. Broker clients:
`async-nats`, `rdkafka`, `lapin`. Derive `serde` for the wire form.

### Swift

`AsyncStream` per subscriber or Combine `PassthroughSubject` on Apple
platforms. `NotificationCenter` is stringly typed; prefer typed streams. Model
events as an `enum` with associated values conforming to `Sendable`.

### C++

A typed signal library (Boost.Signals2, or a small hand-written observer
list) for in-process events. Use `std::variant` for event types and
`std::visit` in handlers. Watch lifetimes: unsubscribe before handlers are
destroyed.

### Dart (Flutter)

`StreamController.broadcast()` for in-process events. Bloc and Riverpod
provide state streams for UI. Model events as `sealed class` hierarchies
(Dart 3) for exhaustive `switch`.

### TypeScript

`EventTarget` (browser and Node) or Node `EventEmitter`. For type safety use a
typed map of event names to payloads, or `mitt`. Model events as
discriminated unions. Broker clients: `nats`, `kafkajs`, `amqplib`.

## Testing

- Unit-test handlers by calling them with event values directly.
- Test that producers emit the expected events using a recording bus.
- Test duplicate delivery and out-of-order delivery for each consumer.
- Validate event fixtures against the schema on both producer and consumer.

## Pitfalls

- Event chains nobody can trace. Add correlation ids and log them.
- Events that carry whole entities, coupling consumers to producer internals.
- Hidden synchronous dependence: a handler failure that silently breaks the
  main flow.
- Using a broker before you need one.

## Related

- [Modular monolith](modular-monolith.md)
- [Pipeline](pipeline.md)
- [Shared schema](composition/shared-schema.md)
- [State machine](state-machine.md)
