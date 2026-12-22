# NEW: set up a new project

Goal: a new repository that builds, passes `just check`, carries the kit
files it needs, and records its decisions. Follow the steps in order. Do not
skip the confirmation points.

## 1. Ask for the requirements

Ask one topic at a time. Wait for each answer. Accept "not sure yet" and note
it as an open question; do not fill the gap yourself.

1. **Purpose.** What should the software do, and for whom? What is out of
   scope?
2. **Platforms.** Where must it run (Linux, macOS, Windows, iOS, Android,
   web, embedded)? Which ones are targets now, and which are later?
3. **Stacks.** Which languages or frameworks? Playbook profiles exist for
   python, rust, swift, cpp, flutter, and typescript. If the human has no
   preference, offer options with pros and cons for their platforms.
4. **Repository layout.** One repository, or several repositories in a
   workspace (multi-repo)? Explain the trade-off: one repo is simpler;
   multi-repo suits components with separate release cycles or owners.
5. **People.** Solo or team? This decides whether the `next` integration
   branch is useful (teams and agent-heavy work) or noise (small solo repos).
6. **Visibility.** Public or private? This affects license, CI cost (hosted
   macOS minutes are expensive on private repos), and security files.
7. **Releases.** How will it ship (library on a registry, app store, binary
   downloads, web deploy, internal only)? How often? Who signs or approves?

Also ask for the facts you will need later: project name, license, owner
name for the license line, and the remote URL if one exists. Never guess
these.

Summarize all answers in a short list and ask the human to confirm it.

## 2. Get the playbook

Follow [get-playbook.md](get-playbook.md). Note the tag; every later step
uses the same checkout (`$PLAYBOOK_DIR`).

## 3. Propose patterns

Read `patterns/README.md` and, if more than one stack or component is
involved, `patterns/composition/`. Propose one or two patterns that fit the
answers. For each, say:

- why it fits (link it to specific answers),
- what it costs,
- the closest alternative and why you rank it lower.

If no pattern fits, say so and suggest the simplest structure. The human
confirms or picks another. Do not continue until a pattern is confirmed.

## 4. Prepare the repository

Ask before each of these, and show the commands first:

- `git init` (if needed). Name the first branch `master`;
  create `develop` and `next` from it once it has a commit.
- An empty first commit on the default branch, for example
  `git commit --allow-empty -m "chore: initialize repository"`. Hooks are
  not installed yet, so this is the only commit made outside a feature
  branch.
- For teams using Git Flow: create `develop` from the default branch. For
  small solo repos the human may skip `develop` and `next`.
- Create the working branch: `git switch -c feature/project-setup`.

## 5. Run the official scaffolders

For each stack, open `profiles/<stack>.md` in the playbook checkout and run
its scaffolder commands exactly (for example `uv init`, `cargo new`,
`swift package init`, `flutter create`, `npm create vite`, or the CMake
skeleton). Place each stack where the confirmed pattern says (repo root or a
subdirectory). If a profile command fails, stop and show the error.

Add the stack-specific ignore lines the profile lists, if the scaffolder did
not already create them. There is one `.gitignore` at the root.

Commit: `chore: scaffold <stack> project with <tool>` (one commit per stack).

## 6. Copy the kit

From the project root:

```bash
bash "$PLAYBOOK_DIR/kit/common/tools/kit.sh" add common <stacks...> \
  --from "$PLAYBOOK_DIR"
```

Add `multi-repo` to the layer list only if the human chose a multi-repo
workspace. `kit.sh add` never overwrites existing files; it reports the ones
it skipped and records the copied files with their hashes in `.kit.toml`.
For each skipped file, show the human the difference and merge by hand only
with their approval.

Commit: `build(kit): add playbook kit <tag> (<layers>)`.

## 7. Adapt the kit files

Find every marker:

```bash
git grep -n "TODO(kit):"
```

Resolve them one file at a time. Each marker says what to fill in. Use only
the human's answers from step 1; if an answer is missing, ask. Typical
items:

- `AGENTS.md`: project name, commands, layout, ASK list. Keep it under 150
  lines and command-first. `CLAUDE.md` contains only `@AGENTS.md`.
- `PROJECT_CONTEXT.md`: intent, non-goals, maturity, architecture summary,
  constraints, validation. No generic filler text; leave a short
  "Open questions" list instead of guessing.
- `tools/hooks/config.sh`: protected branches; set `INTEGRATION_BRANCH=""`
  if the human chose not to use `next`.
- CI workflows: keep only the stacks and platforms that are targets now.

Remove each marker once resolved. Commit:
`docs: adapt agent instructions and project context`, plus one commit per
other logical group (for example `ci: configure checks for <stack>`).

## 8. Set up and check

```bash
just setup
just check
```

`just check` must pass. Parts the host cannot run are reported as skipped;
tell the human which ones and why. If a check fails, fix the cause (with
approval if it changes a decision); never disable the check to get green.

## 9. Record the decisions

- Write `docs/standards.md` as described in
  [standards-file.md](standards-file.md). One row per practice in
  `practices/README.md`: REUSE for practices whose kit files you copied,
  and ask the human about the rest (REFERENCE, INSPIRE, or DECLINED).
- If a durable technical choice was made (the architecture pattern, the
  stack, the multi-repo layout), create an ADR with `just adr new "<title>"`. Write the
  context, options, and decision from the conversation. Leave the status as
  Proposed and ask the human to accept it. Process choices (branching,
  review, planning) stay in `docs/standards.md` and `AGENTS.md`, not ADRs.
- If the project uses work files, record this setup with
  `just work new project-setup` and fill in Goal, Decisions, and Progress.

Commit: `docs: record playbook standards and initial decisions`.

## 10. Hand over

Tell the human, in plain words:

- what was created and which pattern and stacks were used,
- which checks ran and which were skipped,
- open questions you could not resolve,
- the branch name and commits to review,
- the next step: push the feature branch and open a pull request. Ask before
  pushing; never push to or merge into a protected branch without asking.

Delete `$PLAYBOOK_DIR`.
