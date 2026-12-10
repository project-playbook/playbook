# Graduation digest

Graduate `next` into `develop` with one pull request whose description a
non-specialist can read in a few minutes.

## Rule

- Graduation is one pull request from `next` to `develop`, merged with
  `--no-ff` by a human.
- The pull request description is a digest. One section per feature, in
  plain language:
  - What it does.
  - What you will notice (behavior, UI, output, performance).
  - How to try it, in 1 to 3 steps.
  - Risks or things to watch.
- A facts appendix follows the plain-language part:
  - Features (branch names) and their work files.
  - Issues closed or referenced.
  - Commits (`git log --oneline --no-merges develop..next`).
  - ADRs proposed or changed.
  - Checks run per platform, and which parts were skipped and why.
- Agents draft the digest from work files (`Goal`, `Progress`, `Decisions`)
  and the git log. A human edits and approves it.
- Subset graduation: to hold back a feature, revert its merge on `next`
  first (`git revert -m 1 <merge-commit>`), run `just check`, then open the
  graduation pull request. Never cherry-pick around `next`.
- After the merge, bring `next` level with `develop` and run
  `just work done <name>` for each graduated unit of work.

Digest template:

```markdown
## Summary

Three features and one fix are ready.

### Export to CSV (feature/csv-export)

- What it does: adds `example-cli export --csv`.
- What you'll notice: a new `--csv` flag; default output is unchanged.
- Try it: `example-cli export --csv data.db > out.csv`, open `out.csv`.
- Risks: large databases load fully into memory.

## Facts

- Work files: docs/work/csv-export/work.md, ...
- Issues: #41, #44 (Issue: pending for feature/x)
- Commits: 9 (list below)
- ADRs: ADR-0007 Proposed
- Checks: Linux pass; macOS pass; Windows skipped (no runner)
```

## Why

Batching agent work only helps if the batch is easy to review. Most of a
reviewer's questions are "what changed for me, and is it safe?", not "show
me every diff". A plain-language digest answers those first; the facts
appendix gives the trace for anyone who wants to dig. Reverting on `next`
keeps history honest and keeps the graduation a single, reviewable merge.

## Variations

- Very small batches may use a short list instead of sections.
- Projects without `next` can use the same digest format for release pull
  requests.
- When a reverted feature returns later, revert the revert on its branch
  (or on `next`) before merging again; git otherwise treats the old commits
  as already merged.

## Adopt

- REUSE: `kit/common/.github/pull_request_template.md` (digest section),
  `kit/common/tools/work.sh` (`status`, `done`),
  `kit/common/docs/work/README.md`.
- REFERENCE: add to `AGENTS.md`:
  `Graduation pull requests use the digest format of Project Playbook
  practice graduation-digest (vX.Y.Z).`
- INSPIRE: keep plain language first, "how to try it", risks, a facts
  appendix with skipped checks, and reverting instead of cherry-picking.

## Check

- The last graduation pull request has one section per feature and a facts
  appendix.
- Every feature in `git log --first-parent develop..next` has a work file.
- `docs/work/STATUS.md` shows no graduated work still open.

## Related

- [branching](branching.md)
- [show-and-ask](show-and-ask.md)
- [work-files](work-files.md)
- [code-review](code-review.md)
- [local-checks](local-checks.md)
