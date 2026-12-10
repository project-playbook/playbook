#!/usr/bin/env bash
# Kit files copied from Project Playbook, and their updates (kit/README.md in
# the playbook explains the model).
#
#   kit.sh status                 version, layers, files changed since copied
#   kit.sh add <layer>... [--from <playbook-checkout>] [--version vX.Y.Z] [--force]
#                                 copy kit/<layer>/** into this project
#   kit.sh update [--to vX.Y.Z] [--force]
#                                 move to another playbook version: replace
#                                 unchanged files, 3-way merge adapted ones
#   kit.sh stale                  at most once a day, say when a newer kit
#                                 exists; silent when offline
#
# .kit.toml records the playbook version and a sha256 of each file as copied,
# so an update can tell files you left alone from files you adapted.
# PLAYBOOK_SOURCE (a URL or a local path) overrides the recorded source.
set -euo pipefail
export LC_ALL=C

default_source=https://github.com/project-playbook/playbook
script_dir=$(cd "$(dirname "$0")" && pwd)
root=$(git rev-parse --show-toplevel)
cd "$root"
gitdir=$(cd "$(git rev-parse --git-common-dir)" && pwd)
manifest=.kit.toml
tab=$(printf '\t')
work=

die() {
  echo "kit: $*" >&2
  exit 1
}

usage() {
  sed -n '5,12p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
}

# shellcheck disable=SC2329 # run by the EXIT trap
cleanup() {
  if [[ -n $work ]]; then
    rm -rf "$work"
  fi
  return 0
}

make_work_dir() {
  work=$(mktemp -d "$gitdir/kit-tmp.XXXXXX")
  trap cleanup EXIT
}

if command -v sha256sum >/dev/null 2>&1; then
  hash_file() { sha256sum "$1" | awk '{print $1}'; }
else
  hash_file() { shasum -a 256 "$1" | awk '{print $1}'; }
fi

