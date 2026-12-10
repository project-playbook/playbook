# Contracts

Give every boundary between components one versioned contract, owned by
the provider, with a schema, fixtures, and tests on both sides.

## Rule

- A boundary is anywhere two separately built or released parts talk: IPC,
  CLI output another program parses, a network protocol, a plugin or module
  manifest, a file format, a public library API.
- Each boundary has exactly one contract, owned by the providing side:

```text
docs/contracts/
  <name>.md                 what, who provides, who consumes, version, rules
  <name>.schema.json        JSON Schema for messages or documents
  fixtures/<name>/*.json    valid and invalid examples
```

- The contract document states: purpose, provider, consumers, transport,
  message or format definitions, error behavior, version, compatibility
  rules, and a change log.
- Tests on both sides:
  - Provider: its real output validates against the schema and matches the
    fixtures.
  - Consumer: it parses every valid fixture and rejects every invalid one
    gracefully.
- Versioning: the contract carries a version (for example `1.2`). Additive,
  optional changes bump the minor version. Removing or changing meaning
  bumps the major version.
- A breaking change is ASK work. Prefer adding a new field or message over
  changing an existing one.
- Consumers that live in other repositories copy or pin the provider's
  fixtures at a released version.
- A smoke test runs a real combination of components end to end (for
  example `just smoke`). It catches what contract tests miss: startup,
  configuration, timing.

## Why

When a change on one side silently breaks the other, end-to-end failures
show up late and do not say which side is wrong. A contract with fixtures
turns that into a fast, local test failure on the side that changed.
Provider ownership gives each contract one place to change and one team
accountable for compatibility. Making breaking changes ASK puts a human in
front of the one kind of change that ripples across repositories.

## Variations

- Use the schema language your boundary already has: Protocol Buffers,
  OpenAPI, GraphQL SDL, or a typed public API. Keep fixtures and two-sided
  tests either way.
- Library APIs can use API-diff tools (for example `cargo-semver-checks`,
  `api-extractor`) instead of JSON fixtures.
- Inside a single repository with one build, a shared type may replace
  fixtures; still document the boundary.
- Start with an inventory: list the boundaries, then add contracts one at
  a time, highest risk first.

## Adopt

- REUSE: none yet; create `docs/contracts/` by hand. The pull request
  template's ASK field covers breaking changes
  (`kit/common/.github/pull_request_template.md`).
- REFERENCE: add to `AGENTS.md`:
  `Boundaries have provider-owned contracts in docs/contracts/; breaking
  changes are ASK (Project Playbook practice contracts, vX.Y.Z).`
- INSPIRE: keep one contract per boundary, provider ownership, fixtures
  tested on both sides, and versioning.

## Check

```sh
ls docs/contracts/
```

- Every boundary in `docs/architecture/overview.md` links to a contract.
- Provider and consumer test suites both reference the fixtures.
- The smoke test passes for the current combination.

## Related

- [show-and-ask](show-and-ask.md)
- [architecture-docs](architecture-docs.md)
- [multi-repo-workspace](multi-repo-workspace.md)
- [releases-and-versioning](releases-and-versioning.md)
