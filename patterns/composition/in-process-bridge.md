# In-process bridge

Call code written in one language from another language in the same process
through a foreign function interface (FFI), with explicit rules for memory
ownership, errors, and threads.

## Use when / Avoid when

Use when:

- Calls are frequent, small, or latency-sensitive (per frame, per keystroke,
  per sample).
- Large buffers must be shared without copying (images, audio, tensors).
- A target platform does not allow child processes (iOS, Android, browsers
  with WebAssembly).
- You ship a library to users of another language (Python wheel, npm package,
  Swift package).

Avoid when:

- Calls are coarse and a crash in one side must not kill the other. Use a
  [process boundary contract](process-boundary-contract.md).
- The team cannot debug native crashes on every target platform.
- A pure implementation in the host language is good enough.

## Structure

```mermaid
flowchart LR
    CORE["core (Rust, C++, Swift)"] --> SHIM["FFI layer: C ABI or generator"]
    SHIM --> GEN["generated bindings"]
    GEN --> PY["Python package"]
    GEN --> SW["Swift package"]
    GEN --> DART["Dart package"]
    GEN --> NODE["Node package"]
```

- Keep the **core** idiomatic in its own language with no FFI concerns.
- Add a thin **FFI layer** crate, target, or module that converts types and
  errors at the boundary.
- Generate **bindings** where a tool exists; hand-write only small surfaces.
- Package per host language with its normal tools (wheel, SwiftPM binary
  target or XCFramework, pub package, npm package with prebuilt binaries).

## Boundaries and contracts

The FFI surface is a contract. Write these rules in
`docs/contracts/<name>-ffi.md`:

- **Ownership**: who allocates and who frees every pointer. Memory allocated
  by one side is freed by the same side through an exported `free` function.
  Never mix allocators.
- **Lifetimes**: borrowed pointers are valid only for the call. Handles to
  long-lived objects are opaque pointers with explicit `create`/`destroy`.
- **Errors**: never let exceptions or panics cross the boundary (undefined
  behaviour in C++; a process abort in recent Rust). Catch at the edge and
  return a status code plus an error message the caller frees.
- **Threads**: state which functions are thread-safe and which thread
  callbacks run on. UI frameworks require main-thread updates.
- **Strings**: UTF-8, with length or NUL termination stated.
- **ABI versioning**: export a version function; check it at load time.

## Language notes

### Python

PyO3 with `maturin` for Rust (builds wheels, supports the stable ABI with
`abi3`). `pybind11` or `nanobind` for C++ (nanobind is smaller and faster to
compile). `cffi` or `ctypes` for a plain C ABI. Release the GIL around long
native calls. Build wheels per platform with `cibuildwheel`.

### Rust

`cbindgen` generates a C header from `extern "C"` functions. `uniffi`
generates Swift, Kotlin, and Python bindings from one interface definition
or proc-macros. Since Rust 1.81 a panic escaping `extern "C"` aborts the process, so
wrap exported bodies in `std::panic::catch_unwind` and return an error
instead (uniffi does this for you). Build `cdylib` or `staticlib` crate types.

### Swift

Swift imports C headers directly through a module map or a SwiftPM C target.
Swift 5.9+ has direct C++ interoperability (enable with
`.interoperabilityMode(.Cxx)`); it is still maturing, so keep the C++ surface
simple. Expose Swift to C with `@_cdecl` (underscored, unofficial) or prefer
a C/Rust core called from Swift.

### C++

Expose an `extern "C"` API with opaque handle types and no STL types,
exceptions, or templates in the header. Mark it with an export macro and
`-fvisibility=hidden` for everything else. Build a shared or static library
with CMake and install the header.

### Dart (Flutter)

`dart:ffi` loads C ABI libraries. Generate bindings from headers with
`ffigen`. `flutter_rust_bridge` generates Dart and Rust glue for Rust cores.
Native assets (build hooks) are becoming the standard way to bundle native
code; check the current Flutter release notes before choosing.

### TypeScript

Node-API (N-API) gives an ABI-stable interface across Node versions.
`napi-rs` builds Node-API modules from Rust; `node-addon-api` from C++.
Ship prebuilt binaries per platform (optional dependencies per platform, as
`napi-rs` sets up). For browsers, compile to WebAssembly (`wasm-bindgen`,
Emscripten).

## Testing

- Test the core in its own language first; most tests live there.
- Binding tests in each host language exercising ownership (create, use,
  destroy), errors, strings, and callbacks.
- Run binding tests under AddressSanitizer or Valgrind on Linux in CI.
- Build and test packages on every target platform and architecture; FFI bugs
  are often platform-specific.

## Pitfalls

- Panics or exceptions unwinding across the boundary.
- Freeing memory with the wrong allocator.
- Callbacks that outlive the object they reference.
- Blocking the UI thread with long native calls.
- Shipping a binary built for one architecture only.

## Related

- [Process boundary contract](process-boundary-contract.md)
- [Core library with front ends](../core-library-with-frontends.md)
- [Build orchestration](build-orchestration.md)
- [Plugin modules](../plugin-modules.md)
