#!/usr/bin/env bash
# C++ formatting: clang-format in place on tracked and new C/C++ files.
# Exit codes: 0 done, 1 fail, 3 skipped (clang-format not installed).
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): keep in sync with CPP_DIR in tools/check.d/50-cpp.sh.
CPP_DIR=${CPP_DIR:-.}

if ! command -v clang-format >/dev/null 2>&1; then
  echo "cpp: skipped (clang-format not found)"
  exit 3
fi
cd "$CPP_DIR" || exit 1

list_sources() {
  git ls-files -z --cached --others --exclude-standard -- \
    '*.c' '*.cc' '*.cpp' '*.cxx' '*.h' '*.hh' '*.hpp' '*.hxx' '*.ipp' \
    ':(exclude)build/'
}

if [ -z "$(list_sources | tr -d '\0')" ]; then
  echo "cpp: nothing to format"
  exit 0
fi
if list_sources | xargs -0 clang-format -i; then
  echo "cpp: formatted"
  exit 0
fi
echo "cpp: FAIL (clang-format)"
exit 1
