# Branching

Use Git Flow with one extra branch, `next`, where finished agent work
collects for a single human review before it reaches `develop`.

## Rule

Branches:

| Branch | Purpose | Who merges into it |
| --- | --- | --- |
| `feature/<name>` | one unit of work, from `develop` | the author (agent or human) |
| `next` | integration of finished SHOW work | author, after checks, with permission |
| `develop` | reviewed work, next release | a human, via pull request |
| `release/x.y.z` | release stabilization, from `develop` | a human |
| `main` or `master` | released code, tags `vX.Y.Z` | a human, via pull request |

- One unit of work per feature branch. Multiple logical commits are fine.
- Agents push feature branches freely. Agents ask before merging into or
  pushing `next`, `develop`, or `main`/`master`.
- Never commit directly on `develop` or `main`/`master`. Hooks block it.
- Finished work is SHOW or ASK (see [show-and-ask](show-and-ask.md)):
  - SHOW: `git merge --no-ff feature/<name>` into `next` after `just check`
    passes and the work file is updated.
  - ASK: open a pull request from the feature branch to `develop` and wait.
- Graduation: one pull request `next` -> `develop` with a plain-language
  digest ([graduation-digest](graduation-digest.md)). Rejecting a feature
  means reverting its merge on `next` before graduating.
- After graduation, bring `next` level with `develop`
  (`git switch next && git merge --ff-only develop`).
- Releases: `develop` -> `release/x.y.z` -> pull request into
  `main`/`master`, tag `vX.Y.Z`, merge the release branch back into
  `develop` (see [releases-and-versioning](releases-and-versioning.md)).
- Hotfix: branch `hotfix/x.y.z` from `main`/`master`, fix, pull request into
  `main`/`master`, tag, then merge the same branch into `develop`. Hotfixes
  are always ASK.
- All merges use `--no-ff`. No squash merges.

```mermaid
gitGraph
  commit id: "v1.0.0"
  branch develop
  branch next
  checkout develop
  branch feature/a
  commit id: "feat: a"
  checkout next
  merge feature/a
  checkout develop
  branch feature/b
  commit id: "feat: b"
  checkout next
  merge feature/b
  checkout develop
  merge next id: "graduate"
```

## Why

Agents produce many small, finished changes. One pull request per change
floods the reviewer; merging straight into `develop` removes the human from
the loop. `next` batches low-risk work into one review while ASK keeps risky
changes individually gated. Release branches give a quiet place to
stabilize without freezing `develop`.

## Variations

- Small or solo repositories: skip `next`. Feature branch -> pull request
  -> `main`. Set `INTEGRATION_BRANCH=""` in `tools/hooks/config.sh`. You can
  also skip `develop` and release branches if you tag directly on `main`.
- Teams without agents can treat every change as ASK; `next` then stays
  empty or is removed.
- Short-lived `fix/<name>` or `docs/<name>` prefixes are fine; they follow
  the feature-branch rules.

## Adopt

- REUSE: `kit/common/tools/hooks/guard.sh`,
  `kit/common/tools/hooks/config.sh`, `kit/common/lefthook.yml`,
  `kit/common/AGENTS.md` (Branches section).
- REFERENCE: add to `AGENTS.md`:
  `Branching follows Project Playbook practice branching (vX.Y.Z).`
- INSPIRE: keep feature branches per unit of work, a batch review point for
  low-risk work, individual review for risky work, and `--no-ff` merges.

## Check

```sh
git branch -a --list next develop 'main' 'master'
git log --merges --first-parent --oneline next | head   # --no-ff merges
grep -E 'PROTECTED_BRANCHES|INTEGRATION_BRANCH' tools/hooks/config.sh
git switch develop && git commit --allow-empty -m 'test: x'  # hook refuses
```

## Related

- [show-and-ask](show-and-ask.md)
- [graduation-digest](graduation-digest.md)
- [commits](commits.md)
- [local-checks](local-checks.md)
- [releases-and-versioning](releases-and-versioning.md)
- [multi-repo-workspace](multi-repo-workspace.md)
