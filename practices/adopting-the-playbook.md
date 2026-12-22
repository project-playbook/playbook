# Adopting the playbook

Adopt practices one at a time, choosing REUSE, REFERENCE, or INSPIRE for
each, record the choices in `docs/standards.md`, and own your updates.

## Rule

Three adoption modes, chosen per practice:

| Mode | What you do | When |
| --- | --- | --- |
| REUSE | copy kit files into the project with `tools/kit.sh add` | the practice fits as is |
| REFERENCE | point to the practice at a pinned playbook tag in `AGENTS.md` | you follow it, with no files to copy or your own files |
| INSPIRE | adapt the idea in your own words and tooling | the idea fits, the details do not |

A practice may also be declined; record why.

`docs/standards.md` is the home for process choices and their reasons.
To change one, edit its row and the matching `AGENTS.md` rule in one unit
of work; the work file and commit carry the details. Do not record process
choices as ADRs ([decision-records](decision-records.md)).

`docs/standards.md` lists every practice the project considered:

```markdown
# Standards

Project Playbook: https://github.com/project-playbook/playbook at v0.1.0

| Practice | Mode | Version | Notes |
| --- | --- | --- | --- |
| branching | REUSE | v0.1.0 | no `next`; solo repository |
| commits | REUSE | v0.1.0 | |
| hosted-ci | INSPIRE | v0.1.0 | GitLab CI, same triggers |
| commit-signing | declined | v0.1.0 | shared CI identity cannot sign |
```

Kit files and `.kit.toml`:

- Kit files are copied, never referenced at runtime. The project owns its
  copies.
- `.kit.toml` at the root records the source, the playbook version, the
  layers, and the sha256 of each file as copied. Do not edit it by hand.
- Adapt copied files freely; resolve every `TODO(kit):` marker. Adaptation
  is detected later by comparing hashes.
- `just check` prints a non-blocking staleness warning, at most once a
  day, when a newer playbook tag exists. It is silent offline.

Updates (only when the project chooses):

```sh
just kit status                 # version, changed files, staleness
just kit update --to v0.2.0     # replace unchanged files, 3-way merge changed ones
just check
```

- Unchanged files are replaced. Changed files get a 3-way merge (old kit,
  new kit, project) with conflict markers left for review.
- Read the playbook `CHANGELOG.md` migration notes first. Update
  `docs/standards.md` versions in the same branch. An update is its own
  unit of work.
- The playbook never pushes changes into projects.

Feedback loop:

- When a project improves on a practice or finds a gap, send it back with
  the `promote-practice` skill or prompt: open an issue on the playbook
  first, then a pull request after discussion. Strip project-specific and
  private details.

## Why

Projects differ. Per-practice modes let a project take what fits without
an all-or-nothing choice, and the standards table makes those choices
visible to people and agents. Copying instead of referencing keeps
projects buildable without the playbook and lets them adapt freely; hashes
in `.kit.toml` keep updates safe by separating untouched files from
adapted ones. Pull-only updates respect each project's schedule. The
feedback loop is how the playbook stays grounded in real projects.

## Variations

- New projects can run the `playbook` skill in `new` mode; existing ones
  use `audit` mode and adopt gaps one at a time with a human.
- A project may REFERENCE everything at first and move to REUSE as it
  matures.
- Forks of the playbook work the same way; set `source` in `.kit.toml`.

## Adopt

- REUSE: `kit/common/docs/standards.md`, `kit/common/tools/kit.sh`,
  `kit/common/justfile` (`kit` recipe).
- REFERENCE: add to `AGENTS.md`:
  `Playbook choices are in docs/standards.md; follow them (Project
  Playbook practice adopting-the-playbook, vX.Y.Z).`
- INSPIRE: keep per-practice modes, a recorded version, and project-owned
  updates.

## Check

```sh
test -f docs/standards.md && test -f .kit.toml
just kit status
grep -rn 'TODO(kit):' --exclude-dir=.git . | head
```

Every row in `docs/standards.md` has a mode and version; the version
matches `.kit.toml`.

## Related

- [README](README.md)
- [agent-instructions](agent-instructions.md)
- [dependency-updates](dependency-updates.md)
- [releases-and-versioning](releases-and-versioning.md)
