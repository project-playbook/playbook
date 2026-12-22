# Workspace

This repository is a workspace: each component is its own Git repository,
included here as a submodule. The workspace records which component versions
work together, and lets a change that spans components move together.

<!-- TODO(kit): list the components and what each one owns. -->

## The model

- Each component keeps its own history, branches, checks, and releases.
- During development, components sit on whatever branch the work needs
  (`next`, `develop`, or a shared `feature/<name>`). The workspace shows them
  as modified gitlinks; those changes stay **uncommitted**.
- A committed gitlink is a **pin**: it records a released, tagged commit of
  the component. The pre-commit hook rejects a pin to an untagged commit.
- Never run `git submodule update --remote`. Pins move only when a component
  is released and the workspace records the new release.

## Commands

```sh
just ws status        # branch, sync with upstream, local changes, pin
just ws <branch>      # switch every component to <branch>
just ws pinned        # check every component out at its pin
```

`just ws <branch>` fetches each component, switches it to `<branch>` (tracking
`origin/<branch>` when it exists only there), and fast-forwards it. A
component with local changes is skipped with a warning; commit or stash
there, then run it again. A component without that branch is reported and
left where it is.

## Work across components

- One work file, in the workspace (or the component where the work starts),
  lists every repository in `Repos`.
- Use the same `feature/<name>` branch name in every component involved.
- A commit that needs another component's change says so in its body:
  `Requires: <component> <branch>`. Providers merge before consumers.

## Shared rules

Rules every repository follows have one source in the workspace.
<!-- TODO(kit): name the source file and the sync command. -->
The sync writes them into each component's `AGENTS.md` between markers, and
the workspace's own `AGENTS.md` uses the same section. Never edit a generated
section by hand. The workspace check compares each component's `develop`
copy with the source; release pins may lag.

## Recording a release

After a component is tagged (for example `v1.4.0`):

```sh
git -C <component> fetch --tags
git -C <component> switch --detach v1.4.0
git add <component>
git commit -m "build(<component>): pin v1.4.0"
```

## The pin rule

`tools/hooks/pins.sh` runs from the pre-commit hook. A staged gitlink must
point at a commit with a tag in that component.

- `UNTAGGED_PIN_OK` in `tools/hooks/config.sh` lists components (by path)
  whose pin may also be any commit already on their `origin/develop`,
  `origin/main`, or `origin/master`, for components that are not released
  separately. <!-- TODO(kit): list such components, or leave it empty. -->
- `HOOKS_ALLOW_UNTAGGED_PIN=1 git commit ...` skips the rule for one commit,
  for example when adding a component before its first release. Only a person
  decides this; agents must not set it.
- Removing a component is always allowed.
