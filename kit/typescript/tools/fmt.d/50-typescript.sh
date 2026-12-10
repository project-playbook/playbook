#!/usr/bin/env bash
# TypeScript formatting: Biome format, safe lint fixes and import sorting.
# Exit codes: 0 done, 1 fail, 3 skipped (node or Biome not installed).
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): keep in sync with TS_DIR in tools/check.d/50-typescript.sh.
TS_DIR=${TS_DIR:-.}

if ! command -v node >/dev/null 2>&1; then
  echo "typescript: skipped (node not found)"
  exit 3
fi
cd "$TS_DIR" || exit 1
if [ ! -x node_modules/.bin/biome ]; then
  echo "typescript: skipped (Biome not installed; run npm ci)"
  exit 3
fi

# `biome check --write` formats, applies safe fixes and organizes imports.
if node_modules/.bin/biome check --write .; then
  echo "typescript: formatted"
  exit 0
fi
echo "typescript: FAIL (biome could not fix everything)"
exit 1
