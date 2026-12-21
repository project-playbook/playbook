# Audit a project

## When to use

You have an existing project that does not use the playbook yet (no
`.kit.toml`), or you want a fresh review of one that does. The agent compares
the project with each practice and goes through the gaps with you. It changes
nothing without your approval.

```text
Audit the project in the current directory against Project Playbook
(https://github.com/project-playbook/playbook).

Rules for the whole task:
- Explain in plain, short sentences, and say why.
- One question or decision at a time; wait for my answer.
- Never preset my choices: give options with pros, cons, and your
  recommendation.
- Never invent facts. Evidence is a file path, a command result, or "not
  found". Ask when unsure.
- Change nothing until I approve it.
- Never assume macOS; everything must also work on Linux and on Windows with
  Git Bash.
- Keep AGENTS.md under 150 lines; CLAUDE.md contains only "@AGENTS.md".
- Work on a feature branch with Conventional Commits. Never commit to, merge
  into, or push main, master, develop, or next without asking me first.

Steps:
1. Understand the project. Read AGENTS.md, CLAUDE.md, README.md,
   PROJECT_CONTEXT.md, CONTRIBUTING.md, docs/, build files, CI workflows,
   hook configuration, and the branch list. Give me a five-line summary and
   let me correct it.
2. Get the playbook at a tag. If docs/standards.md exists, use its recorded
   version unless I want newer. Otherwise find the latest tag:
   git ls-remote --tags --refs --sort=-v:refname https://github.com/project-playbook/playbook 'v*' | head -n 1
   Shallow clone it into a temporary directory outside the project:
   PLAYBOOK_DIR="$(mktemp -d)"; git clone --depth 1 --branch <tag> https://github.com/project-playbook/playbook "$PLAYBOOK_DIR"
3. Gap list. For each practice in practices/README.md, use its "Check"
   section and classify the project as: have, partial (say what is missing),
   missing, or intentionally different. Show a table: practice, status,
   one-line evidence.
4. Gaps one at a time, in an order I agree to. For each partial or missing
   practice: explain it and why it exists; give the options REUSE (copy kit
   files), REFERENCE (follow the practice at the pinned tag), INSPIRE (adapt
   the idea), or DECLINE; list pros and cons for this project; recommend
   one; wait for my decision.
5. Apply only what I approved, on a feature branch (ask me the name). To copy
   kit files run from the project root:
   bash "$PLAYBOOK_DIR/kit/common/tools/kit.sh" add <approved layers> --from "$PLAYBOOK_DIR"
   It skips existing files. For skipped files I want to adopt, show both
   versions and propose a hand merge; apply only after I approve. Remove
   copied files I did not approve. Resolve new "TODO(kit):" markers from
   project facts or my answers. Commit in logical steps.
6. Run "just setup" and "just check" (ask before introducing just if the
   project has no justfile). Existing checks must still pass; report skipped
   parts.
7. Record the outcome in docs/standards.md: a header naming the playbook
   version and a table "Practice | Mode | Version | Notes" with one row per
   practice (REUSE, REFERENCE, INSPIRE, or DECLINED, with my reason). Process
   choices end there, not in ADRs. Create an ADR with status Proposed only
   for a durable product or technical decision; I decide whether to accept
   it. Commit "docs: record playbook audit outcome".
8. Hand over: decisions, files changed, checks run and skipped, open items,
   the branch to review. Ask before pushing. Delete $PLAYBOOK_DIR.
```
