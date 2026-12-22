# New project

## When to use

You are starting a new project in an empty directory or a fresh repository
and want the playbook's practices, kit, and checks from day one. Paste the
block below into your agent. Optionally describe your idea on the last line.

```text
Set up a new software project in the current directory using Project
Playbook (https://github.com/project-playbook/playbook).

Rules for the whole task:
- Explain in plain, short sentences, and say why.
- Ask one question or present one decision at a time, then wait.
- Never preset my choices: give options with pros, cons, and your
  recommendation, and let me decide.
- Never invent facts (names, license, owner, URLs, versions, platforms). Ask.
- Prefer official scaffolders over hand-written skeletons.
- Never assume macOS; everything must also work on Linux and on Windows with
  Git Bash.
- Keep AGENTS.md under 150 lines; CLAUDE.md contains only "@AGENTS.md".
- Work on a feature branch with Conventional Commits. Never commit to, merge
  into, or push main, master, develop, or next without asking me first.
- If a step fails, stop, show the error, and explain the options.

Steps:
1. Requirements. Ask me, one topic at a time: purpose and non-goals;
   target platforms (now and later); stacks (the playbook has profiles for
   python, rust, swift, cpp, flutter, typescript); single repo or multi-repo
   workspace; solo or team; public or private; how and how often it will be
   released. Also ask the project name, license, license owner, and remote
   URL. Summarize my answers and ask me to confirm.
2. Get the playbook at a tag. Find the latest tag with:
   git ls-remote --tags --refs --sort=-v:refname https://github.com/project-playbook/playbook 'v*' | head -n 1
   Show it to me. Then shallow clone it into a temporary directory outside
   this project:
   PLAYBOOK_DIR="$(mktemp -d)"; git clone --depth 1 --branch <tag> https://github.com/project-playbook/playbook "$PLAYBOOK_DIR"
   Never use a branch instead of a tag.
3. Patterns. Read patterns/README.md and, for several stacks or components,
   patterns/composition/. Propose one or two patterns, each with why it fits
   my answers, its cost, and the closest alternative. Wait for my choice.
4. Repository. With my approval: git init (I choose main or master), an
   empty first commit "chore: initialize repository", a develop branch if we
   use Git Flow (small solo repos may skip develop and next), then
   git switch -c feature/project-setup.
5. Scaffold. For each stack, run the official scaffolder commands from
   profiles/<stack>.md exactly, placed where the chosen pattern says. Add
   the stack ignore lines the profile lists. Commit per stack, e.g.
   "chore: scaffold python project with uv".
6. Kit. From the project root run:
   bash "$PLAYBOOK_DIR/kit/common/tools/kit.sh" add common <stacks...> --from "$PLAYBOOK_DIR"
   Add the layer multi-repo only for a multi-repo workspace. It never
   overwrites existing files and records copied files in .kit.toml. Show me
   any skipped files. Commit "build(kit): add playbook kit <tag> (<layers>)".
7. Adapt. Resolve every "TODO(kit):" marker (git grep -n "TODO(kit):") using
   only my answers; ask when something is missing. Fill AGENTS.md
   (command-first), PROJECT_CONTEXT.md (intent, non-goals, maturity,
   architecture, constraints, validation; no generic filler), and
   tools/hooks/config.sh (set INTEGRATION_BRANCH="" if we skip next). Commit
   in logical groups.
8. Run "just setup" and "just check". just check must pass; tell me which
   parts were skipped and why. Never disable a check to get green.
9. Write docs/standards.md: a header naming the playbook version, then a
   table "Practice | Mode | Version | Notes" with one row per practice in
   practices/README.md. Mode is REUSE (kit copied), REFERENCE (follow the
   practice at the pinned tag), INSPIRE (adapted; say how), or DECLINED (say
   why). Ask me about every practice you did not copy. If we made a durable
   technical choice (pattern, stack, multi-repo), create an ADR with
   just adr new "<title>", status Proposed; I decide whether to accept it. Process
   choices stay in docs/standards.md and AGENTS.md, not ADRs.
   Commit "docs: record playbook standards and initial decisions".
10. Hand over: what was created, checks run and skipped, open questions, the
   branch and commits to review. Ask before pushing. Delete $PLAYBOOK_DIR.

My idea (optional):
```
