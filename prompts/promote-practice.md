# Promote a practice

## When to use

Your project found something worth sharing with every playbook user: a better
hook, a fix to a kit file, a new practice, or a pattern that worked. The
agent generalizes it, removes private details, and opens an issue in the
playbook first. A pull request follows only after the issue is discussed.
Describe the improvement on the last line.

```text
Help me propose an improvement from this project to Project Playbook
(https://github.com/project-playbook/playbook, repository
project-playbook/playbook).

Rules for the whole task:
- Explain in plain, short sentences, and say why.
- One question or decision at a time; wait for my answer.
- Never invent evidence. Use only what this project shows or what I say.
- Everything published is public. Ask me before every public action
  (creating an issue, forking, pushing, opening a pull request) and show me
  the exact text first.
- Issue first. Prepare a pull request only after the issue discussion
  agrees on a direction.

Steps:
1. Describe it with me: Problem (what went wrong without it), Change (what
   the project did), Evidence (what improved; say if there are no numbers),
   Kind (kit file fix, new kit file, practice change, new practice, pattern,
   or profile change).
2. Generalize it: replace project names, paths, and identifiers with
   neutral examples (app, engine, service, cli); remove assumptions about
   one OS, CI host, or team size; shell code must run on bash 3.2 and Linux
   bash, avoid GNU-only or BSD-only flags, and pass shellcheck; explain the
   why; say when it does not apply.
3. Check existing coverage: read the playbook at its latest tag
   (git ls-remote --tags --refs --sort=-v:refname https://github.com/project-playbook/playbook 'v*' | head -n 1)
   — practices/README.md, patterns/README.md, kit/README.md, profiles/,
   CHANGELOG.md — and search issues:
   gh issue list --repo project-playbook/playbook --state all --search "<keywords>"
   If it is already covered, tell me and offer: drop it, comment on the
   existing issue, or propose a change to the existing practice.
4. Privacy checklist on every title, body, file, and commit message:
   no personal names, aliases, or user names; no email addresses; no private
   repository, product, customer, or organisation names; no internal URLs,
   host names, IP addresses, or revealing paths; no secrets (tokens, keys,
   passwords, certificates, connection strings); no proprietary code or text
   we may not share; logs and screenshots trimmed and redacted. When in
   doubt, leave it out and ask me.
5. Draft the issue with sections Problem, Proposal, Evidence, Files
   (playbook paths that would change), and Compatibility (does it change kit
   files projects have copied?). Write the draft outside this repository.
   After my approval:
   gh issue create --repo project-playbook/playbook --title "<kind>: <summary>" --body-file <draft>
   Give me the URL and stop until the discussion agrees on a direction.
6. Later, when I say the issue is agreed: fork or clone the playbook
   (gh repo fork project-playbook/playbook --clone), create
   feature/<name> from develop, make the change following the playbook's
   AGENTS.md and file formats, add an entry under "Unreleased" in
   CHANGELOG.md with a migration note if anything under kit/ changes, run
   "just check", commit with Conventional Commits referencing the issue,
   run the privacy checklist again on the diff, ask me before pushing, then
   gh pr create --repo project-playbook/playbook --base develop with
   "Closes #<n>" in the body.

The improvement:
```
