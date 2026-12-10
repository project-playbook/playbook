# Flutter profile

`flutter create` for the project, `dart format` for formatting,
`flutter analyze` with the generated `flutter_lints` rules for linting,
`flutter test` for unit and widget tests.

## Summary

| Concern | Tool | Why |
| --- | --- | --- |
| SDK | Flutter stable channel, exact version in CI | Flutter includes Dart; pinning Flutter pins both. |
| Project | `flutter create` | Generates every platform runner the app needs. |
| Format | `dart format` | The only Dart style; nothing to configure. |
| Lint and types | `flutter analyze` + `package:flutter_lints` | The analyzer is the type checker too. `flutter create` sets up the lint package. |
| Tests | `flutter test` | Unit and widget tests run headless on any OS. |

## Scaffold

An app (use your own reverse domain; it becomes the Android application ID
and iOS bundle ID prefix and is painful to change later):

```bash
flutter create --org com.example example_app
```

Limit the platforms to the ones you ship, so you do not maintain runner code
you never build:

```bash
flutter create --org com.example --platforms android,ios example_app
```

A Dart-only or Flutter package for code shared between apps:

```bash
flutter create --template package render_widgets
```

Project names must be valid Dart package names: lowercase with underscores.
`flutter create` does not create a git repository; run `git init`.

## Layout

```text
example_app/
├── pubspec.yaml
├── pubspec.lock               commit it for apps
├── analysis_options.yaml      generated; includes package:flutter_lints
├── lib/main.dart
├── test/widget_test.dart
├── android/ ios/ macos/       platform runners, one per --platforms entry
├── linux/ windows/ web/
└── build/                     ignored
```

Keep business logic in plain Dart classes under `lib/` (or a separate
package) so most tests are fast unit tests, not widget tests.

## Tooling

- **Flutter SDK:** the stable channel. The CI pin, verified current when this
  profile was written:

  ```yaml
  # renovate: datasource=flutter-version depName=flutter
  FLUTTER_VERSION: "3.50.2"
  ```

  Flutter 3.50.2 includes Dart 3.14.2. Use the same version locally
  (`flutter --version`; FVM or `flutter downgrade`/`upgrade` to switch).
  Record it in `PROJECT_CONTEXT.md`.
- **Lints:** `flutter create` writes `analysis_options.yaml` with
  `include: package:flutter_lints/flutter.yaml` and adds `flutter_lints` as a
  dev dependency. The kit ships no analysis options so it never fights the
  generated file. To be stricter, add rules under `linter: rules:` in that
  file, for example:

  ```yaml
  include: package:flutter_lints/flutter.yaml

  analyzer:
    language:
      strict-casts: true
      strict-inference: true
      strict-raw-types: true

  linter:
    rules:
      - prefer_single_quotes
      - unawaited_futures
  ```

## Kit overlay

`tools/kit.sh add common flutter` adds:

| File | Purpose | Adapt |
| --- | --- | --- |
| `tools/check.d/50-flutter.sh` | The check below. | Set `FLUTTER_DIR` if `pubspec.yaml` is not at the root. |
| `tools/fmt.d/50-flutter.sh` | `dart fix --apply`, then `dart format`. | Same `FLUTTER_DIR`. |
| `.github/workflows/ci-flutter.yml` | Thin Linux CI with the pinned Flutter version. | Path filters if the app lives in a subdirectory. |

## Checks

`tools/check.d/50-flutter.sh`, from `FLUTTER_DIR` (default: repository
root):

1. `flutter pub get`
2. `dart format --output=none --set-exit-if-changed` on whichever of `lib`,
   `test`, `bin` and `integration_test` exist (never on generated platform
   folders)
3. `flutter analyze`
4. `flutter test`, when `test/` exists

It uses the `dart` binary that ships with the `flutter` on the path, so the
two never disagree. Exit 3 (skipped) when `flutter` is not installed. Exit 1
when `pubspec.yaml` is missing from `FLUTTER_DIR`.

## CI

`.github/workflows/ci-flutter.yml` runs on `ubuntu-latest` with
`subosito/flutter-action@v2` at the pinned version (cached), then
`just check`.

Linux covers formatting, analysis and unit and widget tests for every
target platform. It cannot **build** every target: iOS and macOS builds need
a macOS runner with Xcode, Windows builds need a Windows runner, and Linux
desktop builds need the GTK development packages. Add a build job per
platform only when that platform is a release target, and run it on tags
rather than every pull request to keep CI cheap. `integration_test` needs a
device or emulator; run it outside the thin CI.

## .gitignore additions

None. `flutter create` writes a complete `.gitignore` (`.dart_tool/`,
`/build/`, `.idea/`, `*.iml`, platform build outputs). Append the lines from
`kit/common/.gitignore`.

## Platform notes

- **macOS:** builds Android, iOS, macOS and web. iOS and macOS need Xcode
  and CocoaPods or Swift Package Manager integration.
- **Linux:** builds Android, Linux desktop and web. Linux desktop needs
  `clang`, `cmake`, `ninja-build`, `pkg-config` and `libgtk-3-dev`.
- **Windows:** builds Android, Windows desktop and web. Windows desktop
  needs Visual Studio with the "Desktop development with C++" workload.
  `just check` needs Git Bash.
- Run `flutter doctor` after installing; the check only needs the SDK, not
  the platform toolchains.

## Updating

- Renovate bumps `FLUTTER_VERSION` in `ci-flutter.yml`. Upgrade locally with
  `flutter upgrade` (or FVM) in the same pull request, then run `just fmt`
  and `just check`: new SDKs bring new lints and formatter changes.
- Dependencies: `flutter pub outdated`, then `flutter pub upgrade`. Renovate
  also handles `pubspec.yaml` (`pub` manager).
- Raise the `environment: sdk:` constraint in `pubspec.yaml` only when you
  use a newer Dart language feature.
