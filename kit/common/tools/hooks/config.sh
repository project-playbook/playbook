# shellcheck shell=bash disable=SC2034
# Settings for tools/hooks/guard.sh. This file belongs to the project: edit
# it freely. Environment variables with the same names override these values.

# Branches nobody commits or merges on directly. HOOKS_ALLOW_PROTECTED=1
# lets a person override this for one command; agents must not.
# TODO(kit): list your protected branches (small repos: "main").
PROTECTED_BRANCHES="main master develop"

# Branch where finished feature work collects for review (Show work).
# Set to "" when the project merges features straight into its main branch.
INTEGRATION_BRANCH="next"

# 1: a merge into INTEGRATION_BRANCH needs a changed docs/work/*/work.md
# naming the merged branch in its "- Branch:" line.
REQUIRE_WORK_FILE=1

# Staged files larger than this many bytes are rejected.
LARGE_FILE_LIMIT=1048576

# 1: pre-push runs `just check` when the push carries new commits.
RUN_CHECK_ON_PUSH=1

# Multi-repo workspaces only (tools/hooks/pins.sh): components whose pin may
# be any commit already on their origin's develop, main, or master branch,
# instead of a tagged release. Space-separated submodule paths.
UNTAGGED_PIN_OK=""
