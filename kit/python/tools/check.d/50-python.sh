#!/usr/bin/env bash
# Python checks: ruff format, ruff lint, mypy, pytest (all through uv).
# Exit codes: 0 pass, 1 fail, 3 skipped (uv not installed).
# Prints one summary line. Output of a failing step goes to stderr.
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): set PYTHON_DIR if the Python project is not at the repository
# root (for example PYTHON_DIR=engine), then delete this marker.
PYTHON_DIR=${PYTHON_DIR:-.}

if ! command -v uv >/dev/null 2>&1; then
  echo "python: skipped (uv not found; see https://docs.astral.sh/uv/)"
  exit 3
fi
if [ ! -f "$PYTHON_DIR/pyproject.toml" ]; then
  echo "python: FAIL (no pyproject.toml in $PYTHON_DIR; set PYTHON_DIR)"
  exit 1
fi
cd "$PYTHON_DIR" || exit 1

# --locked fails when uv.lock is out of date with pyproject.toml.
# shellcheck disable=SC2329 # called through step.
uv_run() {
  if [ -f uv.lock ]; then
    uv run --locked "$@"
  else
    uv run "$@"
  fi
}

mypy_targets() {
  if [ -d src ]; then echo src; else echo .; fi
}

# shellcheck disable=SC2329 # called through step.
run_pytest() {
  uv_run pytest -q
  rc=$?
  # Exit code 5 means "no tests collected"; a new project has none yet.
  if [ "$rc" -eq 5 ]; then return 0; fi
  return "$rc"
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
    printf '%s\n--- python: %s failed (output above)\n' "$out" "$name" >&2
  fi
}

step "ruff-format" uv_run ruff format --check .
step "ruff-check" uv_run ruff check .
# shellcheck disable=SC2046 # mypy_targets prints one word.
step "mypy" uv_run mypy $(mypy_targets)
step "pytest" run_pytest

if [ -n "$failed" ]; then
  echo "python: FAIL (${failed# })"
  exit 1
fi
echo "python: ok (${passed# })"
exit 0
