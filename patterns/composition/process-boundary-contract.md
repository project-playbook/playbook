# Process boundary contract

Let separate processes, often in different languages, talk over IPC, HTTP,
stdio, or sockets through a versioned contract that the provider owns and
both sides test against.

## Use when / Avoid when

Use when:

- Components are written in different languages or released separately (a
  Swift or Flutter app with a Rust or Python engine, a CLI calling a daemon).
- You want crash isolation, separate permissions, or independent restarts.
- Calls are coarse-grained: milliseconds of work per message, not
  nanoseconds.

Avoid when:

- Calls are very frequent and tiny, or share large memory buffers. Use an
  [in-process bridge](in-process-bridge.md).
- Both sides are one language in one repo and always ship together. Use a
  module boundary ([modular monolith](../modular-monolith.md)).

## Structure

```mermaid
flowchart LR
    subgraph Provider["Provider repo or dir (owns contract)"]
        DOC["docs/contracts/engine-api.md"]
        SCH["contracts/engine-api/v1/*.schema.json"]
        FIX["contracts/engine-api/v1/fixtures/*.json"]
        PT["provider contract tests"]
        SRV["engine process"]
    end
    subgraph Consumer["Consumer"]
        CT["consumer contract tests"]
        CLI["app process"]
    end
    SCH --> PT
    FIX --> PT
    SCH --> CT
    FIX --> CT
    CLI <-->|"JSON lines over stdio / socket / HTTP"| SRV
    SMOKE["smoke test: real app + real engine"] --> CLI
    SMOKE --> SRV
```

The contract has four parts:

1. **Document** (`docs/contracts/<name>.md`): purpose, transport, framing,
   message list, error model, versioning policy, compatibility promises.
2. **Machine-readable schema**: JSON Schema (draft 2020-12) for JSON messages,
   or `.proto` files for protobuf, or OpenAPI for HTTP.
3. **Fixtures**: example messages for every request, response, event, and
   error, including edge cases. Fixtures are validated against the schema.
4. **Contract tests on both sides**: the provider proves it accepts every
   request fixture and produces responses that validate; the consumer proves it
   parses every response fixture and builds requests that validate.

A **smoke test** runs the real processes together and performs one or two
round trips. It checks the combination, not every case.

## Boundaries and contracts

- **Provider owns the contract.** The consumer proposes changes through the
  provider. The consumer gets a copy (vendored, submodule, or package) pinned
  to a contract version.
- **Version** in every message or at the handshake: `{"v": 1, ...}` or a
  `hello` exchange that reports supported versions. Reject unknown major
  versions with a clear error.
- **Compatible changes**: add optional fields, add message types the other
  side may ignore. Readers ignore unknown fields.
- **Breaking changes**: remove or rename fields, change types or meaning.
  These are an ASK decision, get a new major version, and the provider supports
  the old one for a stated window.
- **Framing**: for stdio and sockets, use newline-delimited JSON (one message
  per line) or length-prefixed frames. JSON-RPC 2.0 is a reasonable standard
  for request/response over stdio. Logs go to stderr, never stdout.
- **Errors**: a single error shape with a stable `code`, a human `message`,
  and optional `details`.
- **Lifecycle**: who starts whom, the ready signal, shutdown, and what happens
  on unexpected exit (see [supervisor and workers](../supervisor-and-workers.md)).
- Cross-repo changes: providers merge first; the consumer branch carries a
  `Requires: <repo> <branch>` trailer.

## Language notes

### Python

Validate with `jsonschema` (supports 2020-12). `pydantic` models can export
JSON Schema, but if the schema file is the source of truth, generate models
with `datamodel-code-generator` instead.

### Rust

`serde_json` for messages; `jsonschema` crate to validate fixtures in tests;
`schemars` can derive schemas, or `typify` generates types from a schema.
`tokio::io::BufReader::lines` reads JSON lines.

### Swift

`Codable` structs for messages; generate them with `quicktype` from JSON
Schema, or hand-write and test them against fixtures. Validate fixtures in
tests with a schema validator run from the provider side or a script.

### C++

`nlohmann/json` for parsing and `json-schema-validator` (pboettch) for
validation in tests. For protobuf, use the generated classes and
`protoc`-checked `.proto` files.

### Dart (Flutter)

`json_serializable` or `freezed` for message classes. On desktop, spawn the
provider with `Process.start`; on mobile, prefer an in-process bridge or a
network service because child processes are restricted.

### TypeScript

Ajv validates JSON Schema 2020-12 (`ajv/dist/2020`). Generate types with
`json-schema-to-typescript`, or define with `zod` and export the schema if the
TypeScript side is the provider.

## Testing

- Schema lint and fixture validation in the provider's `just check`.
- Provider contract tests: feed request fixtures, validate actual responses.
- Consumer contract tests: decode response fixtures, validate built requests.
- Smoke test of the checked-out combination (see
  [multi-repo workspace](multi-repo-workspace.md)).
- A backward-compatibility test with the previous contract version's fixtures.

## Pitfalls

- Consumers editing their copy of the schema.
- Printing debug output on stdout and corrupting the stream.
- No version field until the first breaking change.
- Fixtures written once and never updated when the schema changes.

## Related

- [Contracts practice](../../practices/contracts.md)
- [Shared schema](shared-schema.md)
- [Client-server API](../client-server-api.md)
- [Supervisor and workers](../supervisor-and-workers.md)
