# Prompts

Copy-paste prompts for any coding agent (GitHub Copilot, Claude Code, Cursor,
Codex, Gemini, Grok, and others). They do the same work as the
[skills](../skills/README.md) but need nothing installed: the agent fetches
the playbook at a tagged version and follows the steps in the prompt.

| Prompt | Use it to |
| --- | --- |
| [new-project.md](new-project.md) | Start a new project with the playbook |
| [audit-project.md](audit-project.md) | Compare an existing project with the playbook and close gaps one at a time |
| [update-kit.md](update-kit.md) | Update kit files recorded in `.kit.toml` to a newer playbook version |
| [promote-practice.md](promote-practice.md) | Send an improvement from your project back to the playbook |

## How to use

1. Open your agent in the project directory (an empty directory for a new
   project).
2. Copy the text block from the prompt file and paste it as your first
   message. Add your own notes at the end if the prompt asks for them.
3. Answer the agent's questions one at a time. It should not change anything
   in an existing project without your approval.

The agent needs `git`, `bash` (on Windows: Git Bash), and network access to
github.com. Kit commands run through [`just`](https://just.systems); the
agent can help you install it. The promote prompt also needs the `gh` CLI.

If your agent cannot browse or run commands, clone the playbook yourself
(`git clone --depth 1 --branch vX.Y.Z
https://github.com/project-playbook/playbook`) and tell the agent where it
is.
