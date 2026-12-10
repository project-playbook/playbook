# shellcheck shell=bash disable=SC2034
# Hook settings for the playbook itself: feature branches, pull requests to
# main, no integration branch, no work files.
PROTECTED_BRANCHES="main"
INTEGRATION_BRANCH=""
REQUIRE_WORK_FILE=0
LARGE_FILE_LIMIT=1048576
RUN_CHECK_ON_PUSH=1
