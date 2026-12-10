#!/usr/bin/env bash
# C++ checks: clang-format, CMake configure + build + CTest through the "dev"
# workflow preset, then clang-tidy on the compile database.
# Exit codes: 0 pass, 1 fail, 3 skipped (cmake or ninja missing).
# clang-format and clang-tidy are reported as skipped parts when missing.
# Prints one summary line. Output of a failing step goes to stderr.
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): set CPP_DIR if CMakeLists.txt and CMakePresets.json are not at
# the repository root (for example CPP_DIR=engine), then delete this marker.
CPP_DIR=${CPP_DIR:-.}
# Set CPP_CLANG_TIDY=0 to skip clang-tidy (for example on a host whose
# clang-tidy cannot read the compiler's system headers).
CPP_CLANG_TIDY=${CPP_CLANG_TIDY:-1}
CPP_PRESET=${CPP_PRESET:-dev}

for tool in cmake ninja; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "cpp: skipped ($tool not found)"
    exit 3
  fi
done
if [ ! -f "$CPP_DIR/CMakeLists.txt" ] || [ ! -f "$CPP_DIR/CMakePresets.json" ]; then
  echo "cpp: FAIL (CMakeLists.txt or CMakePresets.json missing in $CPP_DIR; set CPP_DIR)"
  exit 1
fi
cd "$CPP_DIR" || exit 1

# Tracked and new (not ignored) C/C++ files, NUL-separated. build/ is
# excluded because CMake writes its own probe sources there.
list_files() {
  git ls-files -z --cached --others --exclude-standard -- "$@" ':(exclude)build/'
}
list_sources() {
  list_files '*.c' '*.cc' '*.cpp' '*.cxx' '*.h' '*.hh' '*.hpp' '*.hxx' '*.ipp'
}
list_units() {
  list_files '*.c' '*.cc' '*.cpp' '*.cxx'
}

# shellcheck disable=SC2329 # called through step.
run_format() {
  list_sources | xargs -0 clang-format --dry-run --Werror
}
# shellcheck disable=SC2329 # called through step.
run_tidy() {
  list_units | xargs -0 clang-tidy -p "build/$CPP_PRESET" --quiet
}

passed=""
failed=""
skipped=""
step() {
  name=$1
  shift
  if out=$("$@" 2>&1); then
    passed="$passed $name"
  else
    failed="$failed $name"
    printf '%s\n--- cpp: %s failed (output above)\n' "$out" "$name" >&2
  fi
}

has_sources=0
if [ -n "$(list_sources | tr -d '\0')" ]; then has_sources=1; fi
has_units=0
if [ -n "$(list_units | tr -d '\0')" ]; then has_units=1; fi

if [ "$has_sources" = "1" ] && command -v clang-format >/dev/null 2>&1; then
  step "clang-format" run_format
else
  skipped="$skipped clang-format"
fi
step "build+ctest" cmake --workflow --preset "$CPP_PRESET"
case "$failed" in
  *build*) ;;
  *)
    if [ "$CPP_CLANG_TIDY" = "1" ] && [ "$has_units" = "1" ] &&
      command -v clang-tidy >/dev/null 2>&1; then
      step "clang-tidy" run_tidy
    else
      skipped="$skipped clang-tidy"
    fi
    ;;
esac

note=""
if [ -n "$skipped" ]; then note="; skipped:$skipped"; fi
if [ -n "$failed" ]; then
  echo "cpp: FAIL (${failed# })$note"
  exit 1
fi
echo "cpp: ok (${passed# })$note"
exit 0
