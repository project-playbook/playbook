# Swift profile

Swift Package Manager for builds and tests, `swift format` for formatting and
linting, Swift Testing for tests. Xcode projects for apps are covered at the
end.

## Summary

| Concern | Tool | Why |
| --- | --- | --- |
| Build, dependencies, tests | Swift Package Manager (`swift build`, `swift test`) | Official, scriptable, works on macOS and Linux. `Package.resolved` is the lock file. |
| Format and lint | `swift format` ([swift-format](https://github.com/swiftlang/swift-format)) | Bundled with Swift 6 toolchains, so there is nothing extra to install or pin. |
| Tests | Swift Testing (`import Testing`) | The default for new packages since Swift 6. XCTest still works beside it. |

SwiftLint is a common addition but needs its own install and pin; start with
`swift format lint --strict` and add SwiftLint only for a rule you need.

## Scaffold

A library:

```bash
mkdir ExampleKit && cd ExampleKit
swift package init --type library
```

An executable (command-line tool):

```bash
mkdir example-cli && cd example-cli
swift package init --type executable
```

Use `--type tool` instead for a CLI that parses arguments: it adds the
swift-argument-parser dependency. `--name <Name>` overrides the package name
taken from the directory. Swift 6 toolchains create a `Tests/` target using
Swift Testing; pass `--enable-xctest` to get XCTest instead.

`swift package init` writes a `.gitignore` but does not create a git
repository; run `git init` yourself.

The toolchain that ran `init` decides the `swift-tools-version` line at the
top of `Package.swift`. That line is the minimum Swift version for anyone who
builds the package; lower it deliberately if you need to support older
toolchains.

## Layout

```text
ExampleKit/
├── Package.swift
├── Package.resolved       commit it once there are dependencies
├── .swift-format          from the kit
├── Sources/ExampleKit/
│   └── ExampleKit.swift
└── Tests/ExampleKitTests/
    └── ExampleKitTests.swift
```

Keep platform-specific code (UIKit, AppKit, SwiftUI) in its own target so the
rest of the package still builds and tests on Linux.

## Tooling

- Toolchain: install from [swift.org](https://www.swift.org/install/)
  (Linux, Windows, or `swiftly`) or use the one inside Xcode on macOS. The
  current release when this profile was written was Swift 6.4.3. The kit does
  not pin the toolchain in a file; record the version you develop with in
  `PROJECT_CONTEXT.md`. `swiftly` users can pin it per project with a
  `.swift-version` file.
- Formatter configuration: `.swift-format` (JSON). The kit's file sets
  4-space indentation, a line length of 100, at most one blank line, and keeps
  your existing line breaks. It also turns on two rules that are off by
  default: `NeverUseForceTry` and `NeverUseImplicitlyUnwrappedOptionals`.
  swift-format uses its defaults for every key the file leaves out.
- Strict concurrency is the default in the Swift 6 language mode. Keep it on.

## Kit overlay

`tools/kit.sh add common swift` adds:

| File | Purpose | Adapt |
| --- | --- | --- |
| `.swift-format` | Formatter and linter settings. | Indentation and line length if your team differs. |
| `tools/check.d/50-swift.sh` | The check below. | Set `SWIFT_DIR` if the package is not at the root. |
| `tools/fmt.d/50-swift.sh` | `swift format --in-place --recursive` on the package sources. | Same `SWIFT_DIR`. |
| `.github/workflows/ci-swift.yml` | Thin Linux CI. | See CI below; switch to macOS if you need Apple frameworks. |

The scaffolded files do not match the kit's style until they are formatted
once. Run `just fmt` right after adding the kit.

## Checks

`tools/check.d/50-swift.sh`, from `SWIFT_DIR` (default: repository root):

1. `swift format lint --strict --recursive` on `Package.swift`, `Sources`,
   `Tests` and `Plugins` (whichever exist), so build output in `.build` is
   never linted. Falls back to a standalone `swift-format` binary on older
   toolchains.
2. `swift build --build-tests`
3. `swift test --skip-build`. Set `SWIFT_TEST=0` to skip tests, for example
   on a Linux host when the tests need Apple frameworks.

Exit 3 (skipped) when `swift` is not installed; the formatter is reported as
a skipped part when no formatter is available.

## CI

`.github/workflows/ci-swift.yml` runs on `ubuntu-latest`, which has a Swift
toolchain preinstalled, then `just check`. Linux CI is the cheap default and
works for any package that uses only Foundation and the standard library.

It does **not** work for code that imports Apple frameworks (UIKit, AppKit,
SwiftUI, Combine, CoreData, and so on). For those packages, either:

- run the workflow on `macos-latest` (macOS minutes cost more on private
  repositories; free on public ones), or
- keep the Apple-only code in separate targets and test the portable targets
  on Linux.

To pin a toolchain in CI instead of using the runner's, add
`swift-actions/setup-swift@v2` with `swift-version` before `just check`.

## .gitignore additions

None. `swift package init` writes `.DS_Store`, `/.build`, `/Packages`,
`xcuserdata/`, `DerivedData/`, `.swiftpm/configuration/registries.json`,
`.swiftpm/xcode/package.xcworkspace/contents.xcworkspacedata` and
`.netrc`. Append the lines from `kit/common/.gitignore`.

## Platform notes

- **macOS:** Xcode or the Command Line Tools include Swift and `swift format`.
  Open the package in Xcode with `xed .`; no `.xcodeproj` needed.
- **Linux:** install from swift.org. Foundation is available
  (swift-corelibs-foundation); Apple UI frameworks are not.
- **Windows:** Swift has official Windows toolchains, but this profile does
  not test them. `just check` needs Git Bash.
- **Apps (iOS, macOS):** create the app in Xcode (File > New > Project),
  then put the logic in a local Swift package next to it, scaffolded as
  above. The package gets the full kit check; the app target is built in a
  macOS CI job with `xcodebuild`. This keeps most code testable on Linux and
  out of the `.xcodeproj` file.

## Updating

- New toolchain: install it, run `just fmt` (formatter rules can change
  between releases) and `just check`. Update the toolchain note in
  `PROJECT_CONTEXT.md`.
- Dependencies: `swift package update` refreshes `Package.resolved`; Renovate
  handles `Package.swift` dependencies too (`swift` manager).
- Raise `swift-tools-version` only when you need a newer manifest feature.
