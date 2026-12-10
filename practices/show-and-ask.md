# Show and ask

Classify every finished unit of work as SHOW (merge into `next` for batch
review) or ASK (pull request to `develop`, wait for a human).

## Rule

Work is ASK when it touches any of these:

1. Cross-component contracts: IPC messages, CLI flags and output, network
   protocols, plugin or module manifests, file formats other programs read,
   public library API.
2. Accepting or superseding an ADR.
3. Release, packaging, signing, or update-channel changes.
4. Security: credentials, permissions, entitlements, network exposure,
   authentication or authorization.
5. Deleting or migrating user data, or changing its format.
6. A new third-party dependency.
7. Anything you are unsure about. When unsure, it is ASK.

Everything else is SHOW: bug fixes, internal refactors, tests, docs,
features behind existing contracts.

How an agent classifies:

- Before finishing, list the files changed and the behavior changed. Walk
  the ASK list item by item.
- Record the result and the reason in the work file (`Decisions`), for
  example `SHOW: internal refactor, no contract change`.
- A human can reclassify at any time. An agent never downgrades ASK to SHOW
  on its own.
- If ASK work is mixed with SHOW work, split the branch, or treat the whole
  branch as ASK.

SHOW: `just check` passes, work file updated, ask permission, then
`git merge --no-ff` into `next`.

ASK: push the feature branch, open a pull request to `develop` using the
pull request template, and stop until a human responds.

## Why

Most agent work is safe to review in a batch. A few kinds of change are
expensive or impossible to undo once they spread: a broken contract breaks
other repositories, a leaked permission is a security incident, deleted
data does not come back. A short, explicit list lets agents decide quickly
and consistently, and "when unsure, ASK" keeps the failure mode cheap.

## Variations

- Repositories without `next`: SHOW means "pull request that may be merged
  after a quick look"; ASK means "pull request that needs a real review".
- Projects may add items, for example performance-critical paths or
  regulated code. Add them in `AGENTS.md`; do not remove the base items
  without an ADR.
- Libraries with many consumers may treat any public API change as ASK,
  even additive ones.

## Adopt

- REUSE: `kit/common/AGENTS.md` (SHOW/ASK section),
  `kit/common/.github/pull_request_template.md` (has a SHOW/ASK field).
- REFERENCE: add to `AGENTS.md`:
  `Classify finished work with Project Playbook practice show-and-ask
  (vX.Y.Z). When unsure, ASK.`
- INSPIRE: keep an explicit list, the "when unsure, ASK" default, and the
  recorded reason.

## Check

- `AGENTS.md` contains the ASK list.
- Recent work files record SHOW or ASK with a reason.
- `git log --first-parent next` contains no merges that touch contracts,
  dependency manifests, release tooling, or ADR status lines.

## Related

- [branching](branching.md)
- [graduation-digest](graduation-digest.md)
- [contracts](contracts.md)
- [decision-records](decision-records.md)
- [dependency-updates](dependency-updates.md)
- [code-review](code-review.md)
