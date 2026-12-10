# Plugin modules

Let a host application load independently built modules at run time, found
through a manifest and bound through a versioned plugin API.

## Use when / Avoid when

Use when:

- Users or third parties add features without rebuilding the host.
- Optional features have heavy dependencies that most users should not pay for.
- Features ship on a different schedule from the host.

Avoid when:

- All modules are written and released by the same team with the host. Use
  [modular monolith](modular-monolith.md); compile-time wiring is simpler and
  safer.
- Plugins would need deep access to host internals. The API will be unstable
  and every host change will break plugins.
- Untrusted code is expected but the host cannot isolate it. Run plugins as
  separate processes or in a sandbox (WebAssembly) first.

## Structure

```mermaid
flowchart LR
    subgraph Host
        DISC["Discovery: scan dirs, entry points"]
        MAN["Manifest check: id, version, api range"]
        LOAD["Loader"]
        REG["Registry"]
        API["Plugin API vN (stable package)"]
    end
    P1["plugin-a (manifest + code)"]
    P2["plugin-b (manifest + code)"]
    DISC --> MAN --> LOAD --> REG
    P1 -. "implements" .-> API
    P2 -. "implements" .-> API
    LOAD --> P1
    LOAD --> P2
```

1. **Plugin API**: a small, separately versioned package with the interfaces
   plugins implement and the host services they may call.
2. **Manifest**: a data file per plugin (`plugin.toml` or `plugin.json`) with
   `id`, `version`, `api` (a semver range such as `>=1.2, <2`), entry point, and
   requested capabilities. Validate it with a JSON Schema.
3. **Discovery**: known directories, package-manager entry points, or a
   configured list. Never load from the current working directory by default.
4. **Compatibility check** before any plugin code runs. Reject or disable
   incompatible plugins with a clear message.
5. **Lifecycle**: `init(host_services)`, `start`, `stop`. The host calls
   these; plugins do not start threads on import.

## Boundaries and contracts

- The plugin API and manifest format are contracts. Document them in
  `docs/contracts/plugin-api.md`; changes go through ASK.
- Version the API with semver. Additive changes are minor; removals are major.
  Support at least the previous major for a published deprecation window.
- Plugins receive capabilities (logger, config section, storage handle), not
  the whole host.
- Isolation levels, weakest to strongest: same process, separate process
  ([supervisor and workers](supervisor-and-workers.md)), WebAssembly sandbox.
  Choose by trust level and record the choice in an ADR.
- A failing plugin must not take down the host. Catch errors at the plugin
  boundary and disable the plugin.

## Language notes

### Python

Use package entry points (`[project.entry-points."app.plugins"]` in
`pyproject.toml`) and `importlib.metadata.entry_points(group="app.plugins")`.
`pluggy` provides hook specs and is well proven. Define the API as
`Protocol` or `ABC` classes in a separate distribution.

### Rust

Rust has no stable ABI, so `dylib` plugins built with different compiler
versions are unsafe. Options: compile-time plugins behind Cargo features;
a C ABI (`extern "C"`) with `libloading`; the `abi_stable` crate; or
WebAssembly plugins with `wasmtime` or `extism`. Separate processes are often
the simplest safe choice.

### Swift

Dynamic loading of Swift libraries works on Apple platforms (bundles,
`dlopen`) but ties plugins to the Swift ABI and platform. Prefer compile-time
registration through SwiftPM targets, separate processes over XPC or stdio,
or a C ABI. SwiftPM "plugins" are build-tool plugins, not run-time plugins.

### C++

Expose a C ABI factory (`extern "C" plugin_v1* create_plugin()`) and load with
`dlopen`/`LoadLibrary`. Never pass STL types or exceptions across the
boundary; compilers and standard libraries differ. Build plugins as CMake
`MODULE` libraries. Keep a version field as the first struct member.

### Dart (Flutter)

Dart AOT cannot load new Dart code at run time. Use compile-time plugins
(packages registered in a list), Flutter federated plugins for platform code,
or out-of-process plugins. Dart FFI can load native libraries with a C ABI.

### TypeScript

Load with dynamic `import()` from resolved paths. Validate the manifest
(`package.json` fields or a separate file) with `zod` or Ajv before import.
For untrusted code use worker threads with limited messaging, a separate
process, or WebAssembly. `vm` is not a security boundary.

## Testing

- A reference plugin in the repo, built and loaded in CI.
- Manifest fixtures: valid, invalid, incompatible API range.
- Contract tests for the plugin API that third parties can run.
- A test that a crashing or slow plugin is disabled and the host continues.

## Pitfalls

- Exposing host internals "temporarily". They become API.
- Loading plugins before checking compatibility.
- Plugin load order dependencies that are not declared.
- Silent failures: always log which plugins loaded, skipped, or failed.

## Related

- [Ports and adapters](ports-and-adapters.md)
- [In-process bridge](composition/in-process-bridge.md)
- [Process boundary contract](composition/process-boundary-contract.md)
- [Contracts practice](../practices/contracts.md)
