# Pipeline

Process data through a sequence of independent stages connected by bounded
channels, so each stage does one job and slow stages push back on fast ones.

Also called pipes and filters.

## Use when / Avoid when

Use when:

- Data flows one way through clear steps: read, parse, transform, enrich,
  write.
- Steps have different costs and benefit from running concurrently.
- Input is large or unbounded (streams, logs, sensor data, media frames).
- Stages should be reusable or reordered.

Avoid when:

- Steps need shared mutable state or many back-and-forth calls.
- The whole job fits in memory and runs quickly. A plain loop is clearer.
- The flow branches on business decisions. Use a
  [state machine](state-machine.md) or ordinary code.

## Structure

```mermaid
flowchart LR
    SRC["Source"] -->|"bounded queue"| S1["Parse"]
    S1 -->|"bounded queue"| S2["Transform x N workers"]
    S2 -->|"bounded queue"| S3["Write"]
    S1 -.->|"bad records"| DLQ["Dead-letter sink"]
    S2 -.->|"errors"| DLQ
```

- **Source** produces items. **Sink** consumes them. **Stages** in between
  take one input type and produce one output type.
- **Bounded channels** between stages provide **backpressure**: when a queue is
  full, the upstream stage waits. Unbounded queues hide overload until memory
  runs out.
- A slow stage can run as several workers reading from the same queue. This
  may reorder items; restore order with sequence numbers if needed.
- **Errors** are data: route bad items to a dead-letter sink with the reason,
  and keep going. Fail the whole pipeline only on systemic errors.
- **Shutdown**: the source closes its output; each stage drains and closes its
  own output. Cancellation flows through a shared token.

## Boundaries and contracts

- Each stage has a typed input and output. Document the item schema when
  stages run in different processes or languages.
- Stages are pure where possible. Side effects belong in sources and sinks.
- Decide delivery semantics up front: at-most-once, at-least-once, or
  effectively-once with idempotent sinks and checkpoints.
- Expose per-stage metrics: items in, items out, errors, queue depth, latency.
  Queue depth shows the bottleneck.

## Language notes

### Python

Generators chain lazily for single-threaded pipelines. For concurrency, use
`asyncio.Queue(maxsize=N)` between tasks, or `queue.Queue(maxsize=N)` with
threads for blocking I/O. CPU-bound stages need processes
(`ProcessPoolExecutor`) because of the GIL on standard builds.

### Rust

Iterator adapters for in-memory pipelines; `rayon` for data-parallel stages.
For async streams, use `tokio::sync::mpsc::channel(N)` (bounded) between
tasks, or `futures::Stream` combinators. `crossbeam-channel` bounded channels
for threads.

### Swift

`AsyncSequence` and `AsyncStream` chain stages with structured concurrency.
`AsyncStream` buffering defaults to unbounded; set a
`bufferingPolicy` or use `AsyncChannel` from `swift-async-algorithms` for
real backpressure.

### C++

C++20 ranges for lazy in-memory pipelines. For concurrent stages, use a
bounded blocking queue (mutex plus condition variables) per link, or Intel
oneTBB `parallel_pipeline`, which has built-in token limits.

### Dart (Flutter)

`Stream` transformations (`map`, `asyncMap`, `expand`) form a pipeline.
Single-subscription streams pause upstream when the listener pauses, which
gives backpressure. Run heavy stages in an isolate (`Isolate.run`).

### TypeScript

Node streams with `stream.pipeline()` handle backpressure and errors; Web
Streams (`ReadableStream.pipeThrough`) do the same in browsers and Node.
Async generators work for simple cases but do not buffer.

## Testing

- Unit-test each stage with in-memory inputs and outputs.
- Test the assembled pipeline with a small fixture source and a collecting sink.
- Test backpressure: a slow sink must not grow memory without bound.
- Test shutdown and cancellation mid-stream; nothing should hang.
- Test the dead-letter path with malformed inputs.

## Pitfalls

- Unbounded queues.
- A stage that swallows errors so items vanish silently.
- Too many tiny stages, where queue overhead exceeds work.
- Assuming order is preserved after a parallel stage.

## Related

- [Event-driven](event-driven.md)
- [Supervisor and workers](supervisor-and-workers.md)
- [Process boundary contract](composition/process-boundary-contract.md)
