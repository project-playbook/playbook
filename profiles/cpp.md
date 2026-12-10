# C++ profile

CMake with presets and Ninja for builds, CTest for tests, clang-format and
clang-tidy for style and static analysis.

## Summary

| Concern | Tool | Why |
| --- | --- | --- |
| Build description | CMake (3.25 or newer) | The common denominator for IDEs, package managers and CI. |
| Build settings | `CMakePresets.json` | One named configuration that IDEs, CI and `just check` all share. |
| Build tool | Ninja | Fast and identical on macOS, Linux and Windows. |
| Tests | CTest | Built into CMake; drives any test framework. |
| Format | clang-format | The de facto C++ formatter. Pinned because output changes between major versions. |
| Static analysis | clang-tidy | Uses the exported compile commands, so it sees the real flags. |

There is no official C++ scaffolder. This profile defines a minimal skeleton
instead; `tools/sample.sh cpp` generates exactly this skeleton.

## Scaffold

```bash
mkdir render-core && cd render-core
git init
mkdir -p src tests
printf '/build/\n' > .gitignore
```

`CMakeLists.txt`:

```cmake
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
```

`src/greeting.hpp`:

```cpp
#pragma once

#include <string>
#include <string_view>

namespace render_core {

std::string greeting(std::string_view name);

} // namespace render_core
```

`src/greeting.cpp`:

```cpp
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
```

`tests/greeting_test.cpp`:

```cpp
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
```

Then add the kit (`tools/kit.sh add common cpp`), which brings
`CMakePresets.json`, and build:

```bash
cmake --workflow --preset dev
```

Warnings are errors from the first commit. Turning `-Werror` on later means
fixing every warning at once; turning it on now costs nothing.

The skeleton test is a plain `main` so the skeleton has no dependencies. For
real tests, add a framework (GoogleTest or Catch2) with `FetchContent` or a
package manager, pinned to an exact tag; adding it is an ASK decision.

## Layout

```text
render-core/
├── CMakeLists.txt
├── CMakePresets.json        from the kit; shared, committed
├── CMakeUserPresets.json    personal presets; never committed
├── .clang-format            from the kit
├── .clang-tidy              from the kit
├── src/                     library sources and headers
├── tests/                   test executables, registered with add_test
└── build/<preset>/          build output; ignored
```

Larger projects split headers into `include/<project>/` (public) and `src/`
(private). The clang-tidy header filter already covers `include/`.

## Tooling

- **CMake 3.25 or newer**: needed for presets version 6 and
  `cmake --workflow`. GitHub's Ubuntu runner ships CMake 3.31; the current
  release when this profile was written was 4.5.1.
- **Ninja**: any 1.10 or newer.
- **Compilers**: Clang, GCC or MSVC with C++20 support.
- **clang-format and clang-tidy**: CI installs exact versions from PyPI with
  pipx, so every machine can run the same binaries:

  ```bash
  # renovate: datasource=pypi depName=clang-format
  pipx install clang-format==23.1.5
  # renovate: datasource=pypi depName=clang-tidy
  pipx install clang-tidy==23.1.6
  ```

  Using the same clang-format major version locally as in CI matters;
  clang-tidy versions matter less, but new versions add checks.

## Kit overlay

`tools/kit.sh add common cpp` adds:

| File | Purpose | Adapt |
| --- | --- | --- |
| `CMakePresets.json` | `dev` (Debug, compile commands exported) and `release` configure presets, both Ninja into `build/<preset>`; a `dev` test preset that shows output on failure; a `dev` workflow preset (configure, build, test). | Add cache variables, toolchain files or more presets. |
| `.clang-format` | LLVM base style, 4-space indent, 100 columns, left pointer alignment, regrouped includes. | Team style. |
| `.clang-tidy` | `bugprone`, `clang-analyzer`, `concurrency`, `cppcoreguidelines`, `misc`, `modernize`, `performance`, `portability` and `readability` checks, minus a few noisy ones; warnings are errors. | Disable a check here with a comment instead of scattering `NOLINT`. |
| `tools/check.d/50-cpp.sh` | The check below. | Set `CPP_DIR` if the CMake project is not at the root. |
| `tools/fmt.d/50-cpp.sh` | `clang-format -i` on tracked and new C/C++ files. | Same `CPP_DIR`. |
| `.github/workflows/ci-cpp.yml` | Thin Linux CI. | Path filters if C++ lives in a subdirectory. |

Keep personal settings (a different compiler, sanitizers) in
`CMakeUserPresets.json`, which can inherit from `dev`.

## Checks

`tools/check.d/50-cpp.sh`, from `CPP_DIR` (default: repository root):

1. `clang-format --dry-run --Werror` on tracked and new C/C++ files (files
   ignored by git and `build/` are skipped). Reported as skipped when
   clang-format is not installed.
2. `cmake --workflow --preset dev`: configure, build and run CTest. A
   project without tests passes. `CPP_PRESET` selects another workflow
   preset.
3. `clang-tidy -p build/dev` on the translation units, after a successful
   build. Reported as skipped when clang-tidy is not installed; set
   `CPP_CLANG_TIDY=0` to turn it off.

Exit 3 (skipped) when `cmake` or `ninja` is missing. Exit 1 when
`CMakeLists.txt` or `CMakePresets.json` is missing from `CPP_DIR`.

## CI

`.github/workflows/ci-cpp.yml` runs on `ubuntu-latest`, which has CMake,
Ninja, GCC, Clang and pipx preinstalled. It pipx-installs the pinned
clang-format and clang-tidy, then runs `just check`. Add a macOS or Windows
job only when you ship for those platforms; compilers disagree about
warnings, so a second compiler finds real problems.

## .gitignore additions

The skeleton has no scaffolder, so write `.gitignore` yourself:

```gitignore
/build/
CMakeUserPresets.json
```

Then append the lines from `kit/common/.gitignore`.

## Platform notes

- **macOS:** `xcode-select --install` provides AppleClang. Install CMake and
  Ninja with Homebrew (`brew install cmake ninja`). AppleClang has no
  clang-tidy; use the pipx versions above.
- **Linux:** install `cmake`, `ninja-build` and `g++` or `clang` from the
  distribution; check that the distribution's CMake is 3.25 or newer.
- **Windows:** Ninja with MSVC needs the compiler environment: run from a
  "Developer PowerShell for VS" or call `vcvarsall.bat x64` first. The
  `if(MSVC)` branch in the skeleton sets `/W4 /WX`. Visual Studio and VS Code
  read `CMakePresets.json` directly. `just check` needs Git Bash.
- **Dependencies:** prefer a package manager (vcpkg manifest mode or Conan)
  or `FetchContent` pinned to a tag over copying sources into the
  repository.

## Updating

- clang-format and clang-tidy: Renovate bumps the pins in `ci-cpp.yml`.
  After a clang-format major update, run `just fmt` and commit the
  reformatting on its own.
- CMake: raise `cmake_minimum_required` and `cmakeMinimumRequired` only when
  you use a newer feature.
- C++ standard: change `CMAKE_CXX_STANDARD` and `Standard` in
  `.clang-format` together.
