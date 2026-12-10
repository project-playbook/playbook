# Planning tiers

Match planning effort to risk: small changes proceed with a one-line goal;
features and architecture get a written, human-approved design first.

## Rule

Two tiers:

| Tier | Examples | Before coding |
| --- | --- | --- |
| 0 | bug fix, small tweak, typo, test, docs fix | one-line goal in the work file |
| 1 | feature, new module, architecture change, library choice | design discussion, `design.md`, human approval |

- The agent proposes a tier with a reason. A human may override it.
- When unsure, use Tier 1.

Tier 1 flow:

1. Research: read the code, docs, ADRs, and relevant prior art.
2. Discuss one decision at a time. For each: options, pros, cons, and a
   recommendation. Never make a major choice silently.
3. Write `docs/work/<name>/design.md` with these sections:
   - Problem, goals, non-goals.
   - Options considered and the choice.
   - Architecture, with a Mermaid diagram.
   - Interfaces and contracts.
   - Libraries: build or buy, and why.
   - Risks, open questions, cross-platform concerns.
   - Acceptance checks: how we will know it works.
   - Task breakdown.
4. Approval gate: no implementation code until a human approves the design.
   Record the approval in the work file (`Decisions`).
5. If the design must change during implementation, stop, explain, and ask.
   Update `design.md` before continuing.

Hard-to-reverse choices found during design become ADRs
([decision-records](decision-records.md)).

## Why

Agents are fast at writing code and slow to notice they are building the
wrong thing. A tier makes the cost of planning proportional: fixing a typo
does not need a meeting, while picking a database does. Presenting one
decision at a time with a recommendation keeps the human in control
without drowning them in options. A written design survives sessions and
lets a different agent implement it.

## Variations

- Teams may add a Tier 2 for multi-repository or multi-week work, with a
  design review by more than one person.
- Spike work (throwaway exploration) can run as Tier 0 on its own branch if
  its output is a written finding, not merged code.
- Very small repositories may keep the design inside `work.md` instead of a
  separate `design.md`.

## Adopt

- REUSE: `kit/common/tools/work.sh` (`new <name> 1` creates `design.md`),
  `kit/common/docs/work/README.md`, `kit/common/AGENTS.md` (Planning
  section).
- REFERENCE: add to `AGENTS.md`:
  `Plan with Project Playbook practice planning-tiers (vX.Y.Z). When
  unsure, Tier 1. No Tier 1 code before design approval.`
- INSPIRE: keep the two tiers, "when unsure, Tier 1", one decision at a
  time, and the approval gate.

## Check

```sh
grep -l '^- Tier: 1' docs/work/*/work.md | while read -r f; do
  test -f "$(dirname "$f")/design.md" || echo "missing design: $f"
done
```

Every Tier 1 work file has a `design.md` and an approval line in
`Decisions` dated before its first implementation commit.

## Related

- [work-files](work-files.md)
- [decision-records](decision-records.md)
- [architecture-docs](architecture-docs.md)
- [contracts](contracts.md)
- [dependency-updates](dependency-updates.md)
