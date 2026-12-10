#!/usr/bin/env bash
# Tests for the kit scripts. Each case runs real git commands in throwaway
# repositories, with kit/common/tools/hooks/guard.sh wired in as the git
# hooks. `just` is replaced by a stub that records its calls. No network,
# lefthook, or gitleaks needed; parts that need an optional tool say so.
#
#   bash tests/run.sh
set -uo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
kit=$repo/kit/common
guard=$kit/tools/hooks/guard.sh
kitsh=$kit/tools/kit.sh

# Run from a git hook (for example a pre-push check), git's repository
# variables and GIT_REFLOG_ACTION would leak into the test repositories.
for var in $(git rev-parse --local-env-vars) GIT_REFLOG_ACTION GIT_CONFIG_PARAMETERS \
  HOOKS_ALLOW_PROTECTED HOOKS_ALLOW_UNTAGGED_PIN HOOKS_CONFIG PROTECTED_BRANCHES \
  INTEGRATION_BRANCH REQUIRE_WORK_FILE LARGE_FILE_LIMIT RUN_CHECK_ON_PUSH \
  UNTAGGED_PIN_OK PLAYBOOK_SOURCE JUST_EXIT; do
  unset "$var"
done

# Scratch space: inside this repository's git directory when there is one,
# so nothing lands in the working tree or the system temp directory.
base=${TEST_TMPDIR:-}
if [[ -z $base ]]; then
  if common=$(git -C "$repo" rev-parse --git-common-dir 2>/dev/null); then
    base=$(cd "$repo" && cd "$common" && pwd)
  else
    base=${TMPDIR:-/tmp}
  fi
fi
tmp=$(mktemp -d "$base/playbook-tests.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
export GIT_CEILING_DIRECTORIES=$tmp

pass=0
fail=0
skips=()

ok() { pass=$((pass + 1)); }
bad() {
  fail=$((fail + 1))
  printf '  ✗ %s\n' "$1"
}
section() { echo "$1"; }

expect_ok() {
  local name=$1
  shift
  if "$@" >"$tmp/out" 2>&1; then ok; else
    bad "$name"
    sed 's/^/      /' "$tmp/out"
  fi
}

expect_fail() {
  local name=$1
  shift
  if "$@" >"$tmp/out" 2>&1; then bad "$name (expected failure)"; else ok; fi
}

# expect_out <name> <pattern> <command...>: command output contains pattern.
expect_out() {
  local name=$1 pattern=$2
  shift 2
  "$@" >"$tmp/out" 2>&1
  if grep -qF -- "$pattern" "$tmp/out"; then ok; else
    bad "$name (no '$pattern')"
    sed 's/^/      /' "$tmp/out"
  fi
}

# expect_silent <name> <command...>: command succeeds and prints nothing.
expect_silent() {
  local name=$1
  shift
  if "$@" >"$tmp/out" 2>&1 && [[ ! -s $tmp/out ]]; then ok; else
    bad "$name (expected no output)"
    sed 's/^/      /' "$tmp/out"
  fi
}

check() {
  local name=$1
  shift
  if "$@"; then ok; else bad "$name"; fi
}

sha() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}
has_line() { grep -qxF -- "$1" "$2" 2>/dev/null; }
has_text() { grep -qF -- "$1" "$2" 2>/dev/null; }

# Isolated git configuration, hooks, and a stub `just`.
cat >"$tmp/gitconfig" <<'EOF'
[user]
  name = Kit Test
  email = kit-test@example.invalid
[init]
  defaultBranch = develop
[protocol "file"]
  allow = always
[commit]
  gpgsign = false
[tag]
  gpgsign = false
[advice]
  detachedHead = false
EOF
export GIT_CONFIG_GLOBAL=$tmp/gitconfig GIT_CONFIG_NOSYSTEM=1 GIT_MERGE_AUTOEDIT=no
mkdir -p "$tmp/bin" "$tmp/hooks"
cat >"$tmp/bin/just" <<EOF
#!/usr/bin/env bash
echo "\$*" >>"$tmp/just.log"
exit "\${JUST_EXIT:-0}"
EOF
chmod +x "$tmp/bin/just"
export PATH=$tmp/bin:$PATH

