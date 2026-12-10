#!/usr/bin/env bash
# Swift package checks: swift-format lint, build, test.
# Exit codes: 0 pass, 1 fail, 3 skipped (no Swift toolchain).
# Prints one summary line. Output of a failing step goes to stderr.
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): set SWIFT_DIR if Package.swift is not at the repository root
# (for example SWIFT_DIR=app), then delete this marker.
SWIFT_DIR=${SWIFT_DIR:-.}
# Set SWIFT_TEST=0 on hosts that can build but not run the tests, for
# example Linux when tests import Apple-only frameworks.
SWIFT_TEST=${SWIFT_TEST:-1}

if ! command -v swift >/dev/null 2>&1; then
  echo "swift: skipped (swift not found; see https://www.swift.org/install/)"
  exit 3
fi
if [ ! -f "$SWIFT_DIR/Package.swift" ]; then
  echo "swift: FAIL (no Package.swift in $SWIFT_DIR; set SWIFT_DIR)"
  exit 1
fi
cd "$SWIFT_DIR" || exit 1

# Swift 6 toolchains bundle swift-format as `swift format`.
format_cmd=""
if swift format --version >/dev/null 2>&1; then
  format_cmd="swift format"
elif command -v swift-format >/dev/null 2>&1; then
  format_cmd="swift-format"
fi

# Lint sources, not the .build directory.
format_paths() {
  for p in Package.swift Sources Tests Plugins; do
    if [ -e "$p" ]; then echo "$p"; fi
  done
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
    printf '%s\n--- swift: %s failed (output above)\n' "$out" "$name" >&2
  fi
}

if [ -n "$format_cmd" ]; then
  # shellcheck disable=SC2046,SC2086 # word splitting is intended here.
  step "format" $format_cmd lint --strict --recursive $(format_paths)
else
  skipped="$skipped format"
fi
step "build" swift build --build-tests
if [ "$SWIFT_TEST" = "1" ]; then
  step "test" swift test --skip-build
else
  skipped="$skipped test"
fi

note=""
if [ -n "$skipped" ]; then note="; skipped:$skipped"; fi
if [ -n "$failed" ]; then
  echo "swift: FAIL (${failed# })$note"
  exit 1
fi
echo "swift: ok (${passed# })$note"
exit 0
