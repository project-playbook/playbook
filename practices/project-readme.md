# README

Make the README the entry point that tells a stranger what the project is,
whether it works, and how to start, in a few minutes.

## Rule

A README answers, in this order:

1. What this is, in one or two sentences.
2. Why it exists and what problem it solves.
3. Status: maturity, supported platforms, what works and what does not.
4. Quick start: install or build, then run, in as few commands as
   possible. Commands must work as written on every supported platform, or
   be labelled.
5. Usage: one or two real examples.
6. Proof that it works: CLI output, a screenshot, a short video, rendered
   output, or a benchmark, as fits the project.
7. Architecture in a sentence or a small diagram, linking to
   `docs/architecture/`, if the project has more than one part.
8. How to contribute or develop: link to `AGENTS.md` and `just setup` /
   `just check`.
9. License.

Keep it an entry point, not the full documentation. Link to `docs/` for
depth. Keep setup friction low: say which prerequisites are required and
which are optional, and never make an optional tool block the default
build.

Skeleton:

````markdown
# example-cli

Export local data to CSV and JSON.

Status: alpha. macOS and Linux; Windows untested.

## Quick start

```sh
cargo install --path .
example-cli export --csv data.db > out.csv
```

## Example

(command and real output, or a screenshot)

## Development

See `AGENTS.md`. Run `just check` before pushing.

## License

MIT
````

## Why

The README is the first thing people, search engines, and agents read. If
it does not say what the project is and how to run it, readers leave or
guess. A status line sets expectations honestly. Proof of function shows
the project exists and works today, which matters more than any claim.
Keeping depth in `docs/` stops the README from going stale in ten places.

## Variations

- Libraries replace "Quick start" with "Install" and a minimal code
  sample.
- Private or internal repositories may be shorter, but still answer 1, 3,
  and 4.
- Monorepos keep a top-level README that maps the packages, and a short
  README per package.

## Adopt

- REUSE: no kit file; write the README from the project's own facts, using
  the skeleton.
- REFERENCE: add to `AGENTS.md`:
  `Keep README.md current per Project Playbook practice project-readme (vX.Y.Z).`
- INSPIRE: keep the question order, a status line, a working quick start,
  and proof.

## Check

- A fresh clone followed only by the README quick start builds and runs.
- The README has a status line and a license section.
- Every link in the README resolves.

## Related

- [project-context](project-context.md)
- [repository-visibility](repository-visibility.md)
- [architecture-docs](architecture-docs.md)
- [naming](naming.md)
