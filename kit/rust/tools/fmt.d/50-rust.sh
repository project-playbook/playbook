#!/usr/bin/env bash
# Rust formatting: cargo fmt for the whole workspace.
# Exit codes: 0 done, 1 fail, 3 skipped (cargo not installed).
set -u

cd "$(dirname "$0")/../.." || exit 1

# TODO(kit): keep in sync with RUST_DIR in tools/check.d/50-rust.sh.
RUST_DIR=${RUST_DIR:-.}

if ! command -v cargo >/dev/null 2>&1; then
  echo "rust: skipped (cargo not found)"
  exit 3
fi
cd "$RUST_DIR" || exit 1

if cargo fmt --all; then
  echo "rust: formatted"
  exit 0
fi
echo "rust: FAIL (cargo fmt)"
exit 1