for hook in pre-commit pre-merge-commit pre-push commit-msg; do
  # shellcheck disable=SC2016 # "$@" belongs to the generated hook
  printf '#!/usr/bin/env bash\nexec bash "%s" %s "$@"\n' "$guard" "$hook" >"$tmp/hooks/$hook"
done
chmod +x "$tmp/hooks/"*

commit_empty() { git commit -q --allow-empty -m "$1"; }

# ---------------------------------------------------------------------------
# A project with protected develop and main, and an integration branch next.
git init -q --bare "$tmp/origin.git"
git init -q "$tmp/proj"
cd "$tmp/proj" || exit 1
mkdir -p tools/hooks
cat >tools/hooks/config.sh <<'EOF'
PROTECTED_BRANCHES="main develop"
INTEGRATION_BRANCH="next"
REQUIRE_WORK_FILE=1
LARGE_FILE_LIMIT=1048576
RUN_CHECK_ON_PUSH=1
EOF
echo "check:" >justfile
git add -A
git commit -qm "chore: start"
git remote add origin "$tmp/origin.git"
git push -q origin develop
git branch next
git config core.hooksPath "$tmp/hooks"
git switch -qc feature/demo

msg_run() {
  printf '%s\n' "$1" >"$tmp/msg"
  bash "$guard" commit-msg "$tmp/msg"
}

section "commit-msg"
expect_ok "plain type" msg_run "feat: add export"
expect_ok "scope" msg_run "fix(parser/core): handle empty input"
expect_ok "breaking marker" msg_run "refactor!: drop the old flag"
expect_ok "scope and breaking marker" msg_run "feat(api)!: rename the endpoint"
expect_ok "every type" bash -c 'for t in feat fix docs style refactor perf test build ci chore revert; do
  printf "%s: x\n" "$t" >"$1"; bash "$2" commit-msg "$1" || exit 1; done' _ "$tmp/msg" "$guard"
expect_ok "merge subject" msg_run "Merge branch 'feature/x' into next"
expect_ok "revert subject" msg_run 'Revert "feat: add export"'
expect_ok "comments before the subject" msg_run "$(printf '# comment\n\nfeat: add export')"
expect_ok "subject of exactly 100 characters" msg_run "fix: $(printf 'x%.0s' {1..95})"
expect_fail "missing type" msg_run "add export"
expect_fail "unknown type" msg_run "feature: add export"
expect_fail "capitalised type" msg_run "Feat: add export"
expect_fail "no space after colon" msg_run "feat:add export"
expect_fail "empty summary" msg_run "feat: "
expect_fail "only comments" msg_run "# nothing here"
expect_fail "subject over 100 characters" msg_run "fix: $(printf 'x%.0s' {1..96})"
expect_ok "hooked commit on a feature branch" commit_empty "feat: wire the hooks"
expect_fail "hooked commit with a bad message" commit_empty "bad message"

section "wip rules"
expect_ok "wip on a feature branch" msg_run "wip: halfway"
expect_ok "fixup on a feature branch" msg_run "fixup! feat: add export"
expect_ok "squash on a feature branch" msg_run "squash! feat: add export"
expect_ok "amend on a feature branch" msg_run "amend! feat: add export"
git switch -q develop
expect_fail "wip on a protected branch" msg_run "wip: halfway"
git switch -q next
expect_fail "fixup on the integration branch" msg_run "fixup! feat: add export"
git switch -q feature/demo

section "branch guard"
git switch -q develop
expect_fail "commit on a protected branch" commit_empty "fix: on develop"
expect_ok "commit on a protected branch with override" env HOOKS_ALLOW_PROTECTED=1 git commit -q --allow-empty -m "fix: allowed"
git reset -q --hard origin/develop
expect_ok "environment overrides config.sh" env PROTECTED_BRANCHES="main" git commit -q --allow-empty -m "fix: not protected now"
git reset -q --hard origin/develop
git switch -q next
expect_fail "direct commit on the integration branch" commit_empty "fix: on next"
expect_ok "integration branch disabled" env INTEGRATION_BRANCH="" git commit -q --allow-empty -m "fix: next is ordinary"
git reset -q --hard origin/develop
git switch -q feature/demo

