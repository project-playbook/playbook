#!/usr/bin/env bash
# The local checks behind `just check`. Run them before saying work is done;
# the pre-push hook and merges into the integration branch run them too.
#
# Common checks run first. Then every executable tools/check.d/*.sh runs in
# sorted order. Each plug-in prints one summary line and exits 0 (pass),
# 1 (fail), or 3 (skipped: tool missing or host not supported). A missing
# tool is reported as skipped, not failed, so the same command works on any
# machine. The run fails when any check fails.
set -uo pipefail
export LC_ALL=C

root=$(git rev-parse --show-toplevel) || exit 1
cd "$root" || exit 1

names=()
results=()
marker='TODO''(kit)'

record() {
  names+=("$1")
  results+=("$2")
}

# Runs a check function or script and records PASS, FAIL, SKIP, or WARN.
step() {
  local name=$1 rc
  shift
  printf '• %s\n' "$name"
  "$@"
  rc=$?
  case $rc in
    0) record "$name" PASS ;;
    3) record "$name" SKIP ;;
    4) record "$name" WARN ;;
    *) record "$name" FAIL ;;
  esac
}

# shellcheck disable=SC2329 # invoked through step
shellcheck_scripts() {
  local f
  local -a files=()
  if ! command -v shellcheck >/dev/null 2>&1; then
    echo "  shellcheck is not installed"
    return 3
  fi
  while IFS= read -r f; do
    [[ -f $f ]] && files+=("$f")
  done < <(git ls-files --cached --others --exclude-standard -- '*.sh')
  [[ ${#files[@]} -gt 0 ]] || return 0
  shellcheck "${files[@]}" || return 1
  echo "  ${#files[@]} script(s) clean"
}

# shellcheck disable=SC2329 # invoked through step
agents_size() {
  local lines
  [[ -f AGENTS.md ]] || { echo "  no AGENTS.md"; return 3; }
  lines=$(wc -l <AGENTS.md | tr -d ' ')
  if [[ $lines -gt 150 ]]; then
    echo "  AGENTS.md has $lines lines; keep it within 150 and move detail into docs/."
    return 1
  fi
  echo "  $lines lines"
}

# shellcheck disable=SC2329 # invoked through step
kit_markers() {
  local files f
  files=$(git grep --untracked -l -F "$marker" -- . 2>/dev/null || true)
  [[ -n $files ]] || return 0
  echo "  $marker markers left to resolve in:"
  while IFS= read -r f; do
    echo "    $f"
  done <<<"$files"
  return 4
}

# shellcheck disable=SC2329 # invoked through step
script_check() {
  local script=$1
  shift
  [[ -f $script ]] || { echo "  $script is missing"; return 3; }
  bash "$script" "$@"
}

step shellcheck shellcheck_scripts
step "AGENTS.md size" agents_size
step "kit markers" kit_markers
step "work status" script_check tools/work.sh status --check
step "decision index" script_check tools/adr.sh index --check

for plugin in tools/check.d/*.sh; do
  [[ -f $plugin ]] || continue
  name=$(basename "$plugin" .sh)
  if [[ ! -x $plugin ]]; then
    printf '• %s\n  not executable (chmod +x %s)\n' "$name" "$plugin"
    record "$name" SKIP
    continue
  fi
  step "$name" bash "$plugin"
done

# Non-blocking: says when a newer playbook kit exists, at most once a day.
if [[ -f tools/kit.sh ]]; then
  bash tools/kit.sh stale || true
fi

echo
echo "Summary"
failed=0
i=0
while [[ $i -lt ${#names[@]} ]]; do
  printf '  %-5s %s\n' "${results[$i]}" "${names[$i]}"
  [[ ${results[$i]} == FAIL ]] && failed=1
  i=$((i + 1))
done
if [[ $failed == 0 ]]; then
  echo "✓ checks passed"
else
  echo "✗ checks failed"
fi
exit "$failed"
