# Configuration layering

Build one validated configuration object from ordered sources: built-in
defaults, then files, then environment variables, then command-line flags,
with secrets loaded separately.

## Use when / Avoid when

Use when:

- The program runs in more than one environment (developer machine, CI,
  production) or on more than one OS.
- Users need to override a few settings without editing files.
- Settings are read in several places and drift between them.

Avoid when:

- The program has two or three flags. Parse them and move on.
- Settings change at run time per request. That is data, not configuration.

## Structure

```mermaid
flowchart LR
    D["1 Defaults (in code)"] --> M["Merge"]
    F["2 Files: system, user, project"] --> M
    E["3 Environment: APP_*"] --> M
    A["4 Flags: --port"] --> M
    M --> V["Validate and freeze"]
    S["Secret store or secret file"] --> R["Secret references resolved"]
    V --> C["Config object"]
    R --> C
    C --> APP["Application"]
```

Later sources override earlier ones, key by key:

1. **Defaults** in code. Every setting has one, or is explicitly required.
2. **Files**, in order of increasing specificity: system
   (`/etc/app/config.toml`), user (platform config directory), project
   (`./app.toml`). Use the platform's standard locations (XDG on Linux,
   `~/Library/Application Support` on macOS, `%APPDATA%` on Windows).
3. **Environment** with a fixed prefix and a documented mapping
   (`APP_SERVER__PORT` to `server.port`).
4. **Flags** for the current invocation.

Then **validate once** at start-up: types, ranges, required keys, unknown
keys. Fail fast with a message naming the source of the bad value. Freeze the
result and pass it in to components. Components never read the environment
directly.

## Boundaries and contracts

- The configuration schema is a public interface for operators. Document every
  key, its type, default, and source names in `docs/configuration.md`, ideally
  generated from the schema.
- **Secrets are kept out** of config files in the repo, out of defaults, and
  out of logs. Config holds a reference (`token_file = "..."`,
  `token_env = "APP_TOKEN"`, or a keychain item name); a separate step reads
  the secret. Use the OS keychain, a secret manager, or files with
  restricted permissions.
- Provide `app config show` that prints the effective config with the source
  of each value and secrets redacted.
- Treat renamed keys like an API change: accept the old name with a warning
  for a release.
- Commit only example files (`app.example.toml`). Ignore local overrides in
  `.gitignore`; gitleaks in pre-commit catches mistakes.

## Language notes

### Python

`pydantic-settings` merges defaults, `.env`, environment, and custom sources
into a validated model. Read TOML with `tomllib` (3.11+). `platformdirs` finds
config directories. Use `SecretStr` so secrets do not print. `keyring`
accesses OS keychains.

### Rust

`figment` or `config` crates merge layers into a `serde` struct. `clap` with
the `env` feature handles flags and environment together. `directories` finds
config paths. `secrecy` wraps secrets so `Debug` redacts them.

### Swift

No standard layered config library. Decode TOML or JSON into a `Codable`
struct, overlay `ProcessInfo.processInfo.environment`, then
`swift-argument-parser` options. Use the Keychain (Security framework) on
Apple platforms for secrets.

### C++

Parse TOML with `toml++` or JSON with `nlohmann/json`, merge into a struct,
then apply environment and CLI11 options (CLI11 can also read config files).
Validate explicitly after merging.

### Dart (Flutter)

For apps, build-time values via `--dart-define` or `--dart-define-from-file`,
read with `String.fromEnvironment`. Never ship secrets in an app binary; they
can be extracted. Use `flutter_secure_storage` for user secrets on device.
CLI tools can use `package:args` plus a YAML or JSON file.

### TypeScript

Validate with `zod` or `valibot` after merging defaults, files, `process.env`,
and flags (`commander`). Node 20.6+ loads `.env` with `--env-file`. For
front-end builds, only variables with the bundler's public prefix (for
example `VITE_`) reach the browser; anything there is public.

## Testing

- Table tests of precedence: the same key set in each layer, check the winner.
- Validation tests for each error message, including the source name.
- A test that `config show` redacts secrets.
- Tests pass config objects in directly; they never depend on the developer's
  real config files or environment.

## Pitfalls

- Reading `os.environ` or `process.env` deep in the code.
- Merging lists or maps without a stated rule (replace or append).
- Silent typos: unknown keys must be an error or at least a warning.
- Secrets in default values, examples, or crash reports.

## Related

- [Core library with front ends](core-library-with-frontends.md)
- [Client-server API](client-server-api.md)
- [Supervisor and workers](supervisor-and-workers.md)
