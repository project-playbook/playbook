---
name: playbook
description: Applies Project Playbook to a software repository in one of three modes. NEW sets up a new project (requirements, architecture pattern, official scaffolders, kit files, docs/standards.md). AUDIT compares an existing project with the playbook practices and walks through the gaps one at a time. UPDATE moves the copied kit files to a newer playbook version with a 3-way merge. Use when the user wants to start a project with the playbook, check a project against it, adopt a practice, or update kit files recorded in .kit.toml.
license: MIT
compatibility: Needs git and bash (macOS, Linux, or Windows with Git Bash), network access to github.com, and just. The gh CLI is optional.
metadata:
  source: https://github.com/project-playbook/playbook
---

# Project Playbook

Project Playbook is a versioned set of practices, architecture patterns, stack
profiles, and a copyable kit. Projects choose per practice whether to REUSE
(copy kit files), REFERENCE (point to a pinned playbook tag), or INSPIRE
(adapt the idea). Each project records its choices in `docs/standards.md`.

The playbook lives at `https://github.com/project-playbook/playbook`. Always
work from a tagged version (`vX.Y.Z`), never from a branch.

## Choose the mode

Look at the project root, then pick one mode and tell the human which one and
why. The human can override it.

| What you find | Mode |
| --- | --- |
| No `.kit.toml`, and the directory is empty or a new repo with no real code | NEW |
| No `.kit.toml`, and an existing project with code or history | AUDIT |
| `.kit.toml` present | UPDATE (or AUDIT if the human asks for a review) |

Then read the matching reference file and follow it step by step:

- NEW: [references/new.md](references/new.md)
- AUDIT: [references/audit.md](references/audit.md)
- UPDATE: [references/update.md](references/update.md)

All modes use [references/get-playbook.md](references/get-playbook.md) to get
the playbook at a tag, and
[references/standards-file.md](references/standards-file.md) for the
`docs/standards.md` format.

## Rules for every mode

- Explain in plain words. Short sentences. Say why, not only what.
- Ask one question or present one decision at a time. Wait for the answer.
- Never preset the human's choices. Offer options with pros, cons, and your
  recommendation, then let the human decide.
- Never invent facts: names, licenses, owners, URLs, versions, platforms, or
  policies. When a fact is missing, ask.
- Prefer the official scaffolders named in `profiles/<stack>.md` over writing
  project skeletons by hand.
- Never assume macOS. Commands and scripts must work on Linux and on Windows
  with Git Bash too.
- Keep `AGENTS.md` under 150 lines. It is the single source of agent
  instructions; `CLAUDE.md` holds only the line `@AGENTS.md`.
- Work on a feature branch (`feature/<name>`). Commit in logical steps using
  Conventional Commits. Never commit to, merge into, or push `main`,
  `master`, `develop`, or `next` without asking first.
- Nothing changes in an existing project until the human approves it.
- If a step fails, stop, show the error, and explain the options. Do not
  work around a failing check or hook.

## Done means

- `just check` passes (skipped parts are reported, not hidden).
- No `TODO(kit):` markers are left, unless the human chose to keep one.
- `docs/standards.md` lists every practice decision and the playbook version.
- Work is committed on a feature branch, and the human knows what to review.
