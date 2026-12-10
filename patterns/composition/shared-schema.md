# Shared schema

Define data shapes once in a language-neutral schema and generate types,
validators, and clients for every language that uses them, with a check that
generated code never drifts from the source.

## Use when / Avoid when

Use when:

- Two or more languages exchange the same messages, events, or records.
- Hand-written types in each language have already drifted, or will.
- An API is public and needs documentation and client libraries.

Avoid when:

- Only one language uses the data. Use the language's own types.
- There are two or three tiny messages that rarely change. Hand-written types
  plus fixtures and contract tests are cheaper than a code generator.

## Structure

```mermaid
flowchart LR
    SRC["schema source: .proto / JSON Schema / OpenAPI"] --> LINT["lint + breaking-change check"]
    SRC --> GEN["codegen (pinned tool versions)"]
    GEN --> PY["Python types"]
    GEN --> RS["Rust types"]
    GEN --> SW["Swift types"]
    GEN --> TS["TypeScript types"]
    GEN --> DRIFT{"generated == committed?"}
    DRIFT -->|"no"| FAIL["check fails"]
```

**Choosing a schema language:**

| Source | Best for | Tooling |
| --- | --- | --- |
| Protocol Buffers | gRPC, binary messages, strong evolution rules | `buf` (lint, breaking, generate), `protoc` |
| JSON Schema (2020-12) | JSON over stdio, files, events, config | `quicktype`, `datamodel-code-generator`, `typify`, `json-schema-to-typescript` |
| OpenAPI 3.1 | HTTP APIs | `openapi-generator`, `swift-openapi-generator`, `openapi-typescript`, `progenitor` (Rust) |

OpenAPI 3.1 uses JSON Schema for its data models, so the two mix well.

**Where generated code lives.** Choose one rule and write it down:

- **Committed** (`gen/` or `src/generated/` per language): readers and agents
  see the code, builds need no generator, diffs show the effect of a schema
  change. Requires a drift check. The common default.
- **Generated at build time** (build script, `build.rs`, SwiftPM build plugin):
  never stale, but every builder needs the generator and IDEs may lag.
- **Published packages** per language: best when consumers live in other
  repos; versioned with the schema.

Mark generated files with a header comment and exclude them from formatters
and linters.

## Boundaries and contracts

- The schema is owned by the provider of the data (see the
  [contracts practice](../../practices/contracts.md)). One source file set
  per contract, under `contracts/<name>/` or `proto/`.
- Generated code is never edited by hand. Customise through generator options
  or wrapper code beside it.
- Pin generator versions exactly (Renovate can bump them). A generator
  upgrade is a reviewed change with a regenerated diff.
- **Drift check** in `just check`: regenerate into the working tree and fail
  if `git diff --exit-code -- <generated dirs>` is not empty.
- **Breaking-change check**: `buf breaking --against '.git#branch=develop'` for
  protobuf; for JSON Schema and OpenAPI, `oasdiff` or a fixture-based
  compatibility test.
- Follow evolution rules: never reuse protobuf field numbers (use `reserved`);
  in JSON Schema, add optional properties rather than changing types.

## Language notes

### Python

Protobuf: `buf` with the `protocolbuffers/python` plugin, or `betterproto`
for dataclass-style messages. JSON Schema: `datamodel-code-generator` emits
Pydantic models or dataclasses.

### Rust

Protobuf: `prost` (often via `tonic-build` in `build.rs`, or `buf` remote
plugins). JSON Schema: `typify` (also as `cargo typify`). OpenAPI clients:
`progenitor`.

### Swift

Protobuf: `swift-protobuf` (`protoc-gen-swift`), gRPC with `grpc-swift`.
OpenAPI: `swift-openapi-generator` as a SwiftPM build plugin or CLI.
JSON Schema: `quicktype` generates `Codable` structs.

### C++

Protobuf: `protoc --cpp_out` integrated with CMake
(`protobuf_generate` from the protobuf CMake package). JSON Schema has weaker
codegen support; `quicktype` can emit C++ with `nlohmann/json`.

### Dart (Flutter)

Protobuf: `protoc_plugin` for Dart. OpenAPI: `openapi-generator` with the
`dart` or `dart-dio` generators. JSON Schema: `quicktype` emits Dart classes.

### TypeScript

Protobuf: `@bufbuild/protobuf` with `protoc-gen-es`, and Connect for RPC.
OpenAPI: `openapi-typescript` for types and `openapi-fetch` for a client.
JSON Schema: `json-schema-to-typescript`; validate at run time with Ajv.

## Testing

- Lint the schema (`buf lint`, a JSON Schema meta-schema check, Spectral for
  OpenAPI).
- Validate all fixtures against the schema.
- Round-trip test per language: decode each fixture with generated types,
  re-encode, compare.
- Drift and breaking-change checks run locally and in CI.

## Pitfalls

- Two sources of truth (schema plus hand-edited types).
- Unpinned generators producing different output on different machines.
- Generated code formatted by a project formatter, causing endless drift.
- Over-generating: whole client SDKs when only types are needed.

## Related

- [Process boundary contract](process-boundary-contract.md)
- [Client-server API](../client-server-api.md)
- [Build orchestration](build-orchestration.md)
- [Event-driven](../event-driven.md)
