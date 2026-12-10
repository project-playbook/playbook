#!/usr/bin/env bash
# Checks for the playbook repository itself (the kit's projects use
# kit/common/tools/check.sh instead).
#
#   1. shellcheck on every tracked and untracked *.sh
#   2. the kit script tests (tests/run.sh)
#   3. no private terms anywhere; the owner's name only in LICENSE
#   4. relative Markdown links resolve
#   5. scripts that must be executable are
set -uo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root" || exit 1
export LC_ALL=C

failed=0
results=()

record() { # status name
  results+=("$(printf '%-5s %s' "$1" "$2")")
  [[ $1 == FAIL ]] && failed=1
  return 0
}

files() { # git pathspecs...
  git ls-files -z --cached --others --exclude-standard -- "$@" |
    while IFS= read -r -d '' f; do [[ -f $f ]] && printf '%s\n' "$f"; done
}

step_shellcheck() {
  echo "• shellcheck"
  if ! command -v shellcheck >/dev/null 2>&1; then
    echo "  shellcheck not installed"
    record SKIP shellcheck
    return
  fi
  local list=() f
  while IFS= read -r f; do list+=("$f"); done < <(files '*.sh')
  if ((${#list[@]} == 0)); then
    record PASS shellcheck
    return
  fi
  if shellcheck -x "${list[@]}"; then
    echo "  ${#list[@]} script(s) clean"
    record PASS shellcheck
  else
    record FAIL shellcheck
  fi
}

step_tests() {
  echo "• kit tests"
  local out
  if out=$(bash tests/run.sh 2>&1); then
    echo "  $(printf '%s\n' "$out" | tail -1)"
    record PASS "kit tests"
  else
    printf '%s\n' "$out" | sed 's/^/  /'
    record FAIL "kit tests"
  fi
}

step_terms() {
  echo "• private terms"
  # Built from pieces so this file does not match itself.
  local terms=("ros""coe" "mi""ax" "tin""man" "lw-""doctrine" "software-""kit" "frame""kit")
  local args=() t hits bad=0
  for t in "${terms[@]}"; do args+=(-e "$t"); done
  hits=$(git grep --untracked -I -i -n "${args[@]}" -- . 2>/dev/null || true)
  if [[ -n $hits ]]; then
    printf '%s\n' "$hits" | sed 's/^/  /'
    bad=1
  fi
  hits=$(git grep --untracked -I -i -l -e "loose""wired" -- . ':!LICENSE' 2>/dev/null || true)
  if [[ -n $hits ]]; then
    echo "  only LICENSE may name the owner; found in:"
    printf '%s\n' "$hits" | sed 's/^/    /'
    bad=1
  fi
  if ((bad)); then record FAIL "private terms"; else record PASS "private terms"; fi
}

step_links() {
  echo "• markdown links"
  local f dir target path broken=0 count=0
  while IFS= read -r f; do
    dir=$(dirname "$f")
    while IFS= read -r target; do
      count=$((count + 1))
      path=${target%%#*}
      [[ -n $path ]] || continue
      if [[ $path == /* ]]; then
        path=.$path
      else
        path=$dir/$path
      fi
      if [[ ! -e $path ]]; then
        echo "  $f: broken link ($target)"
        broken=1
      fi
    done < <(links "$f")
  done < <(files '*.md')
  if ((broken)); then
    record FAIL "markdown links"
  else
    echo "  $count relative link(s) resolve"
    record PASS "markdown links"
  fi
}

# Relative link targets of one Markdown file, outside code fences and inline
# code; web, mail, and anchor-only links are left out.
links() {
  awk '
    /^[ \t]*(```|~~~)/ { fence = !fence; next }
    fence { next }
    {
      line = $0
      gsub(/`[^`]*`/, "", line)
      while (match(line, /\]\([^) \t]+/)) {
        t = substr(line, RSTART + 2, RLENGTH - 2)
        line = substr(line, RSTART + RLENGTH)
        if (t ~ /^(https?:|mailto:|#)/) continue
        sub(/^</, "", t); sub(/>$/, "", t)
        print t
      }
    }
  ' "$1"
}

step_modes() {
  echo "• executable scripts"
  local f bad=0
  while IFS= read -r f; do
    if [[ ! -x $f ]]; then
      echo "  not executable: $f (chmod +x, and git update-index --chmod=+x)"
      bad=1
    fi
  done < <(files 'tools/*.sh' 'tests/*.sh' 'kit/*/tools/*.sh' 'kit/*/tools/hooks/*.sh' \
    'kit/*/tools/check.d/*.sh' 'kit/*/tools/fmt.d/*.sh' | grep -v '/hooks/config\.sh$')
  if ((bad)); then record FAIL "executable scripts"; else record PASS "executable scripts"; fi
}

step_shellcheck
step_terms
step_links
step_modes
step_tests

echo
echo "Summary"
printf '  %s\n' "${results[@]}"
if ((failed)); then
  echo "✗ checks failed"
  exit 1
fi
echo "✓ all checks passed"
