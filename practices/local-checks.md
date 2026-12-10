# Local checks

Make git hooks and one `just check` command the primary quality gate, on
whatever machine does the work.

## Rule

- `just setup` installs the git hooks (lefthook). Every checkout runs it.
- Hooks:
  - `pre-commit`: fast checks only (formatting of staged files, secrets
    scan, large-file guard, protected-branch guard). Seconds, not minutes.
  - `commit-msg`: Conventional Commits format.
  - `pre-merge-commit`: protected/integration branch rules and the work
    file requirement.
  - `pre-push`: `just check` (when `RUN_CHECK_ON_PUSH=1`).
- `just check` is the one command that answers "is this ready?". Run it
  before saying work is done and before merging into `next`.
- `just check` runs what the host supports and reports what it skipped. A
  missing tool or unsupported platform is a skip, not a failure.

The check contract:

- `tools/check.sh` runs common checks, then every executable
  `tools/check.d/*.sh` in sorted order.
- Each check script prints one summary line and exits:
  - `0` pass
  - `1` fail
  - `3` skipped (tool missing, unsupported host)
- `tools/check.sh` prints a summary table and exits non-zero if any check
  failed.

```text
check                 result
common                pass
50-python             pass
60-swift              skip  (swift not installed)
summary: 2 pass, 0 fail, 1 skip
```

- Add a stack or tool by dropping a numbered script into `tools/check.d/`.
  Do not edit `justfile` or `tools/check.sh` for that.
- Report skipped parts honestly: in the work file, the pull request, and
  the graduation digest. "Checks pass" with skips must say which parts did
  not run.
- Bypassing hooks (`--no-verify`, `HOOKS_ALLOW_PROTECTED=1`) is for a human
  who knows why. Agents never bypass hooks.

Example plug-in:

```sh
#!/usr/bin/env bash
# tools/check.d/50-python.sh
set -u
if ! command -v uv >/dev/null 2>&1; then
  echo "50-python: skip (uv not installed)"; exit 3
fi
if uv run ruff check . && uv run pytest -q; then
  echo "50-python: pass"; exit 0
fi
echo "50-python: fail"; exit 1
```

## Why

Agents commit and push often. Hosted CI on every push is slow feedback and
costs minutes. Local hooks give feedback in seconds and cost nothing. One
command with a fixed contract means agents, humans, and CI all run the same
thing. Skips instead of failures let a project span platforms: a Linux
machine still checks what it can for a project that also targets macOS,
and says so.

## Variations

- `pre-commit` may be left off on machines where it is too slow; then
  `pre-push` must stay on.
- Projects without `just` can call `tools/check.sh` directly; keep the
  same contract.
- Other hook managers (pre-commit, husky) work; keep the hook logic in
  `tools/hooks/guard.sh` so it does not depend on the manager.

## Adopt

- REUSE: `kit/common/justfile`, `kit/common/lefthook.yml`,
  `kit/common/tools/check.sh`, `kit/common/tools/fmt.sh`,
  `kit/common/tools/hooks/guard.sh`, `kit/common/tools/hooks/config.sh`,
  plus `kit/<stack>/tools/check.d/50-<stack>.sh`.
- REFERENCE: add to `AGENTS.md`:
  `Run just check before saying work is done (Project Playbook practice
  local-checks, vX.Y.Z).`
- INSPIRE: keep one check command, pass/fail/skip, plug-in scripts, and
  honest reporting of skips.

## Check

```sh
lefthook version          # installed
ls .git/hooks             # pre-commit, commit-msg, pre-push present
just check; echo "exit=$?"
```

The summary table lists every `tools/check.d` script.

## Related

- [hosted-ci](hosted-ci.md)
- [secrets-and-large-files](secrets-and-large-files.md)
- [cross-platform](cross-platform.md)
- [agent-hooks](agent-hooks.md)
- [commits](commits.md)
