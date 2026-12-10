# Work files

A work file is the written memory of one unit of work. Agents forget between
sessions and machines; the work file does not. Read it before resuming, and
update it before stopping.

```sh
just work new <name> [0|1]   # start docs/work/<name>/work.md (1 adds design.md)
just work status             # regenerate STATUS.md
just work done <name>        # after graduation, move it to done/
```

## Layout

```text
docs/work/
  STATUS.md            generated index of open work; never edit by hand
  <name>/work.md       one per unit of work
  <name>/design.md     Tier 1 only: the approved design
  done/<name>/         finished work, kept for history
```

## work.md

```markdown
# <name>

- Tier: 0 | 1
- Issue: <repo>#<n> | pending
- Branch: feature/<name>
- Repos: <this repo>, <other repos the work touches>

## Goal
## Decisions
## Progress
## Next
```

- `Branch` must be the feature branch's exact name. A merge into `next` is
  rejected unless the merged branch changes a work file naming it.
- `Issue: pending` is allowed when an issue could not be created. STATUS.md
  counts them so they get linked later.
- Goal and Next feed STATUS.md and the graduation digest. Write them so a
  person understands them without opening the code.
- Work across repositories keeps one work file, in the repository where the
  work starts, and lists every repository in `Repos`.

## design.md (Tier 1)

Problem, goals, and non-goals; options and the choice; architecture with a
diagram; interfaces and contracts; build or buy; risks, open questions, and
cross-platform concerns; acceptance checks; task breakdown. No code until a
human approves it.

## STATUS.md conflicts

Two branches that both add work files will conflict in STATUS.md. Do not
merge it by hand: take either side, then run `just work status`.
