# Secrets and large files

Keep secrets and large binaries out of git with a pre-commit secrets scan,
a large-file guard, and a correct `.gitignore`; if a secret leaks, rotate it
first.

## Rule

- `pre-commit` runs gitleaks on staged changes. A finding blocks the
  commit.
- `pre-commit` rejects files larger than `LARGE_FILE_LIMIT` (default
  1 MiB, set in `tools/hooks/config.sh`).
- `.gitignore` covers local and generated files from the first commit:
  `.env*` (except `.env.example`), key files, build output, editor and OS
  files, local databases, logs.
- Configuration that needs secrets reads them from the environment or the
  OS keychain. Commit a `.env.example` with names and dummy values only.
- Large assets go in Git LFS, a release artifact, or external storage, not
  in normal git history.
- Agents never print, copy, or commit secrets, and never disable the scan.
  A false positive is fixed with a narrow allowlist entry that a human
  reviews.

If a secret is committed:

1. Rotate or revoke it first. Assume it is compromised the moment it was
   pushed anywhere, even briefly, even to a private repository.
2. Then remove it from the code and replace it with an environment lookup.
3. If it reached a shared branch, decide with the owners whether to rewrite
   history (`git filter-repo`). Rewriting does not make the old value safe;
   only rotation does.
4. Check logs of the affected service for use of the leaked value.
5. Record what happened in the work file or an incident note.

## Why

Git history is permanent and widely copied: clones, forks, caches, CI
logs, agent context. Deleting a file in a later commit does not remove it.
Catching secrets before the commit is the only cheap fix. Large files make
every clone slow forever and are hard to remove later. Rotation first,
because removal never reaches copies you do not control.

## Variations

- Hosting-side secret scanning and push protection (for example GitHub
  secret scanning) add a second net; keep the local hook anyway.
- Repositories that legitimately hold binaries (game assets, test
  fixtures) raise `LARGE_FILE_LIMIT` or use Git LFS with a documented
  reason.
- Other scanners (trufflehog, detect-secrets) work; wire them into
  `tools/hooks/guard.sh secrets`.

## Adopt

- REUSE: `kit/common/tools/hooks/guard.sh` (`pre-commit`, `secrets`),
  `kit/common/tools/hooks/config.sh` (`LARGE_FILE_LIMIT`),
  `kit/common/lefthook.yml`, `kit/common/.gitignore`,
  `kit/common/.gitattributes`.
- REFERENCE: add to `AGENTS.md`:
  `Never commit secrets or files over 1 MiB; hooks scan for both (Project
  Playbook practice secrets-and-large-files, vX.Y.Z).`
- INSPIRE: keep a local scan before commit, a size limit, and
  "rotate first".

## Check

```sh
gitleaks version
gitleaks git --redact .                      # scans full history
git ls-files -z | xargs -0 du -k 2>/dev/null | sort -rn | head -5
git check-ignore -v .env                     # ignored
```

Try committing a dummy key such as `AKIA` followed by 16 capital letters;
the hook must refuse it.

## Related

- [local-checks](local-checks.md)
- [repository-visibility](repository-visibility.md)
- [dependency-updates](dependency-updates.md)
- [commit-signing](commit-signing.md)
