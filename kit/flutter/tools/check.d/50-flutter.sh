#!/usr/bin/env bash
# Flutter checks: dart format, flutter analyze, flutter test.
# Exit codes: 0 pass, 1 fail, 3 skipped (flutter not installed).
# Prints one summary line. Output of a failing step goes to stderr.
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): set FLUTTER_DIR if pubspec.yaml is not at the repository root
# (for example FLUTTER_DIR=app), then delete this marker.
FLUTTER_DIR=${FLUTTER_DIR:-.}

if ! command -v flutter >/dev/null 2>&1; then
  echo "flutter: skipped (flutter not found; see https://docs.flutter.dev/get-started/install)"
  exit 3
fi
if [ ! -f "$FLUTTER_DIR/pubspec.yaml" ]; then
  echo "flutter: FAIL (no pubspec.yaml in $FLUTTER_DIR; set FLUTTER_DIR)"
  exit 1
fi
cd "$FLUTTER_DIR" || exit 1

# The Flutter SDK bundles Dart; prefer the one next to flutter.
dart_cmd=$(dirname "$(command -v flutter)")/dart
if [ ! -x "$dart_cmd" ]; then dart_cmd=dart; fi

# Format only Dart source folders, not build output.
dart_dirs() {
  for d in lib test bin integration_test; do
    if [ -d "$d" ]; then echo "$d"; fi
  done
}

# shellcheck disable=SC2329 # called through step.
run_tests() {
  if [ -d test ]; then flutter test; else return 0; fi
}

passed=""
failed=""
step() {
  name=$1
  shift
  if out=$("$@" 2>&1); then
    passed="$passed $name"
  else
    failed="$failed $name"
    printf '%s\n--- flutter: %s failed (output above)\n' "$out" "$name" >&2
  fi
}

step "pub-get" flutter pub get
# shellcheck disable=SC2046 # dart_dirs prints plain folder names.
step "format" "$dart_cmd" format --output=none --set-exit-if-changed $(dart_dirs)
step "analyze" flutter analyze
step "test" run_tests

if [ -n "$failed" ]; then
  echo "flutter: FAIL (${failed# })"
  exit 1
fi
echo "flutter: ok (${passed# })"
exit 0
