# Practices

A practice is one rule for building and maintaining a project with people
and AI coding agents, with the reason behind it, accepted variations, how to
adopt it, and how to check it is in place. Each file follows the same
shape: Rule, Why, Variations, Adopt, Check, Related.

Adopt practices one at a time, in one of three modes:

- REUSE: copy the listed kit files from `kit/` into your project.
- REFERENCE: point to the practice at a pinned playbook tag from your
  `AGENTS.md`.
- INSPIRE: adapt the idea to your own tools and words.

Record your choices in `docs/standards.md`. See
[adopting-the-playbook](adopting-the-playbook.md).

Kit file paths below are paths in your project; in this repository they
live under `kit/common/` (or `kit/multi-repo/`).

## Agents and memory

| Practice | Summary | Kit files |
| --- | --- | --- |
| [agent-instructions](agent-instructions.md) | One short, command-first `AGENTS.md`; `CLAUDE.md` imports it | `AGENTS.md`, `CLAUDE.md` |
| [project-context](project-context.md) | Durable re-entry doc plus a current-focus note | `PROJECT_CONTEXT.md`, `docs/context.md` |
| [work-files](work-files.md) | Project memory in versioned files, one per unit of work | `docs/work/README.md`, `tools/work.sh` |
| [agent-hooks](agent-hooks.md) | Agent hooks load context and warn; git hooks enforce | none yet |

## Branches and commits

| Practice | Summary | Kit files |
| --- | --- | --- |
| [branching](branching.md) | Git Flow plus a `next` branch for batch review of agent work | `tools/hooks/guard.sh`, `tools/hooks/config.sh`, `lefthook.yml` |
| [show-and-ask](show-and-ask.md) | Classify finished work: batch review or individual pull request | `AGENTS.md`, `.github/pull_request_template.md` |
| [graduation-digest](graduation-digest.md) | Plain-language digest for the `next` -> `develop` pull request | `.github/pull_request_template.md`, `tools/work.sh` |
| [commits](commits.md) | Conventional Commits, tidy branches, no squash merges | `tools/hooks/guard.sh`, `lefthook.yml` |
| [commit-signing](commit-signing.md) | Optional: SSH-signed commits and release tags | none |

## Checks and CI

| Practice | Summary | Kit files |
| --- | --- | --- |
| [local-checks](local-checks.md) | Git hooks and `just check` with pass/fail/skip are the main gate | `justfile`, `lefthook.yml`, `tools/check.sh`, `tools/fmt.sh`, `tools/hooks/` |
| [hosted-ci](hosted-ci.md) | Thin Linux CI at review points, platforms added on demand | `.github/workflows/ci.yml` |
| [cross-platform](cross-platform.md) | Never assume one OS; bash 3.2 and portable scripts | `.editorconfig`, `.gitattributes`, `tools/check.sh` |
| [code-review](code-review.md) | Self-review checklist; humans review ASK and graduation | `.github/pull_request_template.md` |

## Planning and decisions

| Practice | Summary | Kit files |
| --- | --- | --- |
| [planning-tiers](planning-tiers.md) | Tier 0 proceeds; Tier 1 needs an approved design first | `tools/work.sh`, `docs/work/README.md` |
| [decision-records](decision-records.md) | ADRs: agents propose, humans accept, supersede never rewrite | `docs/decisions/README.md`, `docs/decisions/template.md`, `tools/adr.sh` |
| [issue-tracking](issue-tracking.md) | Small scoped issues linked to work files; `Issue: pending` fallback | `.github/ISSUE_TEMPLATE/`, `tools/work.sh` |

## Architecture and contracts

| Practice | Summary | Kit files |
| --- | --- | --- |
| [architecture-docs](architecture-docs.md) | Mermaid architecture docs updated in the same branch | `docs/architecture/overview.md` |
| [contracts](contracts.md) | One provider-owned, versioned contract per boundary | none yet |
| [multi-repo-workspace](multi-repo-workspace.md) | Workspace of submodules; pins record releases only | `tools/ws.sh` (multi-repo) |

## Repository hygiene

| Practice | Summary | Kit files |
| --- | --- | --- |
| [releases-and-versioning](releases-and-versioning.md) | SemVer, release branches, `vX.Y.Z` tags, changelog with migration notes | `.github/workflows/ci.yml` |
| [dependency-updates](dependency-updates.md) | Exact pins, grouped Renovate updates, new dependency = ASK | `renovate.json` |
| [secrets-and-large-files](secrets-and-large-files.md) | gitleaks and a size guard before commit; rotate leaked secrets first | `tools/hooks/guard.sh`, `.gitignore` |
| [repository-visibility](repository-visibility.md) | Deliberate public/private decision and a safe-to-make-public gate | `.gitignore` |
| [project-readme](project-readme.md) | README as the entry point, with status and proof | none |
| [naming](naming.md) | Kebab-case repositories, one name per thing, separate scopes | none |

## Adoption

| Practice | Summary | Kit files |
| --- | --- | --- |
| [adopting-the-playbook](adopting-the-playbook.md) | REUSE, REFERENCE, or INSPIRE per practice; `docs/standards.md`; project-owned updates | `docs/standards.md`, `tools/kit.sh` |
