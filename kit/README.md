# Kit

The kit is the set of files a project copies from the playbook: agent
instructions, docs skeletons, git hooks, checks, and stack configuration.
Files are **copied**, never referenced at run time. A project owns its copy,
adapts it freely, and takes updates only when it chooses.

Each layer is laid out exactly as the files sit in a project:
`kit/<layer>/<path-in-project>`.

| Layer | What it adds |
| --- | --- |
| [common](common/) | `AGENTS.md`, `PROJECT_CONTEXT.md`, `docs/` (context, work files, decisions, architecture, standards), `justfile`, `lefthook.yml`, `tools/` (check, fmt, work, adr, kit, hooks), `.gitignore`, `.editorconfig`, `.gitattributes`, `renovate.json`, GitHub templates, thin CI |
| `python`, `rust`, `swift`, `cpp`, `flutter`, `typescript` | Tool configuration, `tools/check.d/50-<stack>.sh`, `tools/fmt.d/50-<stack>.sh`, `.github/workflows/ci-<stack>.yml` |
| [multi-repo](multi-repo/) | `tools/ws.sh`, `tools/hooks/pins.sh`, `docs/workspace.md`, for a workspace whose components are submodules |

Every project takes `common`, plus a stack layer per language, plus
`multi-repo` when it is a workspace. Run the stack's official scaffolder
first (`uv init`, `cargo new`, and so on; see the profiles); the kit goes on
top.

## Adding the kit

From a playbook checkout:

```sh
cd my-project
bash ../playbook/kit/common/tools/kit.sh add common python
```

`kit.sh` detects the checkout it runs from. From anywhere else, name the
source: `tools/kit.sh add common python --from ../playbook`, or
`--version v0.1.0` to fetch a release. With neither, it fetches the latest
release from GitHub. The environment variable `PLAYBOOK_SOURCE` (a URL or a
local path) overrides the default source.

- Existing files are never overwritten. They are listed as
  `skipped (exists)`, are not recorded, and are left for you to merge by
  hand. `--force` overwrites them.
- Then run `just setup` (hooks) and resolve the `TODO(kit):` markers.

## .kit.toml

`add` writes `.kit.toml` at the project root: the playbook version, the
layers, and a sha256 of every file as it was copied.

```toml
# Managed by tools/kit.sh. Records what was copied from Project Playbook.
source = "https://github.com/project-playbook/playbook"
version = "v0.1.0"
layers = ["common", "python"]

[files]
"justfile" = "sha256:<hex>"
"tools/check.sh" = "sha256:<hex>"
```

There are no "fixed" or "adaptable" flags. A file whose hash no longer
matches has been adapted; `just kit status` lists them. Commit `.kit.toml`
and let only `kit.sh` edit it.

## TODO(kit) markers

Kit files mark project-specific gaps with `TODO(kit): <instruction>`
comments. Resolving them is part of adopting the kit: replace each marker
with the real content, or delete it when it does not apply. `just check`
warns, without failing, while any remain.

## Updating

```sh
just kit status            # version, adapted files, latest release
just kit update            # to the latest release
just kit update --to v0.2.0
```

`update` needs a clean working tree. It fetches the recorded and target
releases, then for each file:

- unchanged since copied: replaced with the new version;
- adapted, kit file unchanged: kept;
- adapted, kit file changed: three-way merged with `git merge-file`
  (labels `project`, `old-kit`, `new-kit`); conflicts are left as markers;
- new in the kit: added, unless a project file already has that path;
- deleted by the project: left deleted;
- removed from the kit: reported, never deleted.

It rewrites `.kit.toml` and exits non-zero if conflicts remain. Review the
diff, resolve conflicts, run `just check`, and commit the update on a
feature branch like any other change. Nothing is ever pushed to projects.

`just check` runs `kit.sh stale`, which looks for a newer release at most
once a day (the time is kept in `.git/kit-last-check`). It prints one warning
line when a newer release exists, is silent offline, and never fails the
checks.

## Usually adapted, usually left as-is

Guidance, not rules; the hashes show what actually changed.

- **Usually adapted**: `AGENTS.md`, `PROJECT_CONTEXT.md`, `docs/context.md`,
  `docs/architecture/overview.md`, `docs/standards.md`,
  `tools/hooks/config.sh`, `.gitignore`, `.github/workflows/*.yml`, stack
  tool configuration.
- **Usually left as-is**: `justfile`, `lefthook.yml`, `tools/*.sh`,
  `tools/hooks/guard.sh`, `docs/work/README.md`,
  `docs/decisions/README.md` (outside the generated index),
  `docs/decisions/template.md`, `.editorconfig`, `.gitattributes`.

Prefer adding a file over editing a kit script: project-specific checks go
in `tools/check.d/`, hook settings in `tools/hooks/config.sh`. Files left
as-is update cleanly.

## Check and format plug-ins

`tools/check.sh` runs the common checks, then every executable
`tools/check.d/*.sh` in sorted order. `tools/fmt.sh` runs every
`tools/fmt.d/*.sh`. Name them `NN-<name>.sh` (stacks use `50-<stack>.sh`).

Each plug-in:

- runs from the project root and needs no arguments;
- prints one summary line (more detail only on failure);
- exits `0` pass, `1` fail, or `3` skipped (tool missing, unsupported host).

`check.sh` prints a summary table and fails if any check failed. A
non-executable file in `check.d/` is reported as skipped.

## Git hooks

`lefthook.yml` wires `tools/hooks/guard.sh`:

| Hook | Rule |
| --- | --- |
| pre-commit | No commits on protected branches (`HOOKS_ALLOW_PROTECTED=1` overrides, for people only); on the integration branch only merges; staged files over `LARGE_FILE_LIMIT` are rejected; `tools/hooks/pins.sh` when present |
| pre-commit (secrets) | `gitleaks` on staged changes; skipped with a warning when not installed |
| commit-msg | Conventional Commits; `wip:` and `fixup!` only off protected and integration branches |
| pre-merge-commit | Merges into the integration branch: no `wip:` or `fixup!` commits, a work file naming the branch, `just check` passes |
| pre-push | `just check` when the push has new commits |

Settings live in `tools/hooks/config.sh` (project-owned); environment
variables of the same name override it. Fast-forward merges skip hooks, so
`just setup` sets `branch.<integration>.mergeoptions --no-ff`.

## Developing the kit

Tests for the kit scripts are in [tests/run.sh](../tests/run.sh); run them
with `just test` from the playbook root.
