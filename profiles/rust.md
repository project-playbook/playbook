# Rust profile

Cargo for builds and tests, rustfmt for formatting, clippy for linting, an
exact toolchain pin in `rust-toolchain.toml`, cargo-deny optional.

## Summary

| Concern | Tool | Why |
| --- | --- | --- |
| Toolchain | rustup + `rust-toolchain.toml` | Pins the compiler, rustfmt and clippy together. rustup installs it on first use. |
| Build, test, dependencies | Cargo | The official tool; `Cargo.lock` is committed for every crate. |
| Format | rustfmt (`cargo fmt`) | The standard style. |
| Lint | clippy | Run with `-D warnings` so warnings cannot pile up. |
| Tests | `cargo test` | Unit tests beside the code, integration tests in `tests/`. |
| Supply chain (optional) | [cargo-deny](https://github.com/EmbarkStudios/cargo-deny) | Licences, advisories, duplicate and banned crates. |

## Scaffold

A binary (application or CLI):

```bash
cargo new example-cli
```

A library:

```bash
cargo new --lib render-core
```

A workspace of several crates. Cargo has no workspace generator, so write the
root manifest by hand; `cargo new` inside it adds each member automatically:

```bash
mkdir engine && cd engine
cat > Cargo.toml <<'EOF'
[workspace]
resolver = "3"
members = []

[workspace.package]
edition = "2024"

[workspace.lints.rust]
unsafe_code = "forbid"

[workspace.lints.clippy]
all = { level = "warn", priority = -1 }
EOF
cargo new --lib crates/render-core
cargo new crates/example-cli
```

In each member's `Cargo.toml`, add `[lints] workspace = true` so the lint
table applies. In an existing directory, `cargo init` (or `cargo init --lib`)
does the same as `cargo new`.

`cargo new` creates a git repository and a `.gitignore` with `/target`
unless the directory is already inside a repository.

## Layout

```text
render-core/
├── Cargo.toml
├── Cargo.lock           commit it (libraries too; it makes CI reproducible)
├── rust-toolchain.toml  from the kit
├── rustfmt.toml         from the kit
├── src/lib.rs
├── tests/               integration tests (create when needed)
└── benches/, examples/  optional
```

## Tooling

The kit pins the toolchain:

```toml
[toolchain]
# renovate: datasource=github-tags depName=rust-lang/rust
channel = "1.100.1"
components = ["rustfmt", "clippy"]
profile = "minimal"
```

An exact version (not `stable`) means a new Rust release cannot turn a green
build red overnight: new clippy lints arrive in a Renovate pull request
instead. Raise `rust-version` in `Cargo.toml` only when you rely on a newer
feature; it is your promise to users, not the toolchain you build with.

Put lint levels in `Cargo.toml` (`[lints]` or `[workspace.lints]`), not in
`#![deny(...)]` attributes, so every target shares them. `clippy.toml` is only
for clippy's configuration values (for example `msrv`, thresholds). The kit
does not ship one.

cargo-deny is optional. To adopt it:

```bash
# renovate: datasource=crate depName=cargo-deny
cargo install --locked cargo-deny@0.22.3
cargo deny init
```

Edit the generated `deny.toml`: list the licences you accept and set
`[licenses.private] ignore = true` for crates you never publish. The check
runs `cargo deny check` once `deny.toml` exists. Adding a new dependency is an
ASK decision in the playbook; cargo-deny makes the licence part of that
decision visible.

## Kit overlay

`tools/kit.sh add common rust` adds:

| File | Purpose | Adapt |
| --- | --- | --- |
| `rust-toolchain.toml` | Exact toolchain with rustfmt and clippy. | Nothing; Renovate bumps it. Add `targets` for cross-compiling. |
| `rustfmt.toml` | `style_edition = "2024"`, Unix newlines, shorthand rules. Stable options only. | Usually nothing. |
| `tools/check.d/50-rust.sh` | The check below. | Set `RUST_DIR` if the crate or workspace is not at the root. |
| `tools/fmt.d/50-rust.sh` | `cargo fmt --all`. | Same `RUST_DIR`. |
| `.github/workflows/ci-rust.yml` | Thin Linux CI. | Path filters if Rust lives in a subdirectory. |

`rust-toolchain.toml` stays at the repository root even when the crate is in
a subdirectory: rustup looks for it in the current directory and its parents.

## Checks

`tools/check.d/50-rust.sh`, from `RUST_DIR` (default: repository root):

1. `cargo fmt --all --check`
2. `cargo clippy --workspace --all-targets --locked -- -D warnings`
3. `cargo test --workspace --locked`
4. `cargo deny check`, only when `deny.toml` exists; reported as a skipped
   part when cargo-deny is not installed.

`--locked` is used once `Cargo.lock` exists; it fails when the lock file is
out of date. Exit 3 (skipped) when `cargo` is not installed.

## CI

`.github/workflows/ci-rust.yml` runs on `ubuntu-latest`. rustup is
preinstalled on GitHub-hosted runners; `rustup toolchain install` installs the
pinned toolchain from `rust-toolchain.toml`. Then `just check`.

If you adopt cargo-deny, install it in CI with
`taiki-e/install-action@v2` (`tool: cargo-deny`) before `just check`. To
cache builds, add `Swatinem/rust-cache@v2` after checkout.

## .gitignore additions

None. `cargo new` writes `/target`. Append the lines from
`kit/common/.gitignore`.

## Platform notes

- **macOS:** the linker comes from the Xcode Command Line Tools
  (`xcode-select --install`).
- **Linux:** needs a C toolchain for linking (`build-essential` or
  equivalent).
- **Windows:** the default `x86_64-pc-windows-msvc` toolchain needs the
  Visual Studio Build Tools (C++ workload). `just check` needs Git Bash.
- Crates with C dependencies (`openssl-sys`, `-sys` crates in general) need
  system libraries; prefer pure-Rust alternatives (for example `rustls`) to
  keep builds portable.

## Updating

- Renovate bumps `channel` in `rust-toolchain.toml`. New clippy lints may
  fail the check: fix them or allow them in `[lints.clippy]` with a reason,
  in the same pull request.
- `cargo update` refreshes `Cargo.lock` within your version requirements;
  Renovate does this too (lock file maintenance).
- Editions: `cargo fix --edition` when a new edition is released, then change
  `edition` and `style_edition`.
