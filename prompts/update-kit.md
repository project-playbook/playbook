# Update the kit

## When to use

Your project has a `.kit.toml` and `just check` warned that a newer playbook
version exists, or you want a fix from a newer release. The agent updates the
copied kit files, keeps your local changes through a 3-way merge, and asks
you about anything that is not trivial.

```text
Update the Project Playbook kit files in this project to a newer playbook
version (https://github.com/project-playbook/playbook).

Rules for the whole task:
- Explain in plain, short sentences, and say why.
- One question or decision at a time; wait for my answer.
- Never invent facts. Ask when unsure.
- Keep my project's intentional changes to kit files unless I decide
  otherwise.
- Never assume macOS; everything must also work on Linux and on Windows with
  Git Bash.
- Work on a feature branch. Never commit to, merge into, or push main,
  master, develop, or next without asking me first.

Steps:
1. Run "bash tools/kit.sh status" and show me the recorded version, the kit
   files changed locally, and whether a newer tag exists. The working tree
   must be clean; if not, stop and ask.
2. Target version: by default the latest tag from
   git ls-remote --tags --refs --sort=-v:refname https://github.com/project-playbook/playbook 'v*' | head -n 1
   I may choose another tag. Never use a branch.
3. Read CHANGELOG.md at the target tag
   (https://raw.githubusercontent.com/project-playbook/playbook/<target>/CHANGELOG.md).
   Summarize every release after the recorded version up to the target:
   changes to kit layers listed in .kit.toml, migration notes (manual steps,
   renamed or removed files, new TODO(kit) markers, tool versions), and
   anything touching hooks, CI, releases, or security. Ask me whether to
   continue.
4. git switch -c feature/kit-<target>, then run
   bash tools/kit.sh update --to <target>
   It replaces unchanged files, 3-way merges changed ones (old kit, new kit,
   project), and updates .kit.toml. Show me its report.
5. Find conflict markers (git grep -n -e '^<<<<<<< ' -e '^>>>>>>> '). Resolve
   trivial ones and tell me what you did. For anything else, explain both
   sides, propose a resolution, and wait for me. Then apply the migration
   notes and resolve new "TODO(kit):" markers from project facts or my
   answers.
6. Run "just setup" and "just check". just check must pass; report skipped
   parts.
7. Update docs/standards.md: the playbook version in the header and in rows
   confirmed for the new tag. For any new practice, ask me how to adopt it,
   one at a time.
8. Commit "chore(kit): update playbook kit to <target>" with the merged
   files and manual steps in the body. Hand over the branch. Changes to
   hooks, CI, release, or security files go through a pull request. Ask
   before pushing.
```
