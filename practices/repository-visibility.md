# Repository visibility

Decide deliberately whether a repository is public or private, record the
reason, and pass a safe-to-make-public gate before ever going public.

## Rule

Decision tree:

```mermaid
flowchart TD
  A[New or existing repository] --> B{Secrets, credentials,<br/>personal data, NDA or<br/>employer material?}
  B -- yes --> P[Private]
  B -- no --> C{Comfortable with<br/>strangers reading it<br/>and its history?}
  C -- no --> P
  C -- yes --> D{License and README<br/>ready for outsiders?}
  D -- no --> P2[Private for now;<br/>list promotion criteria]
  D -- yes --> G[Run the safe-to-make-public gate] --> Pub[Public]
```

- Record visibility in the README or `PROJECT_CONTEXT.md`:
  `Visibility: Public | Private | Internal`, a one-line reason, and for
  private repositories the criteria for going public.
- Internal visibility is for organisations that support it, when access
  should be limited to members.

Safe-to-make-public gate (all must hold, across the full history):

- No secrets: keys, tokens, passwords, `.env` files, private keys, Wi-Fi or
  VPN configs. Run a full-history scan.
- No personal data: names, emails, addresses, or other details of people
  who did not agree to publication; no private notes.
- No private endpoints, internal hostnames, or customer names.
- No proprietary or third-party material you may not publish.
- A license file is present.
- The README states purpose, status, and build/run basics.
- `.gitignore` is correct; large binaries and private assets are removed.

If history fails the gate, rotate any secrets, then either rewrite history
before publishing or publish a fresh repository from a clean snapshot.

## Why

Public is durable. Once published, content is cloned, forked, cached, and
indexed, and you cannot take it back. "Public for a moment" is public.
Private repositories, on the other hand, cost CI minutes and hide work
others could use. A recorded, deliberate decision avoids both accidents
and needless secrecy. Personal data is a legal as well as a reputational
risk.

## Variations

- Open-source-first projects start public and apply the gate from the
  first commit.
- Split a project: keep a private repository for notes, credentials
  tooling, or customer material, and a public one for the code.
- Organisation rulesets may enforce visibility defaults; record the
  decision anyway.

## Adopt

- REUSE: `kit/common/.gitignore`, `kit/common/tools/hooks/guard.sh`
  (secrets scan). Add the visibility lines to `PROJECT_CONTEXT.md`.
- REFERENCE: add to `AGENTS.md`:
  `Never change repository visibility; it is a human decision (Project
  Playbook practice repository-visibility, vX.Y.Z).`
- INSPIRE: keep the recorded decision and the full-history gate.

## Check

```sh
grep -n 'Visibility:' README.md PROJECT_CONTEXT.md
test -f LICENSE || ls LICENSE*
gitleaks git --redact .
```

Search the history for personal emails and names:
`git log --format='%an <%ae>' | sort -u` and review the result.

## Related

- [secrets-and-large-files](secrets-and-large-files.md)
- [project-readme](project-readme.md)
- [hosted-ci](hosted-ci.md)
- [project-context](project-context.md)
