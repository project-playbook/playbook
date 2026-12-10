# Get the playbook at a tagged version

Kit files are copied from a tagged playbook release. Never copy from a branch:
a tag makes the copy reproducible and lets `tools/kit.sh` compare versions
later.

## Find the latest tag

```bash
git ls-remote --tags --refs --sort=-v:refname \
  https://github.com/project-playbook/playbook 'v*' | head -n 1
```

The last field of the output is `refs/tags/vX.Y.Z`. Show the tag to the
human. If they want a different version, use theirs. If the command fails
(offline, no tags yet), stop and tell the human; do not fall back to a
branch.

## Shallow clone it into a temporary directory

```bash
PLAYBOOK_TAG=vX.Y.Z   # the tag chosen above
PLAYBOOK_DIR="$(mktemp -d)"
git clone --quiet --depth 1 --branch "$PLAYBOOK_TAG" \
  https://github.com/project-playbook/playbook "$PLAYBOOK_DIR"
```

`mktemp -d` works on Linux, macOS, and Git Bash. Keep the directory outside
the project so nothing from it is committed by accident. Delete it when the
work is finished.

## What to read in it

| Path | Use |
| --- | --- |
| `practices/README.md` | Index of practices; one file per practice |
| `patterns/README.md` | Index of language-neutral architecture patterns |
| `patterns/composition/` | Patterns for combining several stacks |
| `profiles/<stack>.md` | Official scaffolder commands, tools, ignore lines |
| `kit/README.md` | Kit layers and how `kit.sh` copies them |
| `CHANGELOG.md` | Changes and migration notes per release |

Read only the files the current step needs. Do not paste whole files into the
conversation; summarize them for the human.
