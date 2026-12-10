# Client-server API

Expose a capability as a service over HTTP, gRPC, or local IPC, with an
explicit, versioned API and a consistent error model.

## Use when / Avoid when

Use when:

- Several clients (apps, CLIs, other services, other languages) use the same
  capability.
- The capability must run in a different process, machine, or privilege level
  from its callers.
- A desktop app needs a long-running local daemon (indexer, model runner,
  device manager).

Avoid when:

- Caller and capability live in the same process and language. Call the
  library ([core library with front ends](core-library-with-frontends.md)).
- You need a cross-language call with very low latency on hot paths. Consider
  an [in-process bridge](composition/in-process-bridge.md).

## Structure

```mermaid
sequenceDiagram
    participant C as Client
    participant T as Transport (HTTP, gRPC, socket)
    participant H as Handler
    participant Core as Core library
    C->>T: request (version, request id, auth)
    T->>H: decoded request
    H->>H: validate input
    H->>Core: use case call
    Core-->>H: result or typed error
    H-->>T: response or error envelope
    T-->>C: response
```

The service is a front end over a core library. Handlers validate, call the
core, and map results and errors. Keep business logic out of handlers.

**Choosing a transport:**

| Transport | Good for | Notes |
| --- | --- | --- |
| HTTP + JSON (REST) | Public APIs, browsers, wide tooling | Describe with OpenAPI |
| gRPC (HTTP/2 + protobuf) | Service to service, streaming, many languages | Browsers need gRPC-Web or Connect |
| Local IPC (Unix socket, named pipe) | Desktop daemons, helpers | Same protocol options; OS file permissions for access |
| stdio JSON lines or JSON-RPC | Child processes, tools | Simple; one client per process |

## Boundaries and contracts

- The API definition (OpenAPI, `.proto`, or JSON Schema plus a doc) is the
  provider-owned contract. Keep it in the repo and generate code from it (see
  [shared schema](composition/shared-schema.md) and the
  [contracts practice](../practices/contracts.md)).
- **Versioning**: additive changes (new optional fields, new endpoints) are
  compatible. Removing or renaming fields, or changing meaning, is breaking and
  needs a new major version (`/v2/`, `package api.v2`). Breaking changes are an
  ASK decision.
- **Errors**: one envelope everywhere. For HTTP use RFC 9457 problem details
  (`type`, `title`, `status`, `detail`) with a stable machine-readable `code`.
  For gRPC use standard status codes plus `google.rpc` error details.
  Never return stack traces.
- **Idempotency**: `PUT` and `DELETE` are idempotent; for `POST` accept an
  idempotency key when clients may retry.
- **Timeouts and deadlines** on every call. Clients retry only idempotent
  operations, with backoff.
- **Security**: authenticate every non-local call; local sockets rely on file
  permissions. Bind to `127.0.0.1` by default, never `0.0.0.0` without an ASK.
- Paginate list endpoints from the start.

## Language notes

### Python

FastAPI (OpenAPI generated from Pydantic models) or Starlette for HTTP;
`grpcio` for gRPC. Clients: `httpx`. Serve with `uvicorn`. For local sockets,
`uvicorn --uds`.

### Rust

`axum` on `tokio` for HTTP; `tonic` for gRPC; `utoipa` to produce OpenAPI
from code. Clients: `reqwest`. `tokio::net::UnixListener` for local sockets;
`interprocess` crate for cross-platform local IPC including Windows named
pipes.

### Swift

Vapor or Hummingbird for HTTP servers; `grpc-swift` for gRPC;
`swift-openapi-generator` for OpenAPI clients and servers. On Apple platforms,
XPC is the native choice for local IPC between an app and its helpers.

### C++

gRPC C++ is mature. For HTTP, Boost.Beast, Drogon, or `cpp-httplib` for small
local services. Use protobuf or `nlohmann/json` for payloads. Plan Windows
named pipe support separately from Unix sockets.

### Dart (Flutter)

Flutter apps are usually clients: `package:http` or `dio`; `grpc` package for
gRPC; `openapi-generator` for typed clients. Dart servers can use `shelf`.

### TypeScript

Fastify or Express for HTTP; `@connectrpc/connect` or `@grpc/grpc-js` for
gRPC. Validate input with `zod` or generated validators. Generate clients from
OpenAPI with `openapi-typescript`. Node `net` supports Unix sockets and
Windows named pipes.

## Testing

- Handler tests with a fake core: validation, error mapping, status codes.
- Contract tests: the server's responses match the schema; client fixtures
  match the schema. Run on both sides.
- One end-to-end test that starts the real server on a random port or temp
  socket and calls it with the real client.
- Compatibility test: the previous client version still works against the new
  server.

## Pitfalls

- Exposing database rows as API objects.
- Inconsistent error shapes across endpoints.
- No version in the path or package until the first breaking change.
- Listening on all interfaces by accident.
- Chatty APIs that need many round trips for one screen.

## Related

- [Core library with front ends](core-library-with-frontends.md)
- [Process boundary contract](composition/process-boundary-contract.md)
- [Shared schema](composition/shared-schema.md)
- [Contracts practice](../practices/contracts.md)
