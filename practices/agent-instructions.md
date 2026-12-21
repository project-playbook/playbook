# Agent instructions

Keep one short, command-first `AGENTS.md` as the single source of
instructions for every coding agent and every human contributor.

## Rule

- `AGENTS.md` at the repository root is the canonical instruction file.
- `CLAUDE.md` contains exactly one line, `@AGENTS.md`, so Claude Code imports
  the same file. Do not keep a second copy of the rules anywhere.
- Keep `AGENTS.md` under about 150 lines. `just check` warns above 150.
- Start with commands, not prose: how to set up, check, format, and start a
  unit of work.
- Put rules an agent must follow on every task in `AGENTS.md`. Put
  explanations, history, and reference material in `docs/` and link to it.
- Write rules as short, direct sentences with the reason when it is not
  obvious. Prefer "Never commit on `develop`; hooks block it." over a
  paragraph.

What belongs in `AGENTS.md`:

- Where to read first (`PROJECT_CONTEXT.md`, `docs/context.md`,
  `docs/work/STATUS.md`).
- Setup and check commands.
- Where changes go and which files are owned elsewhere.
- Branch, commit, SHOW/ASK, planning, and work-file rules.
- Hard constraints (platforms, ADRs that must be followed).

What belongs in `docs/` instead:

- Architecture explanations and diagrams (`docs/architecture/`).
- Decision rationale (`docs/decisions/`).
- Release procedures, long how-tos, background.

One home for each kind of knowledge. Each fact is edited in exactly one
place; every other place links to it, or is generated from it and checked.

| Knowledge | Home |
| --- | --- |
| Rules for how we work | `AGENTS.md` |
| Which practices are adopted, how, and why | `docs/standards.md` ([adopting-the-playbook](adopting-the-playbook.md)) |
| Product and technical decisions, with reasons | ADRs ([decision-records](decision-records.md)) |
| Long procedures | `docs/` pages and skills |
| Rules shared by several repositories | one source in the workspace ([multi-repo-workspace](multi-repo-workspace.md)) |

- Skills, `PROJECT_CONTEXT.md`, READMEs, and `docs/` link to the
  `AGENTS.md` section for a rule. They do not restate it.
- A skill lists the steps of a procedure. Where a step depends on a rule,
  it names the `AGENTS.md` section.
- Generated copies (per-client skill folders, a shared section in several
  repositories) say they are generated, and a check compares them with
  their source.

## Why

Agents read the instruction file at the start of every session, so every
line costs context and attention. Long files get skimmed by people and
diluted for agents. Commands at the top give an agent a working loop in
seconds. One source avoids drift between tool-specific files that say
slightly different things. The same holds beyond tool files: a rule
restated in a skill, a README, and a decision record will soon say three
different things, and an agent may follow the stale one.

Most coding agents now look for `AGENTS.md`: GitHub Copilot, Cursor, and
Codex read it directly; Gemini CLI can be configured to use it as its
context file; other agents, including Grok-based tools, can be pointed at it
from their own instruction file. Support changes quickly, so check each
tool's current documentation rather than relying on this list. When a tool
needs its own file, make that file a one-line pointer to `AGENTS.md`.

## Variations

- Nested `AGENTS.md` files in subdirectories are fine for large monorepos
  or components with different rules. Keep each one short and scoped to its
  directory.
- A tool that cannot import another file may need a short file that says
  "Read and follow `AGENTS.md`." Do not duplicate content.
- Very small repositories may keep everything in `AGENTS.md` and skip most
  of `docs/`.

## Adopt

- REUSE: `kit/common/AGENTS.md`, `kit/common/CLAUDE.md`. Resolve every
  `TODO(kit):` marker with project-specific content.
- REFERENCE: add to `AGENTS.md`:
  `Agent instructions follow Project Playbook practice agent-instructions
  (vX.Y.Z).`
- INSPIRE: keep one canonical file, a pointer file per tool, commands first,
  and a hard length limit.

## Check

```sh
wc -l AGENTS.md                 # <= 150
cat CLAUDE.md                   # exactly: @AGENTS.md
grep -n 'TODO(kit):' AGENTS.md  # no output
just check                      # warns on length and leftover markers
```

Ask a fresh agent session "how do I run the checks here?" It should answer
from `AGENTS.md` without searching.

Pick a distinctive phrase from a rule (for example the integration branch
rule) and search for it. It should be written out in one hand-edited file:

```sh
git grep -n -i 'into `next`' -- '*.md'
```

## Related

- [project-context](project-context.md)
- [work-files](work-files.md)
- [agent-hooks](agent-hooks.md)
- [show-and-ask](show-and-ask.md)
