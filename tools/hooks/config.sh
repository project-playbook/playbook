# shellcheck shell=bash disable=SC2034
# Hook settings for the playbook itself: feature branches merge into next;
# the maintainer moves next into develop and develop into master. No work files.
PROTECTED_BRANCHES="master develop"
INTEGRATION_BRANCH="next"
REQUIRE_WORK_FILE=0
LARGE_FILE_LIMIT=1048576
RUN_CHECK_ON_PUSH=1
