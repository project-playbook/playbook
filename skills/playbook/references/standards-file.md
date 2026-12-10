# The docs/standards.md file

Every project that uses the playbook keeps `docs/standards.md`. It answers one
question for people and agents: which playbook practices does this project
follow, how, and from which version?

## Format

```markdown
# Standards

This project uses [Project Playbook](https://github.com/project-playbook/playbook)
at version vX.Y.Z. Kit files copied from it are listed in `.kit.toml`.

| Practice | Mode | Version | Notes |
| --- | --- | --- | --- |
| [Branching](https://github.com/project-playbook/playbook/blob/vX.Y.Z/practices/branching.md) | REUSE | vX.Y.Z | Solo variant: no `next` branch |
| [Commits](https://github.com/project-playbook/playbook/blob/vX.Y.Z/practices/commits.md) | REUSE | vX.Y.Z | |
| [Architecture docs](https://github.com/project-playbook/playbook/blob/vX.Y.Z/practices/architecture-docs.md) | INSPIRE | vX.Y.Z | Diagrams live in `docs/design/` |
| [Contracts](https://github.com/project-playbook/playbook/blob/vX.Y.Z/practices/contracts.md) | DECLINED | vX.Y.Z | Single component; no boundaries yet |
```

Take the practice names and file names from `practices/README.md` of the
tag you use. The rows above only show the shape.

## Modes

| Mode | Meaning |
| --- | --- |
| REUSE | Kit files were copied (see `.kit.toml`) and adapted |
| REFERENCE | The project follows the practice as written at the pinned tag; `AGENTS.md` links to it |
| INSPIRE | The project adapted the idea; the notes say what differs and why |
| DECLINED | The project chose not to follow it; the notes say why |

## Rules

- One row per practice in `practices/README.md`. A missing row means "not yet
  decided", which is fine during an audit but should be resolved.
- The Version column is the playbook tag the decision was made against.
  Update it when an update or re-audit confirms the decision for a newer tag.
- Notes are short and factual. Record the human's reason, not yours.
- Durable, hard-to-reverse choices also get an ADR in `docs/decisions/`
  (`just adr new "<title>"`). Agents write ADRs with status Proposed; only a
  human accepts them.
