# ADR-0001: Record architecture decisions

- Status: Accepted
- Date: <!-- TODO(kit): the date this project adopted ADRs (YYYY-MM-DD). -->
- Supersedes: none

## Context

People and coding agents work on this project across many sessions. A choice
that is not written down gets reopened, forgotten, or silently worked around.
Some choices are expensive to reverse: boundaries between components, data
formats, platforms, key dependencies.

## Decision

Record hard-to-reverse and cross-cutting product and technical choices as
architecture decision records in `docs/decisions/NNNN-title.md`, using
[template.md](template.md).

- How we work is not an ADR. Process rules live in `AGENTS.md`; which
  practices we follow, and why, in `docs/standards.md`.

- Status is `Proposed`, `Accepted`, or `Superseded by ADR-NNNN`.
- Agents propose; only humans accept.
- An accepted ADR is not rewritten. A new ADR supersedes it. Typo fixes are
  allowed.
- Work that conflicts with an accepted ADR stops, and a superseding ADR is
  proposed instead of a workaround.

## Consequences

- Reasons survive turnover of people, machines, and agent sessions.
- Agents have a clear rule for when to stop and ask.
- Writing an ADR takes time, so they are kept for choices that matter.

## Alternatives considered

- Decisions in issues or chat only: hard to find later, and not versioned
  with the code.
- Decisions in a single design document: edits erase the history of why
  something changed.
