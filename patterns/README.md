# Patterns

Patterns describe how to **structure** a project: its parts, their
boundaries, and how they talk. The [practices](../practices/) describe the
**process**: branching, checks, contracts, decisions, and agent instructions.
A project usually picks a few practices and one to three patterns.

Each pattern is language-neutral, with notes for Python, Rust, Swift, C++,
Dart (Flutter), and TypeScript. Every file has the same sections:

- **Use when / Avoid when**: enough to choose or reject the pattern.
- **Structure**: a Mermaid diagram and a typical layout.
- **Boundaries and contracts**: the rules that keep the structure intact.
- **Language notes**: idiomatic mechanisms per stack.
- **Testing**, **Pitfalls**, **Related**.

The `playbook` skill uses these files when creating a project. It asks about
requirements, proposes one or more patterns with reasons, and waits for a
human to confirm before scaffolding. The chosen patterns go into
`PROJECT_CONTEXT.md` and `docs/architecture/`. Choosing a pattern is a
Tier 1 decision; record hard-to-reverse choices in an ADR.

## How to choose

Start from the shape of the problem, not from a favourite pattern. Combine
answers: a desktop app might be a core library with front ends, organised in
layers, with a state machine for its sync lifecycle.

```mermaid
flowchart TD
    START["What are you building?"] --> Q1{"More than one front end or language uses the logic?"}
    Q1 -->|"yes"| CORE["core-library-with-frontends"]
    Q1 -->|"no"| Q2
    CORE --> Q2{"Real business rules or external systems to swap?"}
    Q2 -->|"rules, few integrations"| LAY["layered"]
    Q2 -->|"many integrations or must stay framework-free"| HEX["ports-and-adapters"]
    Q2 -->|"neither"| Q3
    LAY --> Q3{"Several features with separate owners?"}
    HEX --> Q3
    Q3 -->|"yes, built together"| MM["modular-monolith"]
    Q3 -->|"yes, added by others at run time"| PLUG["plugin-modules"]
    Q3 -->|"no"| Q4
    MM --> Q4{"Runs as a service other processes call?"}
    PLUG --> Q4
    Q4 -->|"yes"| API["client-server-api"]
    Q4 -->|"no"| Q5
    API --> Q5{"Parts may crash or need isolation?"}
    Q5 -->|"yes"| SUP["supervisor-and-workers"]
    Q5 -->|"no"| DONE["Add cross-cutting patterns as needed"]
    SUP --> DONE
```

Cross-cutting patterns apply inside almost any structure:

- Data flows one way through steps: [pipeline](pipeline.md).
- Components react to facts without knowing each other:
  [event-driven](event-driven.md).
- Something has a lifecycle: [state machine](state-machine.md).
- Data is stored: [data access](data-access.md).
- Settings come from several places:
  [configuration layering](configuration-layering.md).

When in doubt, choose the simpler pattern. Moving from layered to ports and
adapters, or from a modular monolith to services, is easier than the reverse.

## Combining stacks

When a project uses more than one language or repository, add a
**composition pattern**. These describe how stacks connect and how the build
holds together:

```mermaid
flowchart LR
    Q{"How do the stacks connect?"} -->|"separate processes"| PBC["process-boundary-contract"]
    Q -->|"same process"| IPB["in-process-bridge"]
    PBC --> SS["shared-schema (if many messages or languages)"]
    IPB --> BO["build-orchestration"]
    SS --> BO
    BO --> R{"One repo or several?"}
    R -->|"one"| MONO["monorepo-multi-stack"]
    R -->|"several"| MRW["multi-repo-workspace"]
```

Every multi-stack project uses build orchestration (one `just check`) and one
of the repository layouts. Boundaries follow the
[contracts practice](../practices/contracts.md); multi-repo process rules are
in the [multi-repo workspace practice](../practices/multi-repo-workspace.md).

## Index

### Structure patterns

| Pattern | Intent | Typical stacks |
| --- | --- | --- |
| [Layered](layered.md) | Presentation, application, domain, infrastructure layers with downward dependencies | Any; web services, desktop apps |
| [Ports and adapters](ports-and-adapters.md) | Core owns interfaces; swappable adapters do I/O | Any; Rust, Python, TypeScript services |
| [Modular monolith](modular-monolith.md) | Feature modules with enforced public APIs in one deployable | Python, Rust, TypeScript, Swift apps |
| [Plugin modules](plugin-modules.md) | Host loads modules via manifest and versioned plugin API | Python, TypeScript, C++; Rust via C ABI or Wasm |
| [Core library with front ends](core-library-with-frontends.md) | Behaviour in a library; CLI, GUI, service stay thin | Rust, Python, Swift, C++, Dart |
| [Supervisor and workers](supervisor-and-workers.md) | Start, monitor, restart, and stop worker processes | Rust, Python, Swift, TypeScript desktop or edge |
| [Event-driven](event-driven.md) | React to facts via in-process bus or broker | Any; services, UI state |
| [Pipeline](pipeline.md) | Staged processing with bounded channels and backpressure | Rust, Python, C++, TypeScript data and media |
| [Client-server API](client-server-api.md) | Versioned HTTP, gRPC, or local IPC service with one error model | Any server stack; Dart and Swift clients |
| [Configuration layering](configuration-layering.md) | Defaults, files, env, flags; validated; secrets apart | Any CLI or service |
| [State machine](state-machine.md) | Explicit states and transitions for lifecycles | Any; connections, jobs, UI flows |
| [Data access](data-access.md) | Repositories and gateways, migrations, fakes | Any with persistent data |

### Composition patterns

| Pattern | Intent | Typical stacks |
| --- | --- | --- |
| [Process boundary contract](composition/process-boundary-contract.md) | Processes in different languages share a provider-owned versioned contract | Swift or Flutter app with Rust or Python engine; CLI plus daemon |
| [In-process bridge](composition/in-process-bridge.md) | FFI with explicit ownership, error, and thread rules | Rust or C++ core with Python, Swift, Dart, Node bindings |
| [Shared schema](composition/shared-schema.md) | One schema source, generated code per language, drift checks | protobuf, JSON Schema, OpenAPI across any stacks |
| [Build orchestration](composition/build-orchestration.md) | One `just` entry point over native build systems | Any multi-stack repo or workspace |
| [Multi-repo workspace](composition/multi-repo-workspace.md) | Components as submodules; branch-based development; tagged pins at release | Public library plus private app; separately released parts |
| [Monorepo multi-stack](composition/monorepo-multi-stack.md) | Several stacks in one repo with path-filtered CI | Engine plus app plus web, released together |

## Adding or changing a pattern

Use the file format above. Keep each file practical: concrete layouts, real
and well-established tools, and clear reasons to avoid the pattern. Patterns
discovered in a project flow back through the `promote-practice` skill.
