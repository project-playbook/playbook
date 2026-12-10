#!/usr/bin/env bash
# Architecture decision records in docs/decisions/ (see its README.md).
#
#   adr.sh new "<title>"                 next number, status Proposed
#   adr.sh supersede <NNNN> "<title>"    new ADR that supersedes ADR-NNNN
#   adr.sh index [--check]               regenerate the index in README.md,
#                                        or fail when it is out of date
set -euo pipefail
export LC_ALL=C

root=$(git rev-parse --show-toplevel)
cd "$root"
dir=docs/decisions
readme=$dir/README.md
template=$dir/template.md
start_marker='<!-- adr-index:start -->'
end_marker='<!-- adr-index:end -->'

die() {
  echo "$*" >&2
  exit 1
}

adr_files() {
  local f
  for f in "$dir"/[0-9][0-9][0-9][0-9]-*.md; do
    [[ -f $f ]] && echo "$f"
  done
  return 0
}

next_number() {
  local f n max=0
  while IFS= read -r f; do
    [[ -n $f ]] || continue
    n=$(basename "$f")
    n=$((10#${n%%-*}))
    [[ $n -gt $max ]] && max=$n
  done < <(adr_files)
  printf '%04d' $((max + 1))
}

slug() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' |
    sed 's/[^a-z0-9][^a-z0-9]*/-/g; s/^-//' | cut -c1-60 | sed 's/-$//'
}

title_of() {
  sed -n 's/^# ADR-[0-9]*: //p' "$1" | head -n 1
}

status_of() {
  sed -n 's/^- Status: //p' "$1" | head -n 1
}

# Writes a new ADR from the template. Prints its path.
create() {
  local title=$1 supersedes=$2 number s path
  [[ -n $title ]] || die "Give a title: adr.sh new \"Use a message queue\""
  [[ -f $template ]] || die "$template is missing."
  number=$(next_number)
  s=$(slug "$title")
  [[ -n $s ]] || die "The title needs letters or digits."
  path=$dir/$number-$s.md
  ADR_NUMBER=$number ADR_TITLE=$title ADR_DATE=$(date +%Y-%m-%d) ADR_SUPERSEDES=$supersedes \
    awk '
      /^# ADR-/ && !t { print "# ADR-" ENVIRON["ADR_NUMBER"] ": " ENVIRON["ADR_TITLE"]; t = 1; next }
      /^- Status:/ { print "- Status: Proposed"; next }
      /^- Date:/ { print "- Date: " ENVIRON["ADR_DATE"]; next }
      /^- Supersedes:/ { print "- Supersedes: " ENVIRON["ADR_SUPERSEDES"]; next }
      { print }
    ' "$template" >"$path"
  echo "$path"
}

render_index() {
  local f name
  echo "| ADR | Title | Status |"
  echo "| --- | --- | --- |"
  while IFS= read -r f; do
    [[ -n $f ]] || continue
    name=$(basename "$f")
    printf '| [%s](%s) | %s | %s |\n' "${name%%-*}" "$name" \
      "$(title_of "$f" | sed 's/|/\\|/g')" "$(status_of "$f")"
  done < <(adr_files)
}

render_readme() {
  awk -v s="$start_marker" '{ print } $0 == s { exit }' "$readme"
  echo
  render_index
  echo
  awk -v e="$end_marker" '$0 == e { on = 1 } on { print }' "$readme"
}

index() {
  [[ -f $readme ]] || die "$readme is missing."
  if ! grep -qxF "$start_marker" "$readme" || ! grep -qxF "$end_marker" "$readme"; then
    die "$readme needs the lines $start_marker and $end_marker."
  fi
  if [[ ${1:-} == --check ]]; then
    if ! diff -q <(render_readme) "$readme" >/dev/null 2>&1; then
      echo "The ADR index in $readme is out of date. Run: just adr index" >&2
      exit 1
    fi
    echo "  $readme index is current"
    return 0
  fi
  render_readme >"$readme.tmp"
  mv "$readme.tmp" "$readme"
}

new() {
  local path
  path=$(create "$*" none)
  index
  echo "Created $path (Proposed). A human accepts it, in a pull request."
}

supersede() {
  local old=${1:-} old_file old_number path new_number
  shift || true
  [[ $old =~ ^[0-9]+$ ]] || die "Usage: adr.sh supersede <NNNN> \"<title>\""
  old_number=$(printf '%04d' $((10#$old)))
  old_file=$(adr_files | grep "/$old_number-" | head -n 1 || true)
  [[ -n $old_file ]] || die "ADR-$old_number does not exist."
  path=$(create "$*" "ADR-$old_number")
  new_number=$(basename "$path")
  new_number=${new_number%%-*}
  awk -v s="- Status: Superseded by ADR-$new_number" \
    '/^- Status:/ && !d { print s; d = 1; next } { print }' "$old_file" >"$old_file.tmp"
  mv "$old_file.tmp" "$old_file"
  index
  echo "Created $path (Proposed), superseding ADR-$old_number."
  echo "Superseding is Ask work: open a pull request. If it is rejected, drop both changes."
}

case ${1:-} in
  new)
    shift
    new "$@"
    ;;
  supersede)
    shift
    supersede "$@"
    ;;
  index)
    shift
    index "$@"
    ;;
  *)
    sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'
    exit 2
    ;;
esac
