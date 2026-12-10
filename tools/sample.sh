#!/usr/bin/env bash
# Generate a sample project for one stack and check it.
#
#   tools/sample.sh <stack> <outdir>
#
# Steps: run the stack's official scaffolder in <outdir> (the same commands as
# profiles/<stack>.md), `git init`, copy the kit with
# `kit.sh add common <stack>`, run the kit's formatter once, stage everything,
# then run the kit's check (tools/check.sh). TODO(kit) markers are left
# unresolved on purpose: the sample shows what a project gets on day one.
#
# Exit codes: 0 check passed (skipped parts are fine), 1 check or a step
# failed, 2 usage error, 3 the stack's toolchain is missing on this host.
set -u

usage() {
  echo "usage: $0 <python|rust|swift|cpp|flutter|typescript> <outdir>" >&2
  exit 2
}

[ $# -eq 2 ] || usage
stack=$1
outdir=$2

root=$(cd "$(dirname "$0")/.." && pwd -P) || exit 1

# Tool versions the profiles tell projects to install. Renovate bumps them.
# renovate: datasource=pypi depName=ruff
RUFF_VERSION=0.17.6
# renovate: datasource=pypi depName=mypy
MYPY_VERSION=2.4.1
# renovate: datasource=pypi depName=pytest
PYTEST_VERSION=9.2.0
# renovate: datasource=npm depName=@biomejs/biome
BIOME_VERSION=2.6.10
# renovate: datasource=npm depName=vitest
VITEST_VERSION=5.1.2

need() {
  for tool in "$@"; do
    if ! command -v "$tool" >/dev/null 2>&1; then
      echo "sample: skipped ($stack needs $tool, which is not installed)"
      exit 3
    fi
  done
}

case "$stack" in
  python) need uv git ;;
  rust) need cargo git ;;
  swift) need swift git ;;
  cpp) need cmake ninja git ;;
  flutter) need flutter git ;;
  typescript) need node npm git ;;
  *) usage ;;
esac

if [ -e "$outdir" ] && [ -n "$(ls -A "$outdir" 2>/dev/null)" ]; then
  echo "sample: $outdir exists and is not empty" >&2
  exit 2
fi
mkdir -p "$outdir" || exit 1
cd "$outdir" || exit 1

say() { printf '==> %s\n' "$*"; }

# C++ has no official scaffolder; this is the skeleton from profiles/cpp.md.
scaffold_cpp() {
  mkdir -p src tests || return 1
  cat >CMakeLists.txt <<'EOF'
cmake_minimum_required(VERSION 3.25)
project(render_core VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_library(render_core src/greeting.cpp)
target_include_directories(render_core PUBLIC src)
if(MSVC)
  target_compile_options(render_core PRIVATE /W4 /WX)
else()
  target_compile_options(render_core PRIVATE -Wall -Wextra -Wpedantic -Werror)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(greeting_test tests/greeting_test.cpp)
  target_link_libraries(greeting_test PRIVATE render_core)
  add_test(NAME greeting_test COMMAND greeting_test)
endif()
EOF
  cat >src/greeting.hpp <<'EOF'
#pragma once

#include <string>
#include <string_view>

namespace render_core {

std::string greeting(std::string_view name);

} // namespace render_core
EOF
  cat >src/greeting.cpp <<'EOF'
#include "greeting.hpp"

#include <string>
#include <string_view>

namespace render_core {

std::string greeting(std::string_view name) {
    std::string result{"Hello, "};
    result.append(name);
    return result;
}

} // namespace render_core
EOF
  cat >tests/greeting_test.cpp <<'EOF'
#include "greeting.hpp"

#include <cstdlib>
#include <iostream>

int main() {
    if (render_core::greeting("world") != "Hello, world") {
        std::cerr << "greeting: unexpected result\n";
        return EXIT_FAILURE;
    }
    return EXIT_SUCCESS;
}
EOF
  printf '/build/\n' >.gitignore
}

say "scaffold $stack in $outdir"
case "$stack" in
  python)
    uv init --package --name example-cli &&
      uv add --dev "ruff==$RUFF_VERSION" "mypy==$MYPY_VERSION" "pytest==$PYTEST_VERSION"
    ;;
  rust)
    cargo init --lib --name render-core
    ;;
  swift)
    swift package init --type library --name ExampleKit
    ;;
  cpp)
    scaffold_cpp
    ;;
  flutter)
    flutter create --org com.example --project-name example_app .
    ;;
  typescript)
    npm_config_yes=true npm create vite@latest . -- --template vanilla-ts --no-interactive &&
      npm install &&
      npm install --save-dev --save-exact "@biomejs/biome@$BIOME_VERSION" "vitest@$VITEST_VERSION"
    ;;
esac
rc=$?
if [ "$rc" -ne 0 ]; then
  echo "sample: FAIL (scaffolder for $stack exited $rc)" >&2
  exit 1
fi

if [ ! -d .git ]; then
  git init -q || exit 1
fi

say "kit add common $stack"
if ! bash "$root/kit/common/tools/kit.sh" add common "$stack" --from "$root"; then
  echo "sample: FAIL (kit.sh add common $stack)" >&2
  exit 1
fi

# Apply the kit's formatter settings to the scaffolded code once, as the
# profile's adoption steps do. Skipped parts (exit 3) are fine.
say "fmt"
bash tools/fmt.sh
rc=$?
if [ "$rc" -ne 0 ] && [ "$rc" -ne 3 ]; then
  echo "sample: FAIL (tools/fmt.sh exited $rc)" >&2
  exit 1
fi

# Generate the work status file the common check compares against, as a
# new project does once after adding the kit.
if [ -f tools/work.sh ]; then
  bash tools/work.sh status >/dev/null || exit 1
fi

# Stage everything so checks that look at tracked files see the sample.
git add -A || exit 1

say "check"
bash tools/check.sh
rc=$?
# 3 would mean every part was skipped; the toolchain check above makes that
# unlikely, but it is not a failure.
if [ "$rc" -ne 0 ] && [ "$rc" -ne 3 ]; then
  echo "sample: FAIL ($stack: tools/check.sh exited $rc)" >&2
  exit 1
fi
echo "sample: ok ($stack in $outdir)"
