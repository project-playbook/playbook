#!/usr/bin/env bash
# The formatters behind `just fmt`. Runs every executable tools/fmt.d/*.sh in
# sorted order. Each plug-in prints one summary line and exits 0 (done),
# 1 (failed), or 3 (skipped: tool missing or host not supported).
set -uo pipefail
export LC_ALL=C

root=$(git rev-parse --show-toplevel) || exit 1
cd "$root" || exit 1

failed=0
ran=0
for plugin in tools/fmt.d/*.sh; do
  [[ -f $plugin ]] || continue
  name=$(basename "$plugin" .sh)
  if [[ ! -x $plugin ]]; then
    printf '• %s: not executable (chmod +x %s)\n' "$name" "$plugin"
    continue
  fi
  printf '• %s\n' "$name"
  ran=$((ran + 1))
  bash "$plugin"
  case $? in
    0 | 3) ;;
    *)
      echo "✗ $name failed"
      failed=1
      ;;
  esac
done

if [[ $ran == 0 ]]; then
  echo "No formatters configured (add tools/fmt.d/*.sh)."
fi
exit "$failed"
