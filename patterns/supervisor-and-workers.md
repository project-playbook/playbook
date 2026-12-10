# Supervisor and workers

A supervisor process starts worker processes, watches their health, restarts
them with backoff when they fail, and shuts them down in order.

## Use when / Avoid when

Use when:

- Parts of the system may crash or hang and must not take the rest down
  (native code, third-party plugins, model runners, hardware drivers).
- Workers are written in different languages or need different permissions.
- The system runs as a desktop or edge application without an external
  orchestrator.

Avoid when:

- A platform supervisor already exists and fits: systemd, launchd, Windows
  services, Kubernetes, Docker restart policies. Use it and keep the app
  simple.
- Work is short and stateless. A thread or task pool is enough.
- In-process isolation is enough (actors, tasks with timeouts).

## Structure

```mermaid
flowchart TB
    SUP["Supervisor"] -->|"spawn, env, args"| W1["Worker A"]
    SUP -->|"spawn"| W2["Worker B"]
    W1 -->|"ready, heartbeat"| SUP
    W2 -->|"ready, heartbeat"| SUP
    SUP -->|"stop signal"| W1
    SUP -->|"stop signal"| W2
    SUP --> LOG["Logs and status API"]
```

```mermaid
stateDiagram-v2
    [*] --> Starting
    Starting --> Running: ready message
    Starting --> Backoff: exit or start timeout
    Running --> Backoff: crash or failed health check
    Backoff --> Starting: delay elapsed
    Backoff --> Failed: restart budget exhausted
    Running --> Stopping: shutdown requested
    Stopping --> Stopped: exit within grace period
    Stopping --> Stopped: killed after grace period
    Failed --> [*]
    Stopped --> [*]
```

- **Start**: spawn with an explicit environment, working directory, and
  arguments. Wait for a `ready` message before routing work.
- **Health**: heartbeats over the control channel or a health endpoint. A
  worker that misses N beats is treated as hung.
- **Restart**: exponential backoff with jitter (for example 0.5 s doubling to
  30 s), reset after a period of stable running. Stop restarting after a
  budget (for example 5 restarts in 60 s) and report `Failed`.
- **Shutdown**: send a polite stop (message or SIGTERM), wait a grace period,
  then force kill. Stop workers in reverse start order.
- **Orphans**: workers must exit when the supervisor dies. Watch the parent
  (stdin EOF, parent PID check, or OS job objects and process groups).

## Boundaries and contracts

- The control protocol (ready, heartbeat, stop, status) is a contract. Use a
  [process boundary contract](composition/process-boundary-contract.md):
  JSON lines over stdio or a local socket is usually enough.
- Keep the control channel separate from the work channel when work is large
  or streaming.
- Workers log to stderr in a structured format; the supervisor collects and
  labels the logs.
- Model worker lifecycle as an explicit [state machine](state-machine.md).

## Language notes

### Python

`asyncio.create_subprocess_exec` gives async pipes and `wait()`. Use
`process.terminate()` then `kill()` after a timeout. For in-Python worker
pools, `concurrent.futures.ProcessPoolExecutor` handles crashes by raising
`BrokenProcessPool`; it does not restart.

### Rust

`tokio::process::Command` with `kill_on_drop(true)` and
`tokio::time::timeout`. Use `tokio::signal` for shutdown signals. The `nix`
crate sends SIGTERM on Unix; on Windows use job objects through
`windows-sys`.

### Swift

`Foundation.Process` with pipes on macOS and Linux. On Apple platforms,
`launchd` agents or XPC services may replace a custom supervisor; XPC also
restarts services on demand.

### C++

No standard process API. Use Boost.Process, `reproc`, or platform calls
(`posix_spawn`, `CreateProcess`). Use process groups on Unix and job objects
on Windows so children die with the parent.

### Dart (Flutter)

`dart:io` `Process.start` with `exitCode` future and `kill()`. Not available
on web, and restricted on iOS and Android, where the OS manages processes.
On mobile, use isolates for in-process isolation instead.

### TypeScript

Node `child_process.spawn` with `AbortSignal` and the `exit` event. Use
`worker_threads` for CPU work that needs no crash isolation. In Electron,
`utilityProcess` is the supported way to run background processes.

## Testing

- A fake worker binary or script that can be told to crash, hang, exit slowly,
  or ignore SIGTERM. Test each path.
- Inject the clock so backoff can be tested without real waits.
- Test that killing the supervisor leaves no orphan processes.
- Run on every target OS; signal and process semantics differ.

## Pitfalls

- Restart loops without backoff that burn CPU and flood logs.
- Treating "process alive" as "healthy". Hung workers stay alive.
- Pipes that fill up because nobody reads stderr, which blocks the worker.
- Assuming POSIX signals on Windows.
- Losing in-flight work on restart. Make work idempotent or acknowledge it.

## Related

- [State machine](state-machine.md)
- [Process boundary contract](composition/process-boundary-contract.md)
- [Plugin modules](plugin-modules.md)
- [Pipeline](pipeline.md)
