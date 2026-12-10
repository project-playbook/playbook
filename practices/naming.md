# Naming

Choose short, intentional, consistent names: kebab-case repositories, and
the same name for a thing across packages, binaries, and configuration.

## Rule

Repositories:

- Lowercase kebab-case: `example-cli`, `render-core`, `workflow-service`.
- Short and specific. Say what it is, not how it feels: avoid `utils`,
  `stuff`, `new-project`, `test2`.
- No numbers unless they carry meaning (`http2-proxy`), no dates, no
  random suffixes.

One name per thing:

- A component keeps one base name across the repository, package, binary,
  config file, environment-variable prefix, and log prefix, adjusted only
  to each ecosystem's rules:

| Place | Example |
| --- | --- |
| Repository | `render-core` |
| Rust crate / Python package | `render-core` / `render_core` |
| Binary | `render-core` |
| Config file | `render-core.toml` |
| Env prefix | `RENDER_CORE_` |

- Follow each language's conventions inside code (for example `snake_case`
  in Python and Rust, `camelCase` in TypeScript and Swift members,
  `PascalCase` for types). Language profiles and formatters decide the
  details.
- Names explain meaning; avoid abbreviations except well-known ones
  (`id`, `url`, `cli`).

Scopes:

- Keep brand, product, organisation, personal account, and environment
  names in separate scopes. Do not mix them in one name (for example a
  product name plus a personal handle plus `dev`), unless the project
  documents that convention.
- Environment names (`dev`, `staging`) belong in configuration, not in
  repository or package names, except for repositories that are about an
  environment.
- Branch names: `feature/<name>`, `release/x.y.z`, `hotfix/x.y.z`, with
  `<name>` in kebab-case matching the work file directory.

## Why

Consistent names let people and agents find things by guessing, and keep
search, imports, and logs predictable. Agents in particular pattern-match
on names; one name per thing prevents them inventing a second. Mixed scopes
make names fragile: a product renamed, a repository moved to another
account, or an environment retired forces renames everywhere.

## Variations

- Ecosystems with different rules win inside their scope: Swift packages
  often use `PascalCase` module names; Python import names use
  underscores.
- Organisations may add a short, stable prefix to all repositories; apply
  it everywhere or nowhere.
- Renaming is a breaking change for consumers. Treat renames of packages,
  binaries, or config keys as ASK and note them in the changelog.

## Adopt

- REUSE: none; naming is applied when creating a project.
- REFERENCE: add to `AGENTS.md`:
  `Names follow Project Playbook practice naming (vX.Y.Z).`
- INSPIRE: keep kebab-case repositories, one base name per component, and
  separate scopes.

## Check

```sh
basename "$(git rev-parse --show-toplevel)" | grep -E '^[a-z0-9]+(-[a-z0-9]+)*$'
```

List the package, binary, and config names; they share one base name.
Branch names match work file directories.

## Related

- [project-readme](project-readme.md)
- [branching](branching.md)
- [work-files](work-files.md)
- [releases-and-versioning](releases-and-versioning.md)
