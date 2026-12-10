# Cross-platform

Never assume one operating system: write scripts and docs that work on
macOS, Linux, and Windows (via Git Bash), and check each target platform.

## Rule

Shell scripts:

- `#!/usr/bin/env bash` and `set -eu` (add `-o pipefail` where useful).
- Must run on bash 3.2 (the macOS default) and current Linux bash. That
  means no associative arrays (`declare -A`), no `mapfile`/`readarray`, no
  `${var,,}` case conversion, no `&>>`, no `|&`.
- Avoid GNU-only and BSD-only flags. Common traps and portable choices:

| Avoid | Use instead |
| --- | --- |
| `sed -i` | write to a file in the repo, then `mv` |
| `readlink -f` | `cd "$(dirname "$p")" && pwd -P` |
| `date -d`, `date -v` | compute in the language runtime, or avoid |
| `stat -c`, `stat -f` | `wc -c < file` for size; `ls -l` parsing as last resort |
| `grep -P` | `grep -E` |
| `sha256sum` only | `sha256sum`, falling back to `shasum -a 256` |
| `xargs -r` | guard empty input explicitly |

- Every script passes `shellcheck`. `just check` runs it on tracked `*.sh`.
- Quote every expansion. Handle paths with spaces.
- Do not depend on `/tmp`; write scratch files inside the repository
  (ignored) or use the language runtime's temp API.

Paths and files:

- Build paths with the language's path API, never by joining strings with
  `/` or `\`.
- Do not hard-code home directories, `/usr/local`, `/opt/homebrew`, or
  drive letters. Discover tools with `command -v`.
- Treat file names as case-sensitive in code, but never rely on two names
  differing only by case.
- `.gitattributes` sets `* text=auto eol=lf`; Windows-only files
  (`*.bat`, `*.cmd`, `*.ps1`) keep `eol=crlf`.
- `.editorconfig` fixes indentation and final newlines for all editors.

Checks:

- Each target platform runs `just check` locally, or in CI once it is a
  target. Platform-specific checks skip (exit 3) on other hosts and say so.
- Docs give commands that work on every supported platform, or label
  platform-specific ones.

## Why

Projects that start on one OS rarely stay there, and each hidden
assumption becomes a porting bug later. Agents inherit the habits of
whatever machine they run on. bash 3.2 is still the default on macOS, so a
script using bash 4 features works on Linux and fails on a fresh Mac. Git
Bash gives Windows a usable POSIX shell without a second script dialect.

## Variations

- Projects that never run on Windows still follow the bash 3.2 and
  portable-flag rules; they cost little.
- Complex tooling may be better written in the project's language (Python,
  Rust, TypeScript) than in shell.
- Windows-native contributors may add PowerShell wrappers, but the
  canonical logic stays in one place.

## Adopt

- REUSE: `kit/common/.editorconfig`, `kit/common/.gitattributes`,
  `kit/common/tools/check.sh` (shellcheck), and the kit scripts, which
  follow these rules.
- REFERENCE: add to `AGENTS.md`:
  `Do not assume one OS; scripts run on bash 3.2 and pass shellcheck
  (Project Playbook practice cross-platform, vX.Y.Z).`
- INSPIRE: keep the bash 3.2 floor, the portable-flags table, and
  per-platform skips.

## Check

```sh
git ls-files '*.sh' | xargs shellcheck
git grep -nE 'declare -A|mapfile|readarray|sed -i|readlink -f|date -d|stat -c' -- '*.sh'
/bin/bash --version | head -1    # on macOS: 3.2; run just check with it
```

## Related

- [local-checks](local-checks.md)
- [hosted-ci](hosted-ci.md)
- [agent-hooks](agent-hooks.md)
