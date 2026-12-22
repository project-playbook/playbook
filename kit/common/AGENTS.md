# Working agreements

Read [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) first, then
[docs/context.md](docs/context.md) and [docs/work/STATUS.md](docs/work/STATUS.md).
This file is for people and coding agents alike. Keep it short; detail lives
in `docs/`.

<!-- TODO(kit): one or two sentences on what this project is. -->

## Setup and checks

```sh
just setup      # install git hooks (lefthook)
just check      # local checks; run before saying work is done
just fmt        # format the code
```

<!-- TODO(kit): add the build, run, and test commands for this project. -->

A check that needs a tool the machine lacks is reported as skipped, not
failed. Say which checks were skipped when you report work as done.

## Branches

- One unit of work = one `feature/<name>` branch from `develop`, with
  several logical commits.
- Push your feature branch freely. Ask before merging into or pushing
  `next`, `develop`, or `master`.
- Never commit or merge on `develop` or `master`; the hooks block it.
- Finished work is Show or Ask:
  - Show: merge into `next` with `git merge --no-ff` after `just check`
    passes. A human graduates `next` into `develop` with one pull request.
  - Ask: open a pull request to `develop` and wait for a human.
- No squash merges anywhere.

<!-- TODO(kit): small or solo repo? Replace this section with: feature branch,
pull request to master, and set INTEGRATION_BRANCH="" in tools/hooks/config.sh. -->

## Ask list

Ask (pull request to `develop`) when the change touches:

- a contract between components: IPC, CLI, protocol, plugin manifest,
  public API;
- accepting or superseding an ADR;
- release, packaging, or signing;
- security: credentials, permissions, entitlements, network exposure, auth;
- deleting or migrating user data;
- a new third-party dependency.

When unsure, it is Ask. Everything else is Show.

## Commits

- [Conventional Commits](https://www.conventionalcommits.org/):
  `type(scope): summary`. Types: `feat fix docs style refactor perf test
  build ci chore revert`; `!` marks a breaking change. Subject within 100
  characters, imperative mood. The commit-msg hook checks.
- One coherent change per commit. Explain the why in the body.
- `wip:` and `fixup!` commits are fine on a feature branch. Before merging,
  tidy them: `git rebase -i --autosquash develop`, then
  `git push --force-with-lease` (your own feature branch only).
- Work across repositories: add `Requires: <repo> <branch>` to the commit
  body. Providers merge before consumers.

## Planning

Propose a tier; a human may change it. When unsure, use Tier 1.

- Tier 0 (bug fix, small tweak, typo): write a one-line goal and proceed.
- Tier 1 (feature, module, architecture, library choice): discuss first.
  Research, then present one decision at a time with pros, cons, and a
  recommendation. Never make a major choice silently. Record the result in
  `docs/work/<name>/design.md`. No code until a human approves the design.
  If the design must change during implementation, stop and ask.

## Work files

Each unit of work has `docs/work/<name>/work.md`: tier, issue, branch, goal,
decisions, progress, next step. It is how work survives across sessions,
machines, and agents. See [docs/work/README.md](docs/work/README.md).

- Start: `just work new <name> [0|1]`. Resume: read the work file first.
- Update it as you go and before you stop. Its `- Branch:` line must name
  the feature branch; a merge into `next` is rejected otherwise.
- Link the issue. If creating it fails, leave `Issue: pending` and go on.
- `docs/work/STATUS.md` is generated: run `just work status`, never edit it.
- After graduation: `just work done <name>`.

## Decisions

Hard-to-reverse product and technical choices are ADRs in `docs/decisions/`.
See [docs/decisions/README.md](docs/decisions/README.md). How we work is
not an ADR: its rules are in this file, and its reasons in
[docs/standards.md](docs/standards.md).

- New: `just adr new "<title>"`. Replace: `just adr supersede <NNNN> "<title>"`.
- Follow accepted ADRs. If one blocks the work, stop and propose a
  superseding ADR; no silent workarounds.
- Agents propose (status Proposed). Only humans accept.

## Architecture

[docs/architecture/overview.md](docs/architecture/overview.md) maps the parts
and how they talk. A change to behavior or boundaries updates that document
and its diagrams in the same branch.

## Cross-platform

Do not assume one operating system. Scripts run on bash 3.2 and Linux bash
(Windows through Git Bash): no GNU-only or BSD-only flags.

<!-- TODO(kit): list the target platforms and anything platform-specific. -->

## Playbook

Process files come from Project Playbook (`.kit.toml` records the version).
[docs/standards.md](docs/standards.md) lists what this project reuses,
references, adapts, or declines. `just kit status` shows what changed.
