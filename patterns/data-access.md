# Data access

Hide storage behind repositories or gateways shaped by the domain, evolve the
schema with versioned migrations, and test logic with fakes that behave like
the real store.

## Use when / Avoid when

Use when:

- The application stores data in a database, files, or a remote API and the
  business logic should not depend on which.
- Tests of business logic should run without a database.
- The schema will change over the life of the project (almost always).

Avoid when:

- The program is a reporting or analytics tool whose job is writing queries.
  Keep SQL visible; wrap only the connection.
- A thin repository would just mirror an ORM method for method. Use the ORM
  directly inside the infrastructure layer and test against a real database.

## Structure

```mermaid
flowchart LR
    UC["Use case"] --> REPO["OrderRepository (port)"]
    SQL["SqlOrderRepository"] -. implements .-> REPO
    FAKE["InMemoryOrderRepository"] -. implements .-> REPO
    SQL --> DB[("Database")]
    MIG["migrations/0001_init.sql ..."] --> DB
    GW["PaymentGateway (port)"]
    UC --> GW
    HTTPGW["HttpPaymentGateway"] -. implements .-> GW
```

- A **repository** gives collection-like access to aggregates:
  `get(id)`, `add(order)`, `find_open_for(customer)`. Methods are named for
  domain needs, not tables.
- A **gateway** wraps an external system (payment API, file store) behind a
  domain-shaped interface.
- A **unit of work** (transaction) is owned by the application layer, not by
  individual repository methods.
- **Migrations** are ordered, immutable files checked into the repo. Each one
  runs once per database, recorded in a schema version table.

```text
src/app/domain/order.*            entity
src/app/application/ports.*       OrderRepository interface
src/app/infrastructure/sql_orders.* real implementation
tests/fakes/in_memory_orders.*    fake
migrations/0001_init.sql
migrations/0002_add_order_status.sql
```

## Boundaries and contracts

- Repositories return domain objects or plain data, never ORM rows or cursors.
- Storage errors are mapped to a few domain-level errors (`NotFound`,
  `Conflict`, `Unavailable`).
- Never edit a migration that has shipped. Write a new one.
- Destructive or data-moving migrations are user-data changes and need an ASK.
  Prefer expand-then-contract: add the new column, backfill, switch reads,
  then drop the old one in a later release.
- Keep one schema owner per database. Other modules or services use its API,
  not its tables.

## Language notes

### Python

SQLAlchemy 2.x (Core or ORM) with Alembic migrations, or plain `sqlite3` for
small tools. Define the repository as a `Protocol`. Async: SQLAlchemy asyncio
extension or `asyncpg`.

### Rust

`sqlx` (compile-time checked SQL, built-in migrations via `sqlx::migrate!`),
Diesel (typed query builder with migrations), or `rusqlite` for SQLite.
`refinery` is a standalone migration runner. Repository is a trait; the fake
is a struct wrapping a `HashMap` behind a `Mutex`.

### Swift

GRDB (SQLite with `DatabaseMigrator`) is portable to Linux. SwiftData and Core
Data are Apple-only. Server side: Fluent (Vapor) with its migrations. Define
the repository as a protocol.

### C++

SQLite through its C API or a wrapper such as SQLiteCpp; `libpqxx` for
PostgreSQL. Migrations are usually plain SQL files applied by a small runner
that checks `PRAGMA user_version` or a version table.

### Dart (Flutter)

`drift` (typed SQLite with schema versioning and migration helpers) or
`sqflite` for mobile. Define the repository as an abstract class so widgets
and state management use fakes in tests.

### TypeScript

Kysely (typed query builder with migrations), Drizzle (schema in TypeScript
plus `drizzle-kit` migrations), or Prisma (schema file and generated client).
Repository is an `interface`; the fake is a `Map`.

## Testing

- **Fakes, not mocks**: an in-memory repository with real behaviour (unique
  keys, not-found errors). Mocks that only assert calls break on refactors.
- **Repository contract tests**: one test suite run against both the fake and
  the real implementation, so the fake cannot drift.
- Real-store tests use a temporary SQLite file or a disposable database
  (Testcontainers) and run all migrations from zero.
- A migration test: migrate an older fixture database to the latest version
  and check the data.

## Pitfalls

- Generic `Repository<T>` with `find_by(any_query)`, which leaks storage
  shape back into the domain.
- N+1 queries hidden behind innocent repository methods.
- Transactions opened inside repository methods, so use cases cannot combine
  them.
- Schema changes made by hand in one environment.

## Related

- [Ports and adapters](ports-and-adapters.md)
- [Layered](layered.md)
- [Modular monolith](modular-monolith.md)
- [State machine](state-machine.md)
