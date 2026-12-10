# Skills

Optional [Agent Skills](https://agentskills.io/specification) that let a
coding agent apply the playbook for you. A skill is a folder with a
`SKILL.md` file (YAML frontmatter with `name` and `description`, then
instructions). Agents load the short description at startup and read the
full instructions only when a task needs them.

| Skill | What it does |
| --- | --- |
| [`playbook`](playbook/SKILL.md) | Three modes. **New:** set up a project (requirements, pattern, official scaffolders, kit, `docs/standards.md`). **Audit:** compare an existing project with the practices and decide gaps one at a time. **Update:** move copied kit files to a newer playbook tag with a 3-way merge. |
| [`promote-practice`](promote-practice/SKILL.md) | Send an improvement found in a project back to the playbook: generalize it, check privacy, open an issue first, then a pull request after discussion. |

You do not need skills to use the playbook. Every workflow is also available
as a copy-paste prompt in [`../prompts/`](../prompts/README.md) that works
with any coding agent.

## Install

Install a skill by copying or symlinking its whole folder (not just
`SKILL.md`; the `references/` files are part of it) into a skills directory
your agent reads. The folder name must stay the same as the skill `name`.

Use a tagged playbook version so you know which instructions you installed:

```bash
git clone --depth 1 --branch vX.Y.Z \
  https://github.com/project-playbook/playbook playbook-vX.Y.Z
```

### Where agents look

Project-level skills live in the repository and are shared with everyone who
clones it. User-level skills live in your home directory and apply to all
your projects.

| Agent | Project level | User level |
| --- | --- | --- |
| GitHub Copilot (cloud agent, CLI, VS Code agent mode) | `.github/skills/`, `.claude/skills/`, or `.agents/skills/` | `~/.copilot/skills/` or `~/.agents/skills/` |
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| OpenAI Codex | `.agents/skills/` | `~/.agents/skills/` |
| Cursor | `.cursor/skills/` or `.agents/skills/` | `~/.cursor/skills/` or `~/.agents/skills/` |
| Gemini CLI | `.gemini/skills/` or `.agents/skills/` | `~/.gemini/skills/` or `~/.agents/skills/` |

`.agents/skills/` is read by several agents; Claude Code needs
`.claude/skills/`. Paths change as tools evolve, so check your agent's
documentation if a skill does not show up.

### Copy (works everywhere, including Windows)

```bash
mkdir -p ~/.agents/skills
cp -R playbook-vX.Y.Z/skills/playbook ~/.agents/skills/
cp -R playbook-vX.Y.Z/skills/promote-practice ~/.agents/skills/
```

Replace `~/.agents/skills` with the directory for your agent from the table.

### Symlink (one copy, many agents)

```bash
mkdir -p ~/.claude/skills
ln -s "$PWD/playbook-vX.Y.Z/skills/playbook" ~/.claude/skills/playbook
```

Symlinks on Windows need Developer Mode or admin rights; copy instead if
`ln -s` fails.

### GitHub CLI

Recent versions of the GitHub CLI include `gh skill` (in public preview) to
preview and install skills from a repository. Run `gh skill --help` to see
if your version has it. Preview a skill before installing it.

## Use

Ask your agent in plain words, for example "set up a new project with the
playbook", "audit this repo against the playbook", "update the playbook
kit", or "promote this hook to the playbook". Some agents also let you call a
skill by name, such as `/playbook`.

## Update

Skills are copies too. To update, replace the folders with the ones from a
newer tag. Read [`../CHANGELOG.md`](../CHANGELOG.md) first.
