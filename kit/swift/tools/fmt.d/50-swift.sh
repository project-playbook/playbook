#!/usr/bin/env bash
# Swift formatting: swift-format in place, using .swift-format.
# Exit codes: 0 done, 1 fail, 3 skipped (no Swift toolchain or swift-format).
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): keep in sync with SWIFT_DIR in tools/check.d/50-swift.sh.
SWIFT_DIR=${SWIFT_DIR:-.}

if ! command -v swift >/dev/null 2>&1; then
  echo "swift: skipped (swift not found)"
  exit 3
fi
cd "$SWIFT_DIR" || exit 1

if swift format --version >/dev/null 2>&1; then
  format_cmd="swift format"
elif command -v swift-format >/dev/null 2>&1; then
  format_cmd="swift-format"
else
  echo "swift: skipped (swift-format not found)"
  exit 3
fi

paths=""
for p in Package.swift Sources Tests Plugins; do
  if [ -e "$p" ]; then paths="$paths $p"; fi
done

# shellcheck disable=SC2086 # word splitting is intended here.
if $format_cmd format --in-place --recursive $paths; then
  echo "swift: formatted"
  exit 0
fi
echo "swift: FAIL (swift-format)"
exit 1
