#!/usr/bin/env bash
# Pin rule for multi-repo workspaces. tools/hooks/guard.sh pre-commit runs it
# when this file exists (docs/workspace.md).
#
# A committed gitlink (a pin) records a released component: the staged commit
# must carry a tag in that component. During development, components sit on
# any branch and their gitlink changes stay uncommitted.
#
# UNTAGGED_PIN_OK (tools/hooks/config.sh or the environment) lists components
# whose pin may also be any commit already on their origin's develop, main, or
# master branch. HOOKS_ALLOW_UNTAGGED_PIN=1 lets a person skip the rule for
# one commit, for example when adding a component. Agents must not set it.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"

env_ok=${UNTAGGED_PIN_OK-} has_ok=${UNTAGGED_PIN_OK+1}
if [[ -f tools/hooks/config.sh ]]; then
  # shellcheck source=/dev/null
  . tools/hooks/config.sh
fi
[[ -n $has_ok ]] && UNTAGGED_PIN_OK=$env_ok
UNTAGGED_PIN_OK=${UNTAGGED_PIN_OK-}

[[ ${HOOKS_ALLOW_UNTAGGED_PIN:-} == 1 ]] && exit 0

fail() {
  echo "✗ $*" >&2
  exit 1
}

history_ok() {
  local c
  for c in $UNTAGGED_PIN_OK; do
    [[ $c == "$1" ]] && return 0
  done
  return 1
}

pin_ok() {
  local path=$1 sha=$2 b
  [[ -e $path/.git ]] || return 1
  [[ -n $(git -C "$path" tag --points-at "$sha" 2>/dev/null) ]] && return 0
  if history_ok "$path"; then
    for b in develop main master; do
      git -C "$path" merge-base --is-ancestor "$sha" "origin/$b" 2>/dev/null && return 0
    done
  fi
  return 1
}

while IFS= read -r line; do
  [[ -n $line ]] || continue
  meta=${line%%$'\t'*}
  path=${line#*$'\t'}
  read -r _ new_mode _ new_sha _ <<<"$meta"
  [[ $new_mode == 160000 ]] || continue
  pin_ok "$path" "$new_sha" && continue
  fail "The $path pin moves to ${new_sha:0:12}, which is not a tagged release.
  Pins record releases only. Leave development checkouts uncommitted:
    git restore --staged $path
  If this is a release, fetch the component's tags first: git -C $path fetch --tags"
done < <(git diff --cached --raw --no-abbrev)
