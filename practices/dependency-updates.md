# Dependency updates

Pin dependencies and tool versions exactly, let Renovate propose updates in
grouped, scheduled batches, and treat any new dependency as ASK.

## Rule

- Pin exactly:
  - Tool versions in configs (formatters, linters, hook managers, CI
    actions, runtime versions).
  - Application dependencies through the ecosystem's lockfile
    (`uv.lock`, `Cargo.lock`, `package-lock.json`/`pnpm-lock.yaml`,
    `Package.resolved`, `pubspec.lock`). Commit lockfiles for applications.
- Use Renovate (a free GitHub app; also runs self-hosted) to propose
  updates as pull requests.
- Group related updates to cut noise: all dev tooling together, all CI
  actions together, framework families together.
- Schedule them, for example weekly, with a limit on open pull requests.
- Patch and minor updates of dev tooling may automerge when checks pass,
  if the project allows it. Major updates always need a human.
- Renovate pull requests target `develop` (or `master` without `develop`).
- A new third-party dependency is ASK. The proposal says:
  - What it does and why we need it.
  - Build vs buy: what writing it ourselves would cost.
  - License, maintenance activity, size, transitive dependencies,
    platform support.

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["config:recommended"],
  "baseBranchPatterns": ["develop"],
  "rangeStrategy": "pin",
  "schedule": ["before 6am on monday"],
  "prConcurrentLimit": 5,
  "packageRules": [
    { "matchManagers": ["github-actions"], "groupName": "ci actions" },
    { "matchDepTypes": ["devDependencies"], "groupName": "dev tooling" }
  ]
}
```

## Why

Unpinned versions make builds change without a commit, so a green check
today can fail tomorrow for no visible reason. Exact pins make every change
a reviewable diff. Renovate does the tedious part, and grouping plus a
schedule keeps it from flooding reviewers, which matters even more when
agents are also opening work. New dependencies are long-term commitments:
security exposure, license terms, upgrade work. They deserve a human
decision.

Build vs buy: prefer a well-maintained library for hard, well-understood
problems (crypto, parsing standard formats, date handling). Prefer a few
lines of your own code for small helpers where a dependency would add
more risk than it removes.

## Variations

- Libraries publish version ranges in their manifests for consumers, while
  still pinning dev tooling and committing a lockfile for their own tests.
- Dependabot is an alternative on GitHub; keep the same grouping and
  schedule ideas.
- Projects with strict supply-chain needs add `cargo-deny`, `pip-audit`,
  `npm audit`, or similar to `tools/check.d/`.

## Adopt

- REUSE: `kit/common/renovate.json`. Install the Renovate app on the
  repository.
- REFERENCE: add to `AGENTS.md`:
  `New dependencies are ASK; pin exact versions (Project Playbook practice
  dependency-updates, vX.Y.Z).`
- INSPIRE: keep exact pins, grouped scheduled updates, and human approval
  for new dependencies and major updates.

## Check

```sh
test -f renovate.json && grep -n rangeStrategy renovate.json
git ls-files | grep -E '(\.lock|lock\.json|lock\.yaml|Package\.resolved)$'
grep -nE 'uses: [^@]+@(main|master|v[0-9]+)$' .github/workflows/*.yml  # none
```

Renovate's dependency dashboard issue exists and shows no errors.

## Related

- [show-and-ask](show-and-ask.md)
- [hosted-ci](hosted-ci.md)
- [secrets-and-large-files](secrets-and-large-files.md)
- [planning-tiers](planning-tiers.md)
