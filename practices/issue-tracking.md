# Issue tracking

Track work as small, specific issues on a board, and link each issue to its
work file, branch, commits, and pull request.

## Rule

- Every unit of work has an issue, except trivial changes the project
  explicitly exempts (typos, formatting).
- One issue describes one unit of work. Each issue states:
  - Scope: what changes, and what is out of scope.
  - Expected result.
  - Completion criteria.
- Split broad work into smaller issues or sub-issues once the path is
  known. Discovery issues may start broad; split them before implementing.
- Default mapping: one issue -> one feature branch -> one work file -> a
  small set of commits.
- Link both ways:
  - The work file has `Issue: #<n>` (or `<repo>#<n>` across repositories).
  - Pull requests and the graduation digest list the issues.
  - Commits may add `Refs: #<n>`; pull requests into `develop` may use
    `Closes #<n>`.
- If creating the issue fails (no network, no permission, tool error),
  write `Issue: pending` in the work file and continue. `docs/work/STATUS.md`
  counts pending issues so they get linked later.
- Use a board (for example GitHub Projects) with a few columns: Todo,
  In progress, Review (SHOW on `next` or ASK pull request open), Done.
- Close an issue only when its completion criteria are met, usually when
  the work reaches `develop`.

## Why

Issues make work visible to people who do not read branches or work files.
Small issues keep agent sessions focused and reviews short. Explicit scope
and completion criteria stop agents from silently expanding a task. The
`Issue: pending` fallback means a tracking outage never blocks real work,
while the status index makes sure the gap gets closed.

## Variations

- Solo or experimental repositories may skip issues and rely on work
  files; keep `Issue: pending` out of the way by allowing `Issue: none`.
- Other trackers (Jira, Linear, GitLab) work the same; use their key in
  the `Issue:` field.
- Non-code issues (settings, external services) can close without a
  commit.

## Adopt

- REUSE: `kit/common/.github/ISSUE_TEMPLATE/`,
  `kit/common/.github/pull_request_template.md`,
  `kit/common/tools/work.sh` (counts `Issue: pending`).
- REFERENCE: add to `AGENTS.md`:
  `Link an issue in each work file; if creation fails, write Issue:
  pending (Project Playbook practice issue-tracking, vX.Y.Z).`
- INSPIRE: keep small scoped issues, two-way links, and the pending
  fallback.

## Check

```sh
grep -h '^- Issue:' docs/work/*/work.md | sort | uniq -c
grep -l '^- Issue: pending' docs/work/*/work.md
```

Open issues on the board match open work files; pending issues are few and
recent.

## Related

- [work-files](work-files.md)
- [graduation-digest](graduation-digest.md)
- [commits](commits.md)
- [planning-tiers](planning-tiers.md)
