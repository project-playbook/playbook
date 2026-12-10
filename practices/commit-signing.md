# Commit signing

Optional, recommended: sign commits and release tags with an SSH key so the
hosting platform can show them as verified.

## Rule

This practice is optional. Adopt it when authorship matters: public
repositories, libraries others depend on, release tags.

- Use SSH signing. It reuses a key you already manage and needs no GPG
  setup.
- Sign commits and tags:

```sh
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/id_ed25519.pub
git config --global commit.gpgsign true
git config --global tag.gpgsign true
```

- Add the same public key to your hosting account as a signing key (on
  GitHub: Settings -> SSH and GPG keys -> New SSH key, type "Signing Key").
  An authentication key alone does not make commits show as verified.
- Release tags are signed, not just annotated: `git tag -s vX.Y.Z -m
  "Release vX.Y.Z"`.
- For local verification, keep an allowed-signers file:

```sh
mkdir -p ~/.config/git
printf '%s %s\n' "$(git config user.email)" "$(cat ~/.ssh/id_ed25519.pub)" \
  >> ~/.config/git/allowed_signers
git config --global gpg.ssh.allowedSignersFile ~/.config/git/allowed_signers
```

- Agents commit with the human's configured identity and signing setup on
  that machine. Do not create keys or change signing config from an agent
  session without asking.

## Why

Anyone can set `user.name` and `user.email` to anything. A signature ties a
commit or tag to a key you control. Verified release tags let users and
downstream projects trust that a version came from the maintainers.

It stays optional because it adds setup on every machine and every agent
environment, and a missing key must not block day-to-day work in small or
private projects.

## Variations

- GPG or S/MIME signing works the same way at the git level; use them if
  your organisation already does.
- Sign only release tags: set `tag.gpgsign true` and leave
  `commit.gpgsign` off.
- A hardware-backed key (for example a security key with `ed25519-sk`)
  adds protection but requires a touch per signature, which slows agent
  sessions.
- Hosting rules that require signed commits on protected branches are a
  stronger option for shared repositories.
- If a release tag was created unsigned, delete it before anyone uses it
  and recreate it signed on the same commit. If it was already pulled,
  publish a new patch version instead.

## Adopt

- REUSE: none; this is personal machine configuration.
- REFERENCE: add to `AGENTS.md`:
  `Release tags are signed (Project Playbook practice commit-signing,
  vX.Y.Z).`
- INSPIRE: keep signed release tags even if commits stay unsigned.

## Check

```sh
git config --get gpg.format        # ssh
git log --show-signature -1        # Good "git" signature
git tag -v vX.Y.Z                  # Good "git" signature
```

On the hosting platform, recent commits and tags show "Verified".

## Related

- [commits](commits.md)
- [releases-and-versioning](releases-and-versioning.md)
- [secrets-and-large-files](secrets-and-large-files.md)
