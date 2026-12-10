# UPDATE: move kit files to a newer playbook version

Goal: the project's copied kit files match a newer playbook tag, local
adaptations are kept, and `just check` passes. The project decides when to
update; the playbook never pushes changes.

## 1. See where the project stands

```bash
bash tools/kit.sh status
```

It reports the recorded version (from `.kit.toml`), the files changed in the
project since they were copied (by hash), and whether a newer tag exists.
Show the result to the human. The working tree must be clean; if it is not,
stop and ask.

## 2. Choose the target version

The default is the latest tag (see [get-playbook.md](get-playbook.md) for the
`git ls-remote` command). The human may choose another tag. Jumping several
versions is fine; the migration notes of each are read in step 3.

## 3. Read the migration notes

Read `CHANGELOG.md` at the target tag, for example:

```bash
curl -fsSL \
  "https://raw.githubusercontent.com/project-playbook/playbook/<target>/CHANGELOG.md"
```

Collect every release after the recorded version up to and including the
target. Summarize for the human, in plain words:

- changes to kit files the project uses (check `layers` in `.kit.toml`),
- migration notes: manual steps, renamed or removed files, new
  `TODO(kit):` markers, new tool versions,
- anything that touches hooks, CI, releases, or security (these are ASK
  items).

Ask whether to continue.

## 4. Update on a feature branch

```bash
git switch -c feature/kit-<target>
bash tools/kit.sh update --to <target>
```

`kit.sh update` replaces files the project has not changed, runs a 3-way
merge (old kit, new kit, project) on files it has changed, and updates
`.kit.toml`. Read its report.

## 5. Resolve conflicts

Find conflict markers:

```bash
git grep -n -e '^<<<<<<< ' -e '^>>>>>>> '
```

For each conflict, explain both sides and why each exists. Resolve trivial
ones yourself (whitespace, a version bump next to an unrelated local edit)
and say what you did. For anything else, propose a resolution and wait for
the human. Keep the project's intentional adaptations unless the human
decides otherwise.

Then apply the migration notes from step 3 and resolve any new `TODO(kit):`
markers (`git grep -n "TODO(kit):"`) with facts from the project or answers
from the human.

## 6. Check

```bash
just setup
just check
```

`just setup` reinstalls hooks in case they changed. `just check` must pass;
report skipped parts.

## 7. Record and commit

- In `docs/standards.md`, update the playbook version in the header and in
  the Version column of rows confirmed for the new tag. Add rows for any new
  practice and ask the human how to adopt it (one at a time).
- Commit: `chore(kit): update playbook kit to <target>`. Put the list of
  merged files and manual migration steps in the commit body.

Hand over the branch for review. Changes to hooks, CI, release, or security
files should go through a pull request (ASK), not a direct merge. Never
merge into or push a protected branch without asking.
