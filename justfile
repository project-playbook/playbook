# Project Playbook's own commands. Run `just` to list them.
set shell := ["bash", "-euo", "pipefail", "-c"]
set positional-arguments := true

# List the commands.
default:
    @just --list

# Install the git hooks.
setup:
    @command -v lefthook >/dev/null || { echo "Install lefthook first: https://lefthook.dev"; exit 1; }
    lefthook install
    @echo "Ready. Run the checks with: just check"

# Run every check: shellcheck, kit tests, private terms, links, modes.
check:
    bash tools/check.sh

# Run the kit script tests only.
test:
    bash tests/run.sh

# Scaffold a sample project for one stack, add the kit, and check it.
sample stack outdir:
    bash tools/sample.sh "$1" "$2"
