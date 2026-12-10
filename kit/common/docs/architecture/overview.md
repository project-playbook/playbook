# Architecture overview

How the parts of this project fit together. Each part's own docs hold the
detail; this page is the map. Update it, in the same branch, when a change
moves a boundary or changes how parts talk.

## Parts

<!-- TODO(kit): replace the diagram with the real parts and their connections. -->

```mermaid
flowchart LR
  user([User]) --> app[app]
  app -- "API" --> service[service]
  service --> store[(storage)]
```

## Boundaries

<!-- TODO(kit): one row per boundary; link its contract when it has one. -->

| Boundary | Provider | Consumers | Defined in |
| --- | --- | --- | --- |
| `app` -> `service` API | `service` | `app` | `docs/contracts/<name>.md` |

## Build and dependencies

<!-- TODO(kit): how the parts are built and which depends on which. -->
