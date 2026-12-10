#!/usr/bin/env bash
# Rust checks: rustfmt, clippy (warnings are errors), tests, and cargo-deny
# when deny.toml exists. Exit codes: 0 pass, 1 fail, 3 skipped (no cargo).
# Prints one summary line. Output of a failing step goes to stderr.
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): set RUST_DIR if the Cargo project or workspace is not at the
# repository root (for example RUST_DIR=render-core), then delete this marker.
RUST_DIR=${RUST_DIR:-.}

if ! command -v cargo >/dev/null 2>&1; then
  echo "rust: skipped (cargo not found; see https://rustup.rs)"
  exit 3
fi
if [ ! -f "$RUST_DIR/Cargo.toml" ]; then
  echo "rust: FAIL (no Cargo.toml in $RUST_DIR; set RUST_DIR)"
  exit 1
fi
cd "$RUST_DIR" || exit 1

# --locked fails when Cargo.lock is out of date. Only use it once a lock
# file exists (a brand-new library has none until the first build).
# shellcheck disable=SC2329 # called through step.
cargo_locked() {
  sub=$1
  shift
  if [ -f Cargo.lock ]; then
    cargo "$sub" --locked "$@"
  else
    cargo "$sub" "$@"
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
    printf '%s\n--- rust: %s failed (output above)\n' "$out" "$name" >&2
  fi
}

step "fmt" cargo fmt --all --check
step "clippy" cargo_locked clippy --workspace --all-targets -- -D warnings
step "test" cargo_locked test --workspace
if [ -f deny.toml ]; then
  if cargo deny --version >/dev/null 2>&1; then
    step "deny" cargo deny check
  else
    skipped="$skipped deny"
  fi
fi

note=""
if [ -n "$skipped" ]; then note="; skipped:$skipped (cargo-deny not installed)"; fi
if [ -n "$failed" ]; then
  echo "rust: FAIL (${failed# })$note"
  exit 1
fi
echo "rust: ok (${passed# })$note"
exit 0
