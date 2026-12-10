# Project context

Keep a durable re-entry document, `PROJECT_CONTEXT.md`, and a short
current-focus note, `docs/context.md`, so anyone can pick up the project
cold.

## Rule

- `PROJECT_CONTEXT.md` at the root answers, specifically for this project:
  - Intent: what the project is for.
  - Non-goals: what it deliberately does not do.
  - Maturity: prototype, alpha, in production, maintenance.
  - Architecture and boundaries, in a few lines, linking to
    `docs/architecture/`.
  - Constraints and durable decisions that must not change casually,
    linking to ADRs.
  - Validation: how to know the project works.
  - Next meaningful direction.
- Write it from real evidence: a project brief, the code, the issues. Leave a
  section short or say "unknown" rather than fill it with generic text.
- `docs/context.md` holds the current focus: what is being worked on now,
  what is blocked, what comes next. A few lines. It changes often;
  `PROJECT_CONTEXT.md` changes rarely.
- `AGENTS.md` tells agents to read both first.

## Why

People and agents lose context between sessions, machines, and months. A
re-entry document lets a newcomer, a returning maintainer, or a fresh agent
session understand intent and limits in minutes. Splitting durable context
from current focus keeps the durable file stable and the focus file honest.

Generic text is worse than none: it looks authoritative, costs reading
time, and tells an agent nothing it can act on.

## Variations

- Tiny or throwaway repositories may skip `docs/context.md` and keep a
  "Current focus" line in `PROJECT_CONTEXT.md`.
- A multi-repo workspace keeps `PROJECT_CONTEXT.md` in the workspace and in
  each component that has its own life.
- Some teams fold `PROJECT_CONTEXT.md` into the README. Prefer a separate
  file once the README serves outside readers.

## Adopt

- REUSE: `kit/common/PROJECT_CONTEXT.md`, `kit/common/docs/context.md`.
  Replace every `TODO(kit):` with project facts.
- REFERENCE: add to `AGENTS.md`:
  `Read PROJECT_CONTEXT.md, then docs/context.md (Project Playbook practice
  project-context, vX.Y.Z).`
- INSPIRE: keep the split between durable context and current focus, and
  the "no generic text" rule.

## Check

```sh
test -f PROJECT_CONTEXT.md && test -f docs/context.md
grep -n 'TODO(kit):' PROJECT_CONTEXT.md docs/context.md   # no output
```

Read `PROJECT_CONTEXT.md` and ask: could this paragraph describe any other
project? If yes, rewrite or delete it. Check that `docs/context.md` matches
the open items in `docs/work/STATUS.md`.

## Related

- [agent-instructions](agent-instructions.md)
- [work-files](work-files.md)
- [architecture-docs](architecture-docs.md)
- [decision-records](decision-records.md)
- [project-readme](project-readme.md)