section "large files"
head -c 2000 /dev/zero >big.bin
git add big.bin
LARGE_FILE_LIMIT=1000 expect_fail "file over the limit" git commit -qm "chore: add big file"
LARGE_FILE_LIMIT=4000 expect_ok "file under the limit" git commit -qm "chore: add big file"
git reset -q --hard HEAD~1

section "merge into the integration branch"
work_file() { # <name> <branch>
  mkdir -p "docs/work/$1"
  printf '# %s\n\n- Tier: 0\n- Issue: pending\n- Branch: %s\n' "$1" "$2" >"docs/work/$1/work.md"
  git add docs
  git commit -qm "docs(work): record $1"
}
merge_clean() { git merge -q --no-ff --no-edit "$1"; }
merge_finish() { git merge -q --no-ff --no-commit "$1" >/dev/null 2>&1 && git commit -q --no-edit; }
merged() { [[ $(git rev-list --parents -n 1 HEAD | wc -w | tr -d ' ') -eq 3 ]]; }
abort() { git merge --abort 2>/dev/null || true; }
reset_next() { abort; git reset -q --hard develop; }

git switch -qc feature/messy develop
work_file messy feature/messy
commit_empty "wip: unfinished"
git switch -qc feature/no-notes develop
commit_empty "feat: no work file"
git switch -qc feature/wrong develop
work_file wrong feature/other
git switch -qc feature/good develop
work_file good feature/good
commit_empty "feat: good change"
git switch -q next

expect_fail "wip commits, clean merge" merge_clean feature/messy
reset_next
expect_fail "wip commits, merge finished by git commit" merge_finish feature/messy
reset_next
expect_fail "no work file, clean merge" merge_clean feature/no-notes
reset_next
expect_fail "no work file, merge finished by git commit" merge_finish feature/no-notes
reset_next
expect_fail "work file naming another branch" merge_clean feature/wrong
reset_next
REQUIRE_WORK_FILE=0 expect_ok "work file not required" merge_clean feature/no-notes
reset_next
: >"$tmp/just.log"
expect_ok "tidy branch with its work file, clean merge" merge_clean feature/good
check "clean merge created a merge commit" merged
check "clean merge ran just check" has_line check "$tmp/just.log"
reset_next
: >"$tmp/just.log"
expect_ok "tidy branch with its work file, merge finished by git commit" merge_finish feature/good
check "finished merge created a merge commit" merged
check "finished merge ran just check" has_line check "$tmp/just.log"
reset_next
JUST_EXIT=1 expect_fail "failing checks block the merge" merge_clean feature/good
reset_next
git switch -q develop
expect_fail "merge into a protected branch" merge_clean feature/good
abort
HOOKS_ALLOW_PROTECTED=1 expect_ok "merge into a protected branch with override" merge_clean feature/good
git reset -q --hard origin/develop

section "pre-push"
git switch -qc feature/push develop
commit_empty "feat: to push"
: >"$tmp/just.log"
JUST_EXIT=1 expect_fail "new branch with new commits runs failing checks" git push -q origin feature/push
check "pre-push ran just check" has_line check "$tmp/just.log"
expect_ok "new branch with passing checks" git push -q origin feature/push
JUST_EXIT=1 expect_ok "new branch with no new commits" git push -q origin feature/push:refs/heads/feature/alias
JUST_EXIT=1 expect_ok "branch deletion" git push -q origin --delete feature/alias
commit_empty "feat: more"
JUST_EXIT=1 expect_fail "existing branch with new commits" git push -q origin feature/push
JUST_EXIT=1 RUN_CHECK_ON_PUSH=0 expect_ok "checks on push disabled" git push -q origin feature/push

section "secrets"
if command -v gitleaks >/dev/null 2>&1; then
  printf 'token = "%s%s"\n' "gh""p_" "8fK2mQ9xLr4TzW7vB1nC5yHs3DjE6aUo0PgV" >leak.txt
  git add leak.txt
  expect_fail "staged secret" bash "$guard" secrets
  git rm -q --cached leak.txt
  rm leak.txt
  echo "nothing secret" >plain.txt
  git add plain.txt
  expect_ok "staged ordinary file" bash "$guard" secrets
  git rm -q --cached plain.txt
  rm plain.txt
else
  skips+=("secret scan (gitleaks not installed)")
fi

