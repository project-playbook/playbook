# Multi-repo workspace

Develop several repositories together from one workspace repository that
holds them as submodules, where committed pins record released versions
only.

## Rule

- A workspace repository contains each component repository as a git
  submodule, plus workspace-level docs, cross-component ADRs, contracts
  smoke tests, and tooling.
- Product changes happen inside the component directory and are committed
  and pushed in the component repository. Never stage component source as
  files of the workspace.
- During development a component may sit on any branch or commit. Leave
  the resulting gitlink change uncommitted in the workspace.
- A committed gitlink (a pin) records a released, tagged component commit
  and nothing else. The workspace `pre-commit` hook rejects a pin that is
  not a tagged release.
- Pins are release records: they say which component versions ship
  together. They lag behind development, which is expected.
- Never run `git submodule update --remote`. It moves pins to arbitrary
  commits.
- Work that spans repositories uses the same `feature/<name>` branch name
  in each, one work file in the workspace listing all repositories in
  `Repos`, and `Requires: <repo> <branch>` trailers. Providers merge before
  consumers.
- `just ws` moves all components together:

```sh
just ws status          # branch, sync state, local changes, pin per component
just ws feature/<name>  # switch or create the branch in every component
just ws next            # all components on next
just ws develop         # all components on develop
just ws pinned          # back to the committed pins (released combination)
```

- Submodules check out detached. Before editing a component, switch it to
  a branch and keep any local work.
- Rules every repository follows have one source in the workspace (for
  example `tools/agent-rules/shared.md`). A sync command writes it into
  each repository's `AGENTS.md` between markers, so a standalone clone
  still has the rules. The workspace's own `AGENTS.md` uses the same
  generated section. Never edit a generated section by hand.
- The workspace `just check` compares each component's generated section
  on its `develop` branch with the source and reports drift. Release pins
  may lag, so do not compare pinned commits.

## Why

Separate repositories keep ownership, releases, and access clean, but
cross-component work becomes a juggling act. A workspace gives one place
to check out, switch, and smoke-test a combination. Treating pins as
release records keeps the workspace history meaningful: every pin commit
describes something that shipped, not a moment in someone's development.
Shared rules copied by hand into each repository drift within weeks; one
generated, checked source keeps every component on the same rules.

## Variations

- A monorepo avoids all of this. Prefer one when components always release
  together and have the same owners.
- A manifest file (component -> tag) instead of submodules works when
  components are consumed as packages; keep the same "released versions
  only" rule.
- Release tooling may commit pins automatically after tagging components;
  hooks should allow exactly that path.

## Adopt

- REUSE: `kit/multi-repo/tools/ws.sh` (and its `justfile` recipe), plus
  the common kit for hooks and work files.
- REFERENCE: add to `AGENTS.md`:
  `Pins record tagged releases only; leave development gitlinks
  uncommitted (Project Playbook practice multi-repo-workspace, vX.Y.Z).`
- INSPIRE: keep pins as release records, same branch names across
  repositories, and one command to switch everything.

## Check

```sh
git submodule status
just ws status
git diff --cached --submodule   # no staged pins during development
git submodule --quiet foreach \
  'git describe --tags --exact-match "$sha1" >/dev/null 2>&1 || echo "untagged pin: $sm_path"'
```

## Related

- [contracts](contracts.md)
- [branching](branching.md)
- [commits](commits.md)
- [releases-and-versioning](releases-and-versioning.md)
- [work-files](work-files.md)
