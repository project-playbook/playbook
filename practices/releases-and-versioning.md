# Releases and versioning

Version with SemVer, stabilize on a release branch, tag `vX.Y.Z` on the
release line, and keep a human-written changelog with migration notes.

## Rule

Versioning:

- Use [Semantic Versioning](https://semver.org/): `MAJOR.MINOR.PATCH`.
  - MAJOR: breaking change for users or consumers.
  - MINOR: new, backward-compatible capability.
  - PATCH: backward-compatible fix.
- Before `1.0.0`, minor versions may break; say so in the changelog.
- Contracts and public APIs drive the version: a breaking contract change
  is a MAJOR bump.

Release flow (human-driven, always ASK):

1. Graduate pending work from `next` into `develop`.
2. `git switch -c release/x.y.z develop`.
3. Stabilize on the release branch: final fixes, version bumps, changelog,
   docs. No new features.
4. `just check` passes; hosted CI passes.
5. Pull request `release/x.y.z` -> `main`/`master`, merged with `--no-ff`.
6. Tag the merge commit on `main`/`master`: `git tag -s vX.Y.Z -m "Release
   vX.Y.Z"` (or `-a` if you do not sign tags). Push the tag.
7. Merge `release/x.y.z` back into `develop` with `--no-ff`, then bring
   `next` level with `develop`.
8. Delete the release branch.

Hotfixes follow the same steps from `main`/`master` with `hotfix/x.y.z`.

Changelog:

- `CHANGELOG.md` in [Keep a Changelog](https://keepachangelog.com/) style:
  an `Unreleased` section, then one section per version with date, grouped
  under `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`.
- Every release that needs user action has a `Migration` subsection:
  what to change, with before/after examples.
- Write for users, not for the git log. Draft from Conventional Commits and
  the graduation digests; edit by hand.

```markdown
## [2.0.0] - 2026-03-01

### Changed

- `example-cli export` writes UTF-8 by default.

### Migration

- Replace `--out` with `--output` in scripts.
```

- Tags are immutable. Never move a published tag; fix forward with a new
  patch version.
- Agents may prepare release branches and changelog drafts. Only a human
  merges into `main`/`master` and pushes tags.

## Why

SemVer tells consumers what an upgrade costs before they try it. A release
branch lets stabilization happen without freezing `develop`. Tags on the
release line give one immutable name per shipped version. A changelog
with migration notes is the part users actually read; generated commit
lists alone do not tell them what to do.

## Variations

- Small or solo repositories without `develop`: tag directly on `main`
  after a release pull request; skip release branches.
- Applications without consumers may use CalVer (`2026.03.1`); keep tags,
  changelog, and migration notes.
- Release automation (release-please, cargo-release, semantic-release) is
  fine if it keeps human approval before tagging.
- Signed tags are optional; see [commit-signing](commit-signing.md).

## Adopt

- REUSE: `kit/common/.github/workflows/ci.yml` (runs on `v*` tags),
  `kit/common/tools/hooks/config.sh` (protected branches). Create
  `CHANGELOG.md` from the example above.
- REFERENCE: add to `AGENTS.md`:
  `Releases follow Project Playbook practice releases-and-versioning
  (vX.Y.Z). Release work is ASK; never push tags.`
- INSPIRE: keep SemVer, immutable tags, release branches when you have
  `develop`, and migration notes.

## Check

```sh
git tag --list 'v*' --sort=-v:refname | head -3
git describe --tags --abbrev=0 main       # latest tag on the release line
grep -n '^## \[' CHANGELOG.md | head -3
```

The latest tag is on `main`/`master`, matches the top changelog entry, and
`develop` contains the release merge.

## Related

- [branching](branching.md)
- [commit-signing](commit-signing.md)
- [commits](commits.md)
- [contracts](contracts.md)
- [hosted-ci](hosted-ci.md)