# ---------------------------------------------------------------------------
section "kit: fresh project from this playbook"
git init -q "$tmp/fresh"
cd "$tmp/fresh" || exit 1
echo "# fresh" >README.md
git add README.md
git commit -qm "chore: start"
expect_ok "add common from this checkout" bash "$kitsh" add common
check "manifest written" test -f .kit.toml
check "manifest records the layer" has_line 'layers = ["common"]' .kit.toml
check "manifest records justfile hash" grep -q '^"justfile" = "sha256:[0-9a-f]\{64\}"$' .kit.toml
check "scripts stay executable" test -x tools/check.sh
check "README.md was kept" has_line "# fresh" README.md
expect_out "existing files are listed" "skipped (exists): AGENTS.md" bash "$kitsh" add common
expect_ok "STATUS.md matches the generator" bash tools/work.sh status --check
expect_ok "ADR index matches the generator" bash tools/adr.sh index --check
git add -A
git commit -qm "chore: add kit"
PLAYBOOK_SOURCE=$tmp/offline expect_ok "kit check.sh passes on a fresh copy" bash tools/check.sh
expect_out "status lists adapted files" "0 adapted" env PLAYBOOK_SOURCE="$tmp/offline" bash tools/kit.sh status

section "work.sh"
git switch -qc feature/demo
expect_ok "new tier 0" bash tools/work.sh new export-csv
w=docs/work/export-csv/work.md
check "Tier field" has_line "- Tier: 0" "$w"
check "Issue pending" has_line "- Issue: pending" "$w"
check "Branch is the current branch" has_line "- Branch: feature/demo" "$w"
check "Repos field" has_line "- Repos: fresh" "$w"
for s in Goal Decisions Progress Next; do
  check "section $s" has_line "## $s" "$w"
done
check "tier 0 has no design.md" test ! -e docs/work/export-csv/design.md
check "STATUS.md lists it" has_text "[export-csv](export-csv/work.md) | 0 |" docs/work/STATUS.md
expect_ok "status --check after new" bash tools/work.sh status --check
expect_ok "new tier 1" bash tools/work.sh new sync-engine 1
for s in "Problem, goals, non-goals" "Options and choice" "Architecture" \
  "Interfaces and contracts" "Build or buy" "Risks, open questions, cross-platform" \
  "Acceptance checks" "Task breakdown"; do
  check "design.md section $s" has_line "## $s" docs/work/sync-engine/design.md
done
expect_fail "name not kebab-case" bash tools/work.sh new Bad_Name
expect_fail "tier 2" bash tools/work.sh new other 2
expect_fail "existing name" bash tools/work.sh new export-csv
awk '{ print } /^## Goal$/ { print ""; print "Export | as CSV."; getline }' "$w" >"$w.new" && mv "$w.new" "$w"
expect_fail "status --check notices a stale STATUS.md" bash tools/work.sh status --check
expect_ok "status regenerates" bash tools/work.sh status
expect_ok "status --check after regeneration" bash tools/work.sh status --check
check "pipes are escaped in STATUS.md" has_text 'Export \| as CSV.' docs/work/STATUS.md
git add -A
git commit -qm "docs(work): start"
expect_ok "done" bash tools/work.sh "done" export-csv
check "moved to done" test -f docs/work/done/export-csv/work.md
check "moved with git mv" bash -c 'git diff --cached --name-status | grep -q "^R.*docs/work/done/export-csv/work.md"'
check "STATUS.md drops it" bash -c '! grep -q export-csv docs/work/STATUS.md'
expect_ok "status --check after done" bash tools/work.sh status --check
git add -A && git commit -qm "docs(work): finish export-csv"
git switch -q develop
expect_ok "new on a protected branch" bash tools/work.sh new on-develop
check "branch defaults to feature/<name>" has_line "- Branch: feature/on-develop" docs/work/on-develop/work.md
git reset -q --hard
git clean -qfd
git switch -q feature/demo

