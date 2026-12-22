# Working on Project Playbook

This repository is the playbook itself: practices, architecture patterns,
stack profiles, the copyable kit, agent skills, and copy-paste prompts.
Projects copy from it; it does not run inside them.

## Commands

```sh
just setup    # install git hooks (lefthook)
just check    # shellcheck, kit tests, privacy and link checks
just test     # kit tests only
just sample rust /tmp/s   # scaffold a sample project and check it
```

## Layout

| Path | Holds |
|---|---|
| `practices/` | One practice per file: Rule, Why, Variations, Adopt, Check, Related |
| `patterns/` | Language-neutral architecture patterns with per-language notes |
| `patterns/composition/` | How several stacks or repositories fit together |
| `profiles/` | One file per stack: official scaffolder, tooling, kit overlay |
| `kit/<layer>/` | Files copied into projects, at their destination path |
| `skills/` | Agent Skills: `playbook` (new, audit, update) and `promote-practice` |
| `prompts/` | The same workflows as prompts, for agents without skills |
| `tests/` | Tests for the kit scripts, using temporary repositories |
| `tools/` | Playbook maintenance: checks and sample-project generation |

## Rules

- Public and neutral. Never name a private project, person, account,
  employer, or email address. Use generic examples. `just check` scans for
  known private terms.
- The copyright name appears only in `LICENSE`.
- Never assume one operating system. Shell scripts run on bash 3.2 and pass
  `shellcheck`.
- Kit files are copied into other projects. A change to a kit file is a
  change for every adopter: add a `CHANGELOG.md` entry, and a migration note
  when adopters must do something.
- Pin exact tool versions in kit and profile files, with a
  `# renovate:` annotation where the format allows comments.
- Keep each practice and pattern in its file format (see an existing file).
  Explain why, not just what.
- Prefer official scaffolders over shipping files they already create.

## Branches and commits

- Branches follow [branching](practices/branching.md): `master` holds
  released content, tagged `vX.Y.Z`; `develop` is the next release; finished
  work collects in `next`.
- Work on `feature/<name>` from `develop`. When `just check` passes, merge it
  into `next` with `git merge --no-ff`; no need to ask. Never commit to,
  merge into or push `develop` or `master`: the maintainer moves `next` into
  `develop`, and `develop` into `master` for a release. No squash merges.
- Conventional Commits: `type(scope): summary`. Scopes are usually the top
  directory: `practices`, `patterns`, `profiles`, `kit`, `skills`, `prompts`.
- Ideas from projects arrive through the `promote-practice` skill as issues
  first. Discuss before opening a pull request.

## Versioning

SemVer for the whole playbook. A breaking kit change (renamed file, changed
script interface, removed recipe) is a major version once `1.0.0` is
released; before then it is a minor version with a migration note.