is_semver() {
  [[ $1 =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
}

semver_sort() {
  sed 's/^v//' | sort -t. -k1,1n -k2,2n -k3,3n | sed 's/^/v/'
}

# True when version $1 is newer than $2.
version_gt() {
  [[ $1 != "$2" ]] && [[ $(printf '%s\n%s\n' "$1" "$2" | semver_sort | tail -n 1) == "$1" ]]
}

quiet_git() {
  GIT_TERMINAL_PROMPT=0 git -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=10 "$@"
}

# Absolute path for a local directory source; URLs pass through.
resolve_source() {
  if [[ -d $1 ]]; then
    (cd "$1" && pwd)
  else
    echo "$1"
  fi
}

latest_tag() {
  quiet_git ls-remote --tags --refs "$1" 'v*' 2>/dev/null |
    sed -n 's|.*refs/tags/||p' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | semver_sort | tail -n 1
}

# Shallow fetch of one tag or commit of the playbook into a new directory.
fetch_tree() {
  local src=$1 ref=$2 dest=$3
  git -c init.defaultBranch=kit init -q "$dest"
  if ! quiet_git -C "$dest" fetch -q --depth 1 "$src" "refs/tags/$ref" 2>/dev/null &&
    ! quiet_git -C "$dest" fetch -q --depth 1 "$src" "$ref" 2>/dev/null; then
    return 1
  fi
  git -C "$dest" -c advice.detachedHead=false checkout -q FETCH_HEAD
}

# Lists the files of kit/<layer> in a playbook tree, relative to the layer.
layer_files() {
  local src=$1 layer=$2 f
  (
    cd "$src/kit/$layer" || exit 1
    if [[ $(git rev-parse --show-toplevel 2>/dev/null) == "$(cd "$src" && pwd -P)" ]]; then
      git ls-files --cached --others --exclude-standard -- . | while IFS= read -r f; do
        [[ -f $f ]] && echo "$f"
      done
    else
      find . -type f ! -name .DS_Store | sed 's|^\./||'
    fi
  ) | sort -u
}

# Manifest access. Entries are kept in files of "path<TAB>hash" lines.
toml_value() {
  sed -n "s/^$1 = \"\(.*\)\"\$/\1/p" "$manifest" | head -n 1
}

toml_layers() {
  sed -n 's/^layers = \[\(.*\)\]$/\1/p' "$manifest" | tr -d '" ' | tr ',' ' '
}

toml_files() {
  sed -n '/^\[files\]$/,$p' "$manifest" |
    sed -n "s/^\"\(.*\)\" = \"sha256:\([0-9a-f]*\)\"\$/\1$tab\2/p"
}

lookup() {
  P=$1 awk -F "$tab" '$1 == ENVIRON["P"] { print $2; exit }' "$2"
}

set_entry() {
  local list=$1 path=$2 hash=$3
  P=$path awk -F "$tab" '$1 != ENVIRON["P"]' "$list" >"$list.tmp"
  printf '%s\t%s\n' "$path" "$hash" >>"$list.tmp"
  mv "$list.tmp" "$list"
}

write_manifest() {
  local source=$1 version=$2 layers=$3 list=$4 l joined="" path hash
  for l in $layers; do
    joined="$joined${joined:+, }\"$l\""
  done
  {
    echo "# Managed by tools/kit.sh. Records what was copied from Project Playbook."
    echo "source = \"$source\""
    echo "version = \"$version\""
    echo "layers = [$joined]"
    echo
    echo "[files]"
    sort "$list" | while IFS="$tab" read -r path hash; do
      printf '"%s" = "sha256:%s"\n' "$path" "$hash"
    done
  } >"$manifest.tmp"
  mv "$manifest.tmp" "$manifest"
}

add_unique() {
  local list=$1 item=$2 x
  for x in $list; do
    [[ $x == "$item" ]] && { echo "$list"; return; }
  done
  echo "$list${list:+ }$item"
}

# Copies through a temporary file so a running script is never rewritten in place.
install_file() {
  mkdir -p "$(dirname "$2")"
  cp -p "$1" "$2.kit-tmp"
  mv "$2.kit-tmp" "$2"
}

# Where `add` copies from; fetched trees go under $work. Prints "<dir><TAB><version><TAB><source>".
add_source() {
  local from=$1 version=$2 src tag url
  if [[ -z $from && -z ${PLAYBOOK_SOURCE:-} ]]; then
    case $script_dir in
      */kit/common/tools) [[ -d $script_dir/../../../kit/common ]] && from=$(cd "$script_dir/../../.." && pwd) ;;
    esac
  fi
  if [[ -n $from ]]; then
    [[ -d $from/kit ]] || die "$from is not a playbook checkout (no kit/ directory)."
    from=$(cd "$from" && pwd)
    url=$(git -C "$from" remote get-url origin 2>/dev/null || true)
    [[ $url == *://* || $url == *@*:* ]] || url=$default_source
    if [[ -n $version ]]; then
      fetch_tree "$from" "$version" "$work/src" || die "Cannot find $version in $from."
      printf '%s\t%s\t%s\n' "$work/src" "$version" "$url"
      return
    fi
    if git -C "$from" rev-parse --git-dir >/dev/null 2>&1; then
      tag=$(git -C "$from" describe --tags --exact-match --match 'v*' HEAD 2>/dev/null || true)
      [[ -n $tag ]] || tag=$(git -C "$from" rev-parse HEAD 2>/dev/null || echo unknown)
      if [[ -n $(git -C "$from" status --porcelain -- kit 2>/dev/null) ]]; then
        echo "! $from has uncommitted kit changes; recorded hashes follow the copied files." >&2
      fi
    else
      tag=unknown
    fi
    printf '%s\t%s\t%s\n' "$from" "$tag" "$url"
    return
  fi
  src=$(resolve_source "${PLAYBOOK_SOURCE:-$default_source}")
  if [[ -z $version ]]; then
    version=$(latest_tag "$src") || true
    [[ -n $version ]] || die "Cannot list playbook versions at $src."
  fi
  fetch_tree "$src" "$version" "$work/src" || die "Cannot fetch $version from $src."
  url=$default_source
  [[ $src == *://* || $src == *@*:* ]] && url=$src
  printf '%s\t%s\t%s\n' "$work/src" "$version" "$url"
}

cmd_add() {
  local layers="" from="" version="" force=0 info src source old_version old_layers
  local layer rel list skipped=0 copied=0
  while [[ $# -gt 0 ]]; do
    case $1 in
      --from) from=${2:?--from needs a path}; shift ;;
      --version) version=${2:?--version needs a tag}; shift ;;
      --force) force=1 ;;
      -*) usage ;;
      *) layers=$(add_unique "$layers" "$1") ;;
    esac
    shift
  done
  [[ -n $layers ]] || usage
  make_work_dir
  info=$(add_source "$from" "$version")
  src=${info%%"$tab"*}
  info=${info#*"$tab"}
  version=${info%%"$tab"*}
  source=${info#*"$tab"}

  for layer in $layers; do
    [[ -d $src/kit/$layer ]] || die "The playbook has no kit/$layer layer."
  done

  list=$work/files
  : >"$list"
  old_layers=""
  if [[ -f $manifest ]]; then
    old_version=$(toml_value version)
    if [[ $old_version != "$version" ]]; then
      die "This project has kit $old_version, not $version. Add layers at the same version (--version $old_version) or run update first."
    fi
    source=$(toml_value source)
    old_layers=$(toml_layers)
    toml_files >"$list"
  fi

  for layer in $layers; do
    while IFS= read -r rel; do
      [[ -n $rel ]] || continue
      if [[ -e $rel && $force != 1 ]]; then
        echo "skipped (exists): $rel"
        skipped=$((skipped + 1))
        continue
      fi
      install_file "$src/kit/$layer/$rel" "$rel"
      set_entry "$list" "$rel" "$(hash_file "$rel")"
      copied=$((copied + 1))
    done < <(layer_files "$src" "$layer")
    old_layers=$(add_unique "$old_layers" "$layer")
  done

  write_manifest "$source" "$version" "$old_layers" "$list"
  echo "Copied $copied file(s) from kit $version ($layers) and recorded them in $manifest."
  if [[ $skipped -gt 0 ]]; then
    echo "$skipped existing file(s) were kept and are not recorded. Compare them with the"
    echo "kit and merge by hand, or run again with --force to overwrite."
  fi
  echo "Next: resolve the TODO""(kit) markers, then run: just check"
}

cmd_status() {
  local path hash state unchanged=0 adapted=0 deleted=0 src latest version
  [[ -f $manifest ]] || die "No $manifest here; no kit files are recorded."
  version=$(toml_value version)
  echo "Playbook kit $version from $(toml_value source)"
  echo "Layers: $(toml_layers)"
  while IFS="$tab" read -r path hash; do
    [[ -n $path ]] || continue
    if [[ ! -e $path ]]; then
      state=deleted
      deleted=$((deleted + 1))
    elif [[ $(hash_file "$path") == "$hash" ]]; then
      unchanged=$((unchanged + 1))
      continue
    else
      state=adapted
      adapted=$((adapted + 1))
    fi
    printf '  %-8s %s\n' "$state" "$path"
  done < <(toml_files)
  echo "$unchanged unchanged, $adapted adapted, $deleted deleted."
  src=$(resolve_source "${PLAYBOOK_SOURCE:-$(toml_value source)}")
  latest=$(latest_tag "$src" || true)
  if [[ -z $latest ]]; then
    echo "Latest playbook version: unknown (source not reachable)."
  elif is_semver "$version" && version_gt "$latest" "$version"; then
    echo "Latest playbook version: $latest. Update when it suits: just kit update"
  else
    echo "Latest playbook version: $latest."
  fi
}

cmd_stale() {
  local stamp now last src latest version
  [[ -f $manifest ]] || return 0
  version=$(toml_value version)
  is_semver "$version" || return 0
  stamp=$gitdir/kit-last-check
  now=$(date +%s)
  last=$(cat "$stamp" 2>/dev/null || echo 0)
  [[ $last =~ ^[0-9]+$ ]] || last=0
  [[ $((now - last)) -ge 86400 ]] || return 0
  echo "$now" >"$stamp"
  src=$(resolve_source "${PLAYBOOK_SOURCE:-$(toml_value source)}")
  latest=$(latest_tag "$src" || true)
  [[ -n $latest ]] || return 0
  if version_gt "$latest" "$version"; then
    echo "! Project Playbook $latest is available; this project has kit $version. Update when it suits: just kit update"
  fi
  return 0
}

cmd_update() {
  local to="" force=0 version layers source src old_list new_list pairs
  local layer rel kit_file old_file recorded current new_hash rc
  local updated=0 merged=0 conflicts=0 added=0 kept=0 removed=0 have_old=1
  while [[ $# -gt 0 ]]; do
    case $1 in
      --to) to=${2:?--to needs a tag}; shift ;;
      --force) force=1 ;;
      *) usage ;;
    esac
    shift
  done
  [[ -f $manifest ]] || die "No $manifest here. Copy kit files first: kit.sh add common"
  version=$(toml_value version)
  layers=$(toml_layers)
  source=$(toml_value source)
  src=$(resolve_source "${PLAYBOOK_SOURCE:-$source}")
  if [[ -z $to ]]; then
    to=$(latest_tag "$src" || true)
    [[ -n $to ]] || die "Cannot list playbook versions at $src."
  fi
  if [[ $to == "$version" ]]; then
    echo "Already at kit $version."
    return 0
  fi
  if [[ $force != 1 && -n $(git status --porcelain --untracked-files=no) ]]; then
    die "Commit or stash your changes first, so the update is one reviewable diff (or use --force)."
  fi

  make_work_dir
  fetch_tree "$src" "$to" "$work/new" || die "Cannot fetch $to from $src."
  if ! fetch_tree "$src" "$version" "$work/old"; then
    echo "! Cannot fetch the recorded version $version; adapted files are kept, not merged." >&2
    have_old=0
  fi

  old_list=$work/old.list
  new_list=$work/new.list
  toml_files >"$old_list"
  : >"$new_list"
  # One line per kit file: layer<TAB>path; a later layer wins on duplicates.
  pairs=$work/pairs
  : >"$pairs"
  for layer in $layers; do
    if [[ ! -d $work/new/kit/$layer ]]; then
      echo "! kit $to has no $layer layer; its files are left as they are." >&2
      continue
    fi
    layer_files "$work/new" "$layer" | sed "s|^|$layer$tab|" >>"$pairs"
  done
  awk -F "$tab" '{ last[$2] = $1; order[NR] = $2 }
    END { for (i = 1; i <= NR; i++) { r = order[i]; if (!(r in seen)) { seen[r] = 1; print last[r] "\t" r } } }' \
    "$pairs" >"$pairs.u"

  while IFS="$tab" read -r layer rel; do
    [[ -n $rel ]] || continue
    kit_file=$work/new/kit/$layer/$rel
    new_hash=$(hash_file "$kit_file")
    recorded=$(lookup "$rel" "$old_list")
    if [[ -z $recorded ]]; then
      if [[ -e $rel ]]; then
        echo "kept (exists, not from the kit): $rel"
        kept=$((kept + 1))
      else
        install_file "$kit_file" "$rel"
        set_entry "$new_list" "$rel" "$new_hash"
        echo "added: $rel"
        added=$((added + 1))
      fi
      continue
    fi
    if [[ ! -e $rel ]]; then
      echo "kept deleted (removed in this project): $rel"
      kept=$((kept + 1))
      continue
    fi
    current=$(hash_file "$rel")
    if [[ $current == "$recorded" ]]; then
      if [[ $current != "$new_hash" ]]; then
        install_file "$kit_file" "$rel"
        echo "updated: $rel"
        updated=$((updated + 1))
      fi
      set_entry "$new_list" "$rel" "$new_hash"
      continue
    fi
    # The project adapted this file.
    if [[ $recorded == "$new_hash" ]]; then
      set_entry "$new_list" "$rel" "$new_hash"
      continue
    fi
    old_file=$work/old/kit/$layer/$rel
    if [[ $have_old != 1 ]]; then
      echo "adapted, merge by hand: $rel"
      set_entry "$new_list" "$rel" "$recorded"
      conflicts=$((conflicts + 1))
      continue
    fi
    if [[ ! -f $old_file ]]; then
      old_file=$work/empty
      : >"$old_file"
    fi
    rc=0
    git merge-file -L project -L old-kit -L new-kit "$rel" "$old_file" "$kit_file" || rc=$?
    set_entry "$new_list" "$rel" "$new_hash"
    if [[ $rc == 0 ]]; then
      echo "merged: $rel"
      merged=$((merged + 1))
    else
      echo "CONFLICT: $rel (resolve the conflict markers)"
      conflicts=$((conflicts + 1))
    fi
  done <"$pairs.u"

  while IFS="$tab" read -r rel _; do
    [[ -n $rel ]] || continue
    if ! R=$rel awk -F "$tab" '$2 == ENVIRON["R"] { f = 1 } END { exit !f }' "$pairs.u"; then
      if [[ -e $rel ]]; then
        echo "removed from the kit: $rel (still here; delete it if you do not use it)"
      fi
      removed=$((removed + 1))
    fi
  done <"$old_list"

  write_manifest "$source" "$to" "$layers" "$new_list"
  echo
  echo "Kit $version -> $to: $updated updated, $merged merged, $added added, $kept kept, $removed removed from kit, $conflicts to resolve."
  echo "Next: review with git diff, resolve any conflicts, then run: just check"
  [[ $conflicts == 0 ]]
}

main() {
  case ${1:-} in
    status) cmd_status ;;
    add)
      shift
      cmd_add "$@"
      ;;
    update)
      shift
      cmd_update "$@"
      ;;
    stale) cmd_stale ;;
    *) usage ;;
  esac
}

# Everything above is only definitions, so replacing this file during an
# update cannot change what the running script does.
main "$@"; exit $?
