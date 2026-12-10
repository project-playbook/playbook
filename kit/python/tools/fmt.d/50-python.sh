#!/usr/bin/env bash
# Python formatting: ruff format, then ruff's safe auto-fixes.
# Exit codes: 0 done, 1 fail, 3 skipped (uv not installed).
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): keep in sync with PYTHON_DIR in tools/check.d/50-python.sh.
PYTHON_DIR=${PYTHON_DIR:-.}

if ! command -v uv >/dev/null 2>&1; then
  echo "python: skipped (uv not found)"
  exit 3
fi
cd "$PYTHON_DIR" || exit 1

if uv run ruff format . && uv run ruff check --fix .; then
  echo "python: formatted"
  exit 0
fi
echo "python: FAIL (ruff could not fix everything)"
exit 1
