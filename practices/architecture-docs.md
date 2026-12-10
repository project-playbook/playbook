# Architecture docs

Keep a short architecture description with Mermaid diagrams in
`docs/architecture/`, and update it in the same branch as any change to
behavior or boundaries.

## Rule

- `docs/architecture/overview.md` maps the system: components, what each
  owns, how they talk, where data lives, and what runs where.
- Use Mermaid for diagrams so they live as text, diff in review, and render
  on common hosting platforms. No binary diagram files as the source.
- Add focused documents as needed, for example
  `docs/architecture/data-flow.md` or `docs/architecture/<component>.md`.
  Keep each one about one topic.
- A change to behavior or boundaries updates the docs and diagrams in the
  same branch. "Docs later" is not done.
- Link decisions to ADRs and boundaries to contracts instead of repeating
  them.
- Describe what is true now. Planned changes belong in design files or
  ADRs until they ship.

Starting diagram:

```mermaid
flowchart LR
  user([User]) --> cli[example-cli]
  cli -->|JSON over stdio| engine[engine]
  engine --> store[(local store)]
  engine -->|HTTPS| service[service]
```

Overview outline:

```markdown
# Architecture overview

## Components     (one line each: name, responsibility, owner repo)
## Diagram        (Mermaid)
## Boundaries     (links to docs/contracts/)
## Data           (what is stored where; formats)
## Runtime        (processes, threads, platforms)
## Decisions      (links to ADRs)
```

## Why

Agents and new contributors need a map before they change anything; code
alone does not show intended boundaries. Text diagrams stay current because
they change in the same diff as the code and reviewers see both. Docs that
lag behind code mislead more than no docs, so the same-branch rule matters
more than the format.

## Variations

- Small single-component projects may keep a short "Architecture" section
  in `PROJECT_CONTEXT.md` instead.
- Larger systems may use the C4 model levels (context, container,
  component) as separate Mermaid diagrams.
- Generated diagrams (from code or build graphs) are fine as a supplement.
  Commit the generator, not only the output.

## Adopt

- REUSE: `kit/common/docs/architecture/overview.md`.
- REFERENCE: add to `AGENTS.md`:
  `A change to behavior or boundaries updates docs/architecture/ in the
  same branch (Project Playbook practice architecture-docs, vX.Y.Z).`
- INSPIRE: keep text diagrams, one overview map, and the same-branch rule.

## Check

```sh
test -f docs/architecture/overview.md
grep -c '```mermaid' docs/architecture/*.md
```

In review: when a branch changes a boundary (new process, new protocol,
moved responsibility), `docs/architecture/` changes in the same branch.

## Related

- [contracts](contracts.md)
- [decision-records](decision-records.md)
- [project-context](project-context.md)
- [planning-tiers](planning-tiers.md)
