#!/usr/bin/env bash
# TypeScript checks: Biome (format + lint), tsc type check, Vitest.
# Exit codes: 0 pass, 1 fail, 3 skipped (node not installed).
# Tools run from node_modules/.bin, so the versions pinned in package.json
# are the versions that run. Prints one summary line. Output of a failing
# step goes to stderr.
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): set TS_DIR if package.json is not at the repository root (for
# example TS_DIR=web), then delete this marker.
TS_DIR=${TS_DIR:-.}

if ! command -v node >/dev/null 2>&1; then
  echo "typescript: skipped (node not found; see https://nodejs.org)"
  exit 3
fi
if [ ! -f "$TS_DIR/package.json" ]; then
  echo "typescript: FAIL (no package.json in $TS_DIR; set TS_DIR)"
  exit 1
fi
cd "$TS_DIR" || exit 1
if [ ! -d node_modules ]; then
  echo "typescript: FAIL (node_modules missing; run npm ci or pnpm install)"
  exit 1
fi

bin=node_modules/.bin

# shellcheck disable=SC2329 # called through step.
run_tsc() {
  # Solution-style configs (with "references") need build mode.
  if grep -q '"references"' tsconfig.json; then
    "$bin/tsc" -b
  else
    "$bin/tsc" --noEmit
  fi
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
    printf '%s\n--- typescript: %s failed (output above)\n' "$out" "$name" >&2
  fi
}

if [ -x "$bin/biome" ]; then
  step "biome" "$bin/biome" ci .
else
  failed="$failed biome"
  echo "--- typescript: @biomejs/biome is not installed (see profiles/typescript.md)" >&2
fi
if [ -f tsconfig.json ] && [ -x "$bin/tsc" ]; then
  step "tsc" run_tsc
else
  skipped="$skipped tsc"
fi
if [ -x "$bin/vitest" ]; then
  step "vitest" "$bin/vitest" run --passWithNoTests
else
  skipped="$skipped vitest"
fi

note=""
if [ -n "$skipped" ]; then note="; skipped:$skipped (not installed)"; fi
if [ -n "$failed" ]; then
  echo "typescript: FAIL (${failed# })$note"
  exit 1
fi
echo "typescript: ok (${passed# })$note"
exit 0
