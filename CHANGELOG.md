# Changelog

All notable changes to the playbook are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the playbook
uses [Semantic Versioning](https://semver.org/).

Kit changes include a **Migration** note when adopting projects must act.
`tools/kit.sh update` and the `playbook` skill read these notes.

## [Unreleased]

### Changed

- The playbook repository uses `master` for releases, `develop` as the
  default branch and `next` for finished work; `main` is gone. The kit,
  practices, skills and prompts name `master` as the release branch.
- The kit no longer creates a process ADR about recording ADRs. Audit guidance
  asks the maintainer how to handle misplaced process ADRs rather than
  prescribing another process ADR to supersede them.

### Migration

- `tools/hooks/config.sh` and `tools/work.sh` no longer protect `main` by
  default, and `pins.sh` no longer accepts pins on `origin/main`. A project
  still using `main` adds it to `PROTECTED_BRANCHES` or renames it to
  `master`.
- Projects adopting the updated kit should review any existing process-only
  ADR with their maintainer; retain its rules and reasons in the appropriate
  documents before removal. This does not change genuine technical decisions.

## [0.2.0] - 2026-12-21

### Changed

- One home for each kind of knowledge (#2). `agent-instructions` adds the
  rule and a table: rules in `AGENTS.md`, practice choices and reasons in
  `docs/standards.md`, product and technical decisions in ADRs, long
  procedures in `docs/` and skills that link to rules instead of restating
  them.
- `decision-records`: ADRs are for product and technical decisions.
  Process choices (branching, review, planning, checks) are not ADRs;
  "branch or release model" is no longer an example.
- `multi-repo-workspace`: rules shared by several repositories have one
  source in the workspace, generated into each `AGENTS.md` and checked
  against each component's `develop`.
- `adopting-the-playbook`: `docs/standards.md` is the home for process
  choices and their reasons.
- Kit: `AGENTS.md` Decisions section, `docs/decisions/README.md`,
  ADR-0001, `docs/standards.md`, and the multi-repo `docs/workspace.md`
  (new Shared rules section) say the same.
- The `playbook` skill and the new-project and audit prompts create ADRs
  only for product and technical decisions.

### Migration

- If your ADRs record process choices, write one ADR that supersedes them
  ("ADRs record product and technical decisions"), mark them
  `Superseded by` it, move their rules into `AGENTS.md` and their reasons
  into the `docs/standards.md` rows. Do not rewrite the old ADRs.
- Replace restated rules in skills, READMEs and `PROJECT_CONTEXT.md` with
  links to the `AGENTS.md` section.
- Multi-repository workspaces: give shared rules one source, generate the
  workspace's own `AGENTS.md` section from it too, and add the drift check
  to the workspace `just check`.
- Kit files above changed; `just kit update --to v0.2.0` merges them.

## [0.1.0] - 2026-12-10

### Added

- Practices for agent instructions, project memory, branching with a `next`
  integration branch, Show and Ask changes, commits, local-first checks,
  thin hosted CI, planning tiers, decision records, contracts, multi-repo
  workspaces, releases, dependencies, secrets, visibility, cross-platform
  work, agent hooks, code review, naming, and adopting the playbook.
- Language-neutral architecture patterns with notes for Python, Rust,
  Swift, C++, Dart (Flutter), and TypeScript, plus composition patterns for
  multi-stack and multi-repository projects.
- Stack profiles for Python, Rust, Swift, C++, Flutter, and TypeScript.
- The kit: common files, git hooks, `just` recipes, work-file, ADR, and kit
  scripts; stack overlays; a multi-repo overlay.
- The `playbook` and `promote-practice` agent skills and matching prompts.
- Sample-project checks per stack and Renovate configuration.

[Unreleased]: https://github.com/project-playbook/playbook/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/project-playbook/playbook/releases/tag/v0.2.0
[0.1.0]: https://github.com/project-playbook/playbook/releases/tag/v0.1.0