section "adr.sh"
expect_ok "new" bash tools/adr.sh new "Use SQLite for storage"
a=docs/decisions/0002-use-sqlite-for-storage.md
check "numbered file" test -f "$a"
check "title" has_line "# ADR-0002: Use SQLite for storage" "$a"
check "status Proposed" has_line "- Status: Proposed" "$a"
check "index row" has_text "| [0002](0002-use-sqlite-for-storage.md) | Use SQLite for storage | Proposed |" docs/decisions/README.md
expect_ok "index --check after new" bash tools/adr.sh index --check
expect_ok "supersede" bash tools/adr.sh supersede 2 "Use a server database"
b=docs/decisions/0003-use-a-server-database.md
check "superseding ADR records it" has_line "- Supersedes: ADR-0002" "$b"
check "old ADR is marked" has_line "- Status: Superseded by ADR-0003" "$a"
check "index shows the supersession" has_text "| Superseded by ADR-0003 |" docs/decisions/README.md
expect_fail "supersede a missing ADR" bash tools/adr.sh supersede 42 "Nothing"
expect_fail "new without a title" bash tools/adr.sh new
sed 's/Use a server database/Edited by hand/' docs/decisions/README.md >"$tmp/readme" && cp "$tmp/readme" docs/decisions/README.md
expect_fail "index --check notices a stale index" bash tools/adr.sh index --check
expect_ok "index regenerates" bash tools/adr.sh index
expect_ok "index --check after regeneration" bash tools/adr.sh index --check

# ---------------------------------------------------------------------------
section "kit: versions, update, stale"
pb=$tmp/pb
git init -q "$pb"
mkdir -p "$pb/kit/common/tools" "$pb/kit/extra"
printf 'one\n' >"$pb/kit/common/a.txt"
printf 'line1\nline2\nline3\nline4\nline5\n' >"$pb/kit/common/b.txt"
printf 'alpha\nbeta\ngamma\n' >"$pb/kit/common/c.txt"
printf 'old\n' >"$pb/kit/common/gone.txt"
printf '#!/usr/bin/env bash\necho hi\n' >"$pb/kit/common/tools/x.sh"
chmod +x "$pb/kit/common/tools/x.sh"
printf 'extra\n' >"$pb/kit/extra/e.txt"
git -C "$pb" add -A
git -C "$pb" commit -qm "feat: first kit"
git -C "$pb" tag v0.0.1
printf 'one-v2\n' >"$pb/kit/common/a.txt"
printf 'line1\nline2\nline3\nline4\nline5-kit\n' >"$pb/kit/common/b.txt"
printf 'alpha\nbeta-kit\ngamma\n' >"$pb/kit/common/c.txt"
printf 'new\n' >"$pb/kit/common/new.txt"
git -C "$pb" rm -q kit/common/gone.txt
git -C "$pb" add -A
git -C "$pb" commit -qm "feat: second kit"
git -C "$pb" tag v0.0.2

git init -q "$tmp/kp"
cd "$tmp/kp" || exit 1
printf 'mine\n' >e.txt
git add -A
git commit -qm "chore: start"
export PLAYBOOK_SOURCE=$pb
expect_ok "add common at v0.0.1" bash "$kitsh" add common --version v0.0.1
check "version recorded" has_line 'version = "v0.0.1"' .kit.toml
check "local source path not recorded" has_line 'source = "https://github.com/project-playbook/playbook"' .kit.toml
check "file copied" has_line one a.txt
check "executable bit kept" test -x tools/x.sh
check "hash recorded" grep -q '^"gone.txt" = "sha256:' .kit.toml
expect_fail "add at another version" bash "$kitsh" add extra --version v0.0.2
expect_out "existing file skipped" "skipped (exists): e.txt" bash "$kitsh" add extra --version v0.0.1
check "skipped file kept" has_line mine e.txt
check "skipped file not recorded" bash -c '! grep -q "^\"e.txt\"" .kit.toml'
check "layers merged" has_line 'layers = ["common", "extra"]' .kit.toml
expect_ok "add --force overwrites" bash "$kitsh" add extra --version v0.0.1 --force
check "forced file copied" has_line extra e.txt
check "forced file recorded" grep -q '^"e.txt" = "sha256:' .kit.toml
expect_out "status, nothing adapted" "0 adapted" bash "$kitsh" status
printf 'line1-project\nline2\nline3\nline4\nline5\n' >b.txt
printf 'alpha\nbeta-project\ngamma\n' >c.txt
git add -A
git commit -qm "chore: adapt kit files"
expect_out "status lists adapted files" "adapted  b.txt" bash "$kitsh" status
expect_out "status names the latest version" "Latest playbook version: v0.0.2" bash "$kitsh" status

