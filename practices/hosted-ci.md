# Hosted CI

Keep hosted CI thin: Linux, on pull requests into `develop` and on release
tags, with path filters and cancel-in-progress.

## Rule

- Hosted CI runs `just check` (or the stack equivalent) on Linux for:
  - pull requests into `develop` (graduation and ASK pull requests),
  - release tags `v*`.
- Not on every push to feature branches or `next`; local hooks cover those.
- Use path filters so docs-only changes do not start a full build.
- Use concurrency with cancel-in-progress so a new push cancels the old run.
- Pin action versions exactly (Renovate keeps them current).
- Add a per-platform matrix entry only when that platform becomes a real
  target, not "just in case".

```yaml
on:
  pull_request:
    branches: [develop]
    paths-ignore: ["**/*.md", "docs/**"]
  push:
    tags: ["v*"]
concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true
jobs:
  check:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@<pinned-sha-or-version>
      - run: ./tools/check.sh
```

## Why

Local checks run on the developer's or agent's machine and cost nothing.
Hosted CI adds an independent machine that does not share local state, so it
catches "works on my machine" problems at the points that matter: before
work reaches `develop` and before a release.

Cost drives the shape. At the time of writing on GitHub Actions:

- Public repositories get standard hosted runners free.
- Private repositories on free plans get a small monthly allowance of
  minutes.
- Hosted macOS minutes count about 10 times Linux minutes; Windows about 2
  times.

An agent pushing often with full multi-platform CI on every push can use a
month of private-repo minutes in days. Thin Linux CI at review points keeps
most of the value at a fraction of the cost. Check current pricing; it
changes.

## Variations

- Public repositories can afford broader CI (more platforms, more
  triggers) because minutes are free. Keep runs fast anyway.
- Per-platform matrix: add `macos-*` or `windows-*` jobs when the platform
  ships. Consider running them only on release tags or weekly if minutes
  are scarce.
- Self-hosted runner: a spare machine can run CI for free. Keep a hosted
  fallback (for example a job that runs on a hosted runner when no
  self-hosted runner is online, or a manual dispatch), and never use
  self-hosted runners for pull requests from forks of public repositories.
- Scheduled workflows: in public repositories GitHub disables scheduled
  workflows after 60 days without repository activity. Re-enable them, or
  do not rely on a schedule alone for important checks.
- Projects without `develop` run CI on pull requests into `master`.

## Adopt

- REUSE: `kit/common/.github/workflows/ci.yml`, plus
  `kit/<stack>/.github/workflows/ci-<stack>.yml`.
- REFERENCE: add to `AGENTS.md`:
  `Hosted CI follows Project Playbook practice hosted-ci (vX.Y.Z); do not
  add triggers or platforms without asking.`
- INSPIRE: keep CI at review points only, path filters, cancel-in-progress,
  and platforms added on demand.

## Check

```sh
grep -nE 'pull_request|tags|paths|cancel-in-progress|runs-on' \
  .github/workflows/*.yml
```

Each workflow triggers on pull requests into `develop` and/or tags, has
path filters and `cancel-in-progress: true`, and uses Linux unless a
platform target requires otherwise. Review monthly Actions usage for
private repositories.

## Related

- [local-checks](local-checks.md)
- [cross-platform](cross-platform.md)
- [dependency-updates](dependency-updates.md)
- [releases-and-versioning](releases-and-versioning.md)
- [repository-visibility](repository-visibility.md)
