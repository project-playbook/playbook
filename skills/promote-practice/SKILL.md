---
name: promote-practice
description: Sends an improvement discovered in a project back to Project Playbook. Generalizes it, removes project-specific and private details, checks the playbook for existing coverage, opens an issue in project-playbook/playbook first, and prepares a pull request only after the issue is discussed. Use when a project finds a better hook, check, kit file fix, practice, or architecture pattern worth sharing.
license: MIT
compatibility: Needs git, bash, network access to github.com, and the gh CLI signed in to GitHub.
metadata:
  source: https://github.com/project-playbook/playbook
---

# Promote a practice to Project Playbook

Projects that use the playbook find better ways of working: a sharper hook, a
fix to a kit script, a new practice, a pattern that worked across stacks.
This skill turns such a finding into a public proposal for
`https://github.com/project-playbook/playbook`.

The flow is always **issue first, pull request after discussion**. An issue
is cheap to discuss and to decline; a pull request without agreement wastes
everyone's time.

## Rules

- Ask the human before every public action (creating an issue, forking,
  pushing, opening a pull request). Show the exact text first.
- One decision at a time. Plain words.
- Never invent evidence. Use only what the project shows or the human says.
- Everything you write is public. Run the privacy checklist below on every
  title, body, file, and commit message before it leaves the machine.

## 1. Describe the improvement

With the human, write down:

- **Problem:** what went wrong or was slow without the improvement.
- **Change:** what the project did.
- **Evidence:** what improved (fewer failed CI runs, a caught secret, a
  simpler setup). Numbers if the project has them; otherwise say so.
- **Kind:** kit file fix, new kit file, practice change, new practice,
  pattern, or profile change.

## 2. Generalize it

Rewrite the change so it fits any project:

- Replace project names, paths, and identifiers with neutral examples (`app`,
  `engine`, `service`, `cli`, `example-cli`).
- Remove assumptions that only hold for this project (one OS, one CI host,
  one team size). Shell code must run on bash 3.2 and Linux bash, avoid
  GNU-only or BSD-only flags, and pass `shellcheck`.
- Explain the why, not only the what.
- Say when it does not apply (the "Variations" or "Avoid when" view).

## 3. Check existing coverage

Get the latest playbook tag and read the relevant files (practices index,
patterns index, kit README, profiles, CHANGELOG):

```bash
git ls-remote --tags --refs --sort=-v:refname \
  https://github.com/project-playbook/playbook 'v*' | head -n 1
```

Also search open and closed issues:

```bash
gh issue list --repo project-playbook/playbook --state all \
  --search "<keywords>"
```

If the playbook already covers it, tell the human. Options: drop it, comment
on the existing issue, or propose a change to the existing practice.

## 4. Run the privacy checklist

Check every piece of text and every file you will publish:

- [ ] No personal names, aliases, or user names.
- [ ] No email addresses.
- [ ] No private repository, product, customer, or organisation names.
- [ ] No internal URLs, host names, IP addresses, or file paths that reveal
      them.
- [ ] No secrets: tokens, keys, passwords, certificates, connection strings.
- [ ] No copied proprietary code or text; only what the project may share.
- [ ] Logs and screenshots are trimmed and redacted.

If anything is unclear, ask the human. When in doubt, leave it out.

## 5. Open the issue

Show the draft to the human, then, after approval:

```bash
gh issue create --repo project-playbook/playbook \
  --title "<kind>: <short summary>" \
  --body-file <draft-file>
```

The body has these sections: **Problem**, **Proposal**, **Evidence**,
**Files** (playbook paths that would change, for example
`kit/common/tools/hooks/guard.sh` or `practices/<slug>.md`), and
**Compatibility** (does it change kit files that projects copied?). Write the
draft file outside the project repository, or delete it afterwards.

Give the human the issue URL. Stop here until the discussion agrees on a
direction.

## 6. Prepare the pull request (after agreement)

Only when the issue discussion supports the change:

1. Fork or clone the playbook (`gh repo fork project-playbook/playbook
   --clone`, or a clone if the human has write access).
2. Create a feature branch from `develop`: `git switch -c feature/<name>`.
3. Make the change following the playbook's `AGENTS.md` and file formats.
4. Add an entry under `Unreleased` in `CHANGELOG.md`. If any file under
   `kit/` changes, add a migration note: what projects must do when they
   update (for example "re-run `just setup`", "resolve new `TODO(kit):`
   marker in `tools/hooks/config.sh`").
5. Run `just check` in the playbook checkout.
6. Commit with Conventional Commits; reference the issue in the body
   (`Refs #<n>`).
7. Run the privacy checklist again on the diff (`git diff develop`).
8. Ask before pushing. Then open the pull request with
   `gh pr create --repo project-playbook/playbook --base develop` and link the
   issue (`Closes #<n>`).

Tell the human what was opened and what reviewers will look at.
