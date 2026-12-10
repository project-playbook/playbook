#!/usr/bin/env bash
# Flutter formatting: dart format, then dart fix for analyzer quick fixes.
# Exit codes: 0 done, 1 fail, 3 skipped (flutter not installed).
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): keep in sync with FLUTTER_DIR in tools/check.d/50-flutter.sh.
FLUTTER_DIR=${FLUTTER_DIR:-.}

if ! command -v flutter >/dev/null 2>&1; then
  echo "flutter: skipped (flutter not found)"
  exit 3
fi
cd "$FLUTTER_DIR" || exit 1

dart_cmd=$(dirname "$(command -v flutter)")/dart
if [ ! -x "$dart_cmd" ]; then dart_cmd=dart; fi

dirs=""
for d in lib test bin integration_test; do
  if [ -d "$d" ]; then dirs="$dirs $d"; fi
done

# shellcheck disable=SC2086 # word splitting is intended here.
if "$dart_cmd" fix --apply && "$dart_cmd" format $dirs; then
  echo "flutter: formatted"
  exit 0
fi
echo "flutter: FAIL (dart fix or dart format)"
exit 1