stamp=$(git rev-parse --git-common-dir)/kit-last-check
rm -f "$stamp"
PLAYBOOK_SOURCE=$tmp/offline expect_silent "stale is silent offline" bash "$kitsh" stale
rm -f "$stamp"
expect_out "stale reports a newer version" "v0.0.2 is available" bash "$kitsh" stale
expect_silent "stale checks at most once a day" bash "$kitsh" stale

echo dirty >>a.txt
expect_fail "update refuses a dirty tree" bash "$kitsh" update
git checkout -q -- a.txt
bash "$kitsh" update >"$tmp/update.out" 2>&1
rc=$?
check "update exits 1 when conflicts remain" test "$rc" = 1
check "unchanged file replaced" has_line one-v2 a.txt
check "adapted file merged: project change kept" has_line line1-project b.txt
check "adapted file merged: kit change applied" has_line line5-kit b.txt
check "conflicting file has markers" has_line "<<<<<<< project" c.txt
check "conflict labels the new kit" has_text ">>>>>>> new-kit" c.txt
check "new kit file added" has_line new new.txt
check "removed kit file kept" test -f gone.txt
check "removed kit file reported" has_text "removed from the kit: gone.txt" "$tmp/update.out"
check "version updated" has_line 'version = "v0.0.2"' .kit.toml
check "new file recorded" grep -q '^"new.txt" = "sha256:' .kit.toml
check "removed file dropped from manifest" bash -c '! grep -q "^\"gone.txt\"" .kit.toml'
check "replaced file hash matches" bash -c 'grep -q "^\"a.txt\" = \"sha256:$1\"" .kit.toml' _ "$(sha a.txt)"
git add -A
git commit -qm "chore: update kit"
expect_out "update when current" "Already at kit v0.0.2" bash "$kitsh" update
unset PLAYBOOK_SOURCE

# ---------------------------------------------------------------------------
section "multi-repo: pins and ws"
git init -q "$tmp/comp"
(
  cd "$tmp/comp" || exit 1
  echo 1 >f && git add f && git commit -qm "feat: one"
  echo 2 >f && git commit -qam "feat: two" && git tag v0.1.0
  echo 3 >f && git commit -qam "feat: three"
)
first=$(git -C "$tmp/comp" rev-parse HEAD~2)
tagged=$(git -C "$tmp/comp" rev-parse v0.1.0)
git init -q "$tmp/ws"
cd "$tmp/ws" || exit 1
git submodule add -q "$tmp/comp" comp 2>/dev/null
mkdir -p tools/hooks
cp "$repo/kit/multi-repo/tools/hooks/pins.sh" "$repo/kit/multi-repo/tools/ws.sh" tools/
mv tools/pins.sh tools/hooks/pins.sh
git add -A
git commit -qm "chore: add comp"
git config core.hooksPath "$tmp/hooks"
git switch -qc feature/pins
pin() { git -C comp checkout -q "$1" && git add comp && git commit -qm "chore: pin comp"; }
expect_ok "tagged pin" pin "$tagged"
expect_fail "untagged pin" pin "$first"
git reset -q
UNTAGGED_PIN_OK=comp expect_ok "untagged pin on develop history, opted out" pin "$first"
git -C comp checkout -q develop
(cd comp && git commit -q --allow-empty -m "feat: local only")
UNTAGGED_PIN_OK=comp expect_fail "opted out, but not on any origin branch" pin "$(git -C comp rev-parse HEAD)"
git reset -q
HOOKS_ALLOW_UNTAGGED_PIN=1 expect_ok "person overrides the pin rule" pin "$(git -C comp rev-parse HEAD)"
expect_out "ws status lists components" "comp " bash tools/ws.sh status
git -C comp checkout -q "$tagged"
expect_out "ws switches components" "comp: on develop." bash tools/ws.sh develop
check "component on the branch" test "$(git -C comp symbolic-ref --short HEAD)" = develop
echo change >comp/f
expect_out "ws skips a component with changes" "comp: has local changes" bash tools/ws.sh main
git -C comp checkout -q -- f

echo
for s in ${skips[@]+"${skips[@]}"}; do
  echo "skipped: $s"
done
echo "$pass passed, $fail failed"
[[ $fail == 0 ]]
