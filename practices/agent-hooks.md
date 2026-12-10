# Agent hooks

Use agent lifecycle hooks to load context at session start and to warn
about unfinished work at the end, while git hooks stay the real gate.

## Rule

- Agent hooks help; git hooks enforce. Never rely on an agent hook for a
  rule that matters. Anything that must hold is checked again by the git
  hooks in [local-checks](local-checks.md), because people, other agents,
  and IDEs commit without agent hooks.
- Useful hooks:
  - Session start: print the current branch, the matching work file
    (`docs/work/<name>/work.md` by `Branch:` line), and `docs/context.md`,
    so the agent resumes from the files instead of guessing.
  - Stop / session end: warn when there are uncommitted changes, when the
    work file was not updated on this branch, or when `just check` has not
    passed since the last change. Warn; do not block.
  - Before a shell command (optional): refuse obviously destructive
    commands, such as `git push --force` to protected branches or
    `git reset --hard` on shared branches.
- Keep hook scripts small, fast (well under a second where possible), and
  silent when there is nothing to say.
- Write them once in `tools/agent-hooks/*.sh` following
  [cross-platform](cross-platform.md) rules, then point each tool's config
  at them. Generate or copy the per-tool config from one source; do not
  maintain three versions of the logic.

Where tools look, at the time of writing (check current docs; names and
formats change):

| Tool | Config | Typical events |
| --- | --- | --- |
| Claude Code | `.claude/settings.json` `hooks` | `SessionStart`, `PreToolUse`, `Stop` |
| GitHub Copilot (coding agent, CLI) | `.github/hooks/*.json` | `sessionStart`, `preToolUse`, `sessionEnd` |
| Cursor | `.cursor/hooks.json` | `beforeShellExecution`, `stop` |

Example session-start script:

```sh
#!/usr/bin/env bash
# tools/agent-hooks/session-start.sh
set -u
branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null) || exit 0
echo "Branch: $branch"
for f in docs/work/*/work.md; do
  [ -f "$f" ] || continue
  if grep -q "^- Branch: $branch\$" "$f"; then
    echo "Work file: $f"; sed -n '/^## Next/,$p' "$f"
  fi
done
[ -f docs/context.md ] && sed -n '1,20p' docs/context.md
exit 0
```

## Why

Agents start each session cold. A session-start hook puts the right work
file in front of them every time, which is more reliable than hoping they
follow "read the work file first". A stop hook catches the most common
failure: finished work left uncommitted or undocumented. But agent hooks
run only in that tool, can be disabled, and differ by vendor, so they are
a convenience layer over git hooks, not a replacement.

## Variations

- Tools without hooks: rely on `AGENTS.md` instructions plus git hooks.
- Teams may add a post-edit hook that runs the formatter on changed files.
  Keep it fast or agents will time out.
- Personal hooks (in the user's home config) are fine for personal habits;
  project rules belong in the repository.

## Adopt

- REUSE: no kit files yet. Write `tools/agent-hooks/` scripts following the
  example and wire them into each tool you use.
- REFERENCE: add to `AGENTS.md`:
  `Agent hooks in tools/agent-hooks/ load context and warn; git hooks
  enforce (Project Playbook practice agent-hooks, vX.Y.Z).`
- INSPIRE: keep session-start context loading, a non-blocking stop
  warning, one shared script source, and git hooks as the backstop.

## Check

```sh
ls tools/agent-hooks/
shellcheck tools/agent-hooks/*.sh
bash tools/agent-hooks/session-start.sh     # prints branch and work file
```

Each tool config you use points at the shared scripts, not inline logic.

## Related

- [local-checks](local-checks.md)
- [work-files](work-files.md)
- [agent-instructions](agent-instructions.md)
- [cross-platform](cross-platform.md)
