# Code review

Review every change before it reaches a shared branch: the author
self-reviews before merging into `next`, and humans review ASK pull
requests and the graduation digest.

## Rule

Self-review before SHOW (merging into `next`). The author, human or agent,
reads the full branch diff (`git diff develop...HEAD`) and confirms:

- The change matches the work file `Goal` and, for Tier 1, the approved
  `design.md`.
- SHOW/ASK classification was rechecked against the ASK list.
- Tests cover the new or fixed behavior; `just check` passes; skips are
  reported.
- No debug code, commented-out code, stray files, secrets, or unrelated
  changes.
- Commits are tidy: Conventional Commits, no leftover `wip:`/`fixup!`.
- Docs, architecture diagrams, contracts, and ADRs are updated where
  behavior or boundaries changed.
- Cross-platform rules hold for scripts and paths.
- The work file `Progress` and `Next` are current.

Record "self-review done" in the work file, with anything worth a human's
attention.

Human review:

- ASK pull requests: a human reviews the diff and approves before merge.
- Graduation: a human reads the digest, tries the "how to try it" steps
  that matter, and approves or asks for reverts on `next`.
- Releases: a human reviews the release pull request and changelog.

Optional review agents:

- A second agent (or the same tool in a fresh session with a review
  prompt) may review a branch before SHOW or an ASK pull request.
- Treat its findings as input. It does not approve; a human still decides
  for ASK work.
- No paid review bot is required by this practice.

Reviewer habits:

- Review the riskiest files first: contracts, security, data migrations.
- Ask "what would break if this is wrong?" before style questions. Leave
  formatting to the formatter.
- Prefer a short list of blocking issues over many nits.

## Why

Agents produce plausible code quickly, and plausible is not the same as
correct. A fixed self-review checklist catches most problems at the
cheapest point, before anyone else spends time. Human attention is
limited, so it goes where risk is highest: ASK changes and the batch at
graduation. Review agents add a cheap second look without becoming a
gate nobody understands.

## Variations

- Teams may require a second human for ASK pull requests that touch
  security or data.
- Small repositories without `next` apply the self-review before opening
  each pull request.
- The checklist can be packaged as an agent skill or prompt so agents run
  it the same way every time.

## Adopt

- REUSE: `kit/common/.github/pull_request_template.md` (checklist),
  `kit/common/AGENTS.md`.
- REFERENCE: add to `AGENTS.md`:
  `Self-review with the checklist in Project Playbook practice
  code-review (vX.Y.Z) before merging into next.`
- INSPIRE: keep a written self-review checklist, human review for ASK and
  graduation, and advisory-only review agents.

## Check

- Recent work files record a self-review.
- ASK pull requests have a human approval before merge.
- The pull request template contains the checklist.

## Related

- [show-and-ask](show-and-ask.md)
- [graduation-digest](graduation-digest.md)
- [commits](commits.md)
- [local-checks](local-checks.md)
