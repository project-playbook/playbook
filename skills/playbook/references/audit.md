# AUDIT: compare an existing project with the playbook

Goal: an honest gap list, decided one item at a time by the human, recorded
in `docs/standards.md`. Nothing in the project changes without approval.

## 1. Understand the project first

Read, if present: `AGENTS.md`, `CLAUDE.md`, `README.md`,
`PROJECT_CONTEXT.md`, `CONTRIBUTING.md`, `docs/` (especially decisions and
architecture), build files, CI workflows, git hooks configuration, and the
branch list (`git branch -a`). Note the stacks, platforms, and how work flows
today.

Write a five-line summary of the project and ask the human to correct it.
The audit is only as good as this understanding.

## 2. Get the playbook

Follow [get-playbook.md](get-playbook.md). If the project already has
`docs/standards.md`, use its recorded version unless the human wants a newer
one.

## 3. Build the gap list

For each practice in `practices/README.md`, read its `## Check` section and
check the project. Classify it:

| Status | Meaning |
| --- | --- |
| have | The project does this, in the playbook's way or an equivalent one |
| partial | Some of it is in place; say what is missing |
| missing | Not in place |
| intentionally different | The project does it another way on purpose (a documented decision, or the human says so) |

Show the full list as a table (practice, status, one-line evidence). Evidence
is a file path, a command result, or "not found". Do not guess.

## 4. Go through the gaps one at a time

Ask the human which order they prefer; suggest starting with the cheapest,
highest-value gap (often secrets scanning, commit hooks, or `AGENTS.md`). For
each `partial` or `missing` practice:

1. Explain the practice and why it exists, in two or three sentences.
2. Give the options: REUSE the kit files, REFERENCE the practice, INSPIRE an
   adapted version, or DECLINE.
3. List pros and cons for this project, and give your recommendation.
4. Wait for the decision. Then move to the next gap.

Keep a running list of decisions. Do not apply anything yet unless the human
asks to apply each item right after deciding it.

## 5. Apply the approved changes

Create a branch first: `git switch -c feature/adopt-playbook` (ask about the
name and the base branch).

To copy kit files, run from the project root:

```bash
bash "$PLAYBOOK_DIR/kit/common/tools/kit.sh" add <layers...> \
  --from "$PLAYBOOK_DIR"
```

Use only the layers the human approved (`common`, a stack, `multi-repo`).
`kit.sh add` skips files that already exist. For each skipped file that the
human wants to adopt, show both versions and propose a merged version by
hand; apply it only after approval. Afterwards run
`bash tools/kit.sh status` and tell the human which files the kit tracks.

If a kit layer would bring many files the human did not approve, copy the
layer and then remove the unapproved files before committing, or adopt them
as INSPIRE by hand instead. Explain which you chose.

Resolve every new `TODO(kit):` marker (`git grep -n "TODO(kit):"`) from
facts in the project or answers from the human. Never invent facts.

Commit in logical steps with Conventional Commits, for example
`build(kit): add playbook kit <tag> (common)`,
`ci: add secret scanning hook`, `docs: add agent instructions`.

## 6. Check

```bash
just setup
just check
```

If the project had no `justfile` before, explain what `just` is and how to
install it, and ask before adding it. Existing checks must still pass. Report
skipped parts.

## 7. Record the outcome

Write or update `docs/standards.md` (see
[standards-file.md](standards-file.md)). Every practice gets a row, including
`intentionally different` ones (mode INSPIRE or DECLINED, with the reason the
human gave). Process choices end there, with their reasons; they are not
ADRs. Create a Proposed ADR only for a durable product or technical
decision. If existing ADRs record process choices, discuss their treatment
with the maintainer. With approval, move rules to `AGENTS.md` and reasons to
`docs/standards.md`, and remove process-only records; do not create another
process ADR to supersede them. Preserve genuine product or technical
decisions and follow the project's accepted-ADR policy.

Commit: `docs: record playbook audit outcome`. Then hand over: decisions
made, files changed, checks run and skipped, open items, and the branch to
review. Ask before pushing or merging into a protected branch. Delete
`$PLAYBOOK_DIR`.
