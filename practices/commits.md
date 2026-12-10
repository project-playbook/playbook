# Commits

Write Conventional Commits, one coherent change each, and keep the whole
history: tidy on your own branch, then merge with `--no-ff`, never squash.

## Rule

Subject line:

```text
<type>(<scope>)!: <summary>
```

- Types: `feat fix docs style refactor perf test build ci chore revert`.
- Scope is optional, lowercase, and names an area (`cli`, `engine`).
- `!` marks a breaking change.
- Imperative mood ("add", not "added"), no trailing period, at most 100
  characters. Be specific: never "update stuff" or "misc fixes".

Body and footers:

- Explain why when it is not obvious from the diff. The diff shows what.
- Breaking changes add a `BREAKING CHANGE: <what breaks and how to
  migrate>` footer as well as `!`.
- Cross-repository work adds `Requires: <repo> <branch>`. Providers merge
  before consumers.
- Reference issues where useful: `Refs: #42`.

Granularity:

- One coherent change per commit: it builds, tests pass, and it can be
  reverted on its own.
- Do not mix formatting, refactoring, and behavior changes in one commit.

Work in progress:

- `wip:`, `fixup!`, `squash!`, and `amend!` commits are allowed only on
  feature branches.
- Before merging, tidy them on your own branch:

```sh
git rebase -i --autosquash develop
git push --force-with-lease
```

- Force-push only your own feature branch, always with
  `--force-with-lease`. Never rewrite `next`, `develop`, `main`, or
  `master`.

Merging:

- Always `git merge --no-ff`. No squash merges anywhere, including on the
  hosting platform: disable "squash and merge" in repository settings.
- The commit-msg hook rejects malformed subjects. `wip:` and `fixup!`
  commits on `next` or `develop` are a review finding: tidy first.

Example:

```text
feat(cli)!: rename --out to --output

Two commands used --out and two used --output. Pick one so scripts and
docs agree.

BREAKING CHANGE: --out is removed. Replace it with --output.
Refs: #57
```

## Why

Structured subjects make history searchable and changelogs easy to draft.
Small coherent commits make review, `git bisect`, and reverts precise.
Squash merges destroy that granularity and the link between a commit and
its reasoning. `--no-ff` keeps a visible merge per unit of work, so
reverting or tracing a feature is one commit. Allowing `wip:` on feature
branches lets agents and people save often without polluting shared
history.

## Variations

- Repositories that publish a changelog from commits may restrict scopes
  to a fixed list.
- Teams used to 72-character subjects may keep that as a soft target; the
  hook enforces 100.
- Single-commit features still merge with `--no-ff`.

## Adopt

- REUSE: `kit/common/tools/hooks/guard.sh` (`commit-msg`,
  `pre-merge-commit`), `kit/common/lefthook.yml`.
- REFERENCE: add to `AGENTS.md`:
  `Commits follow Project Playbook practice commits (vX.Y.Z).`
- INSPIRE: keep typed subjects, why-bodies, branch-local tidying, and
  no squash merges.

## Check

```sh
git log --no-merges --format=%s develop | grep -Ev \
  '^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9-]+\))?!?: .{1,}$'
git log --no-merges --format=%s develop | grep -E '^(wip:|fixup!|squash!|amend!)'
```

Both commands print nothing. Hosting settings show squash merging off.

## Related

- [branching](branching.md)
- [commit-signing](commit-signing.md)
- [releases-and-versioning](releases-and-versioning.md)
- [multi-repo-workspace](multi-repo-workspace.md)
- [local-checks](local-checks.md)
