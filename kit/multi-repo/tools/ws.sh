#!/usr/bin/env bash
# Switch all workspace components together, or report where each one is.
# Components are the submodules listed in .gitmodules (docs/workspace.md).
#
#   ws.sh status            branch, sync, local changes, and pin per component
#   ws.sh pinned            check every component out at its recorded pin
#   ws.sh <branch>          switch every component to <branch> (next, develop,
#                           or a shared feature branch such as feature/x)
#
# A component with local changes is never switched; it is reported instead.
# Never use `git submodule update --remote`: pins move only for releases.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"

components() {
  [[ -f .gitmodules ]] || return 0
  git config -f .gitmodules --get-regexp '^submodule\..*\.path$' | awk '{print $2}'
}

dirty() {
  [[ -n $(git -C "$1" status --porcelain --ignore-submodules=dirty) ]]
}

pin_of() {
  git rev-parse "HEAD:$1" 2>/dev/null || echo none
}

status() {
  local c head branch sync pin changes
  printf '%-20s %-30s %-12s %-8s %s\n' COMPONENT BRANCH SYNC CHANGES PIN
  while IFS= read -r c; do
    [[ -n $c ]] || continue
    if [[ ! -e $c/.git ]]; then
      printf '%-20s %s\n' "$c" "not checked out (git submodule update --init $c)"
      continue
    fi
    head=$(git -C "$c" rev-parse HEAD)
    branch=$(git -C "$c" symbolic-ref --short -q HEAD || echo "detached@${head:0:9}")
    sync=-
    if git -C "$c" rev-parse -q --verify "refs/remotes/origin/$branch" >/dev/null; then
      sync=$(git -C "$c" rev-list --left-right --count "HEAD...origin/$branch" | awk '{print "+" $1 " -" $2}')
    elif [[ $branch != detached@* ]]; then
      sync="not pushed"
    fi
    changes=clean
    dirty "$c" && changes=changed
    pin=$(pin_of "$c")
    if [[ $head == "$pin" ]]; then
      pin="at pin"
    else
      pin="pin ${pin:0:9}"
    fi
    printf '%-20s %-30s %-12s %-8s %s\n' "$c" "$branch" "$sync" "$changes" "$pin"
  done < <(components)
  echo
  echo "SYNC is ahead/behind origin. Fetch first for current numbers: git submodule foreach git fetch"
}

switch_one() {
  local c=$1 target=$2
  if [[ $target == pinned ]]; then
    git submodule update --init -- "$c" >/dev/null
    echo "$c: at pin $(pin_of "$c" | cut -c1-9)."
    return 0
  fi
  git -C "$c" fetch --quiet origin || echo "$c: fetch failed; using local refs."
  if ! git -C "$c" rev-parse -q --verify "refs/remotes/origin/$target" >/dev/null; then
    if git -C "$c" rev-parse -q --verify "refs/heads/$target" >/dev/null; then
      git -C "$c" switch --quiet "$target"
      echo "$c: on $target (local only)."
    else
      echo "$c: has no $target branch; left where it was."
    fi
    return 0
  fi
  if git -C "$c" rev-parse -q --verify "refs/heads/$target" >/dev/null; then
    git -C "$c" switch --quiet "$target"
    if ! git -C "$c" merge --quiet --ff-only "origin/$target" 2>/dev/null; then
      echo "$c: on $target, which has diverged from origin/$target; not updated."
      return 1
    fi
  else
    git -C "$c" switch --quiet --track "origin/$target"
  fi
  echo "$c: on $target."
}

switch_all() {
  local target=$1 c skipped=0
  while IFS= read -r c; do
    [[ -n $c ]] || continue
    if [[ ! -e $c/.git ]]; then
      git submodule update --init -- "$c"
    fi
    if dirty "$c"; then
      echo "! $c: has local changes; left on $(git -C "$c" symbolic-ref --short -q HEAD || echo detached)." >&2
      skipped=1
      continue
    fi
    switch_one "$c" "$target" </dev/null || skipped=1
  done < <(components)
  [[ $skipped == 0 ]] || echo "Some components were not switched; see above."
}

case ${1:-} in
  "" | -h | --help)
    sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'
    ;;
  status) status ;;
  *) switch_all "$1" ;;
esac
