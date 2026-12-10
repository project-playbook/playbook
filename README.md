# Project Playbook

Practical, reusable guidance and building blocks for creating and maintaining
software projects—with people and AI coding agents.

This repository brings together:

- **Practices:** project-level guidance with the reasons behind it and ways to
  adopt it.
- **Architecture patterns:** language-neutral patterns, with language-specific
  notes and examples for systems made from multiple technologies.
- **Stack profiles and a copyable kit:** useful defaults and files to adapt in
  your own project.
- **Agent workflows:** optional skills for setting up a project, auditing an
  existing one, and updating copied kit files.

## Use the playbook

You can use the documentation and copy-paste prompts without installing any
agent tools. When applying the playbook to a project, choose what to:

- **Reuse** by copying and adapting.
- **Reference** as guidance.
- **Use as inspiration** for a project-specific approach.

The playbook does not dictate one workflow for every project. Keep the
decisions and adaptations that fit your needs in your own repository.

Kit files are copied into a project rather than linked to this repository.
Projects control when they update those copies; the playbook provides version
and file-hash information to help identify changes.

## Contents

| Section | What it holds |
|---|---|
| [Practices](practices/README.md) | Project-level rules, each with why, variations, and how to adopt and check it |
| [Architecture patterns](patterns/README.md) | Language-neutral structure patterns and [composition patterns](patterns/composition/) for multi-stack and multi-repository systems |
| [Stack profiles](profiles/README.md) | Python, Rust, Swift, C++, Flutter, and TypeScript: scaffolder, tooling, and versions |
| [Kit](kit/README.md) | Files to copy into a project: agent instructions, hooks, `just` recipes, work files, decision records, CI |
| [Agent skills](skills/README.md) | Set up, audit, and update a project; propose a practice back to the playbook |
| [Prompts](prompts/README.md) | The same workflows as copy-paste prompts, for any agent |

New to the playbook? Start with
[adopting the playbook](practices/adopting-the-playbook.md).

Changes are listed in the [changelog](CHANGELOG.md). Contributors and agents
working on the playbook itself should read [AGENTS.md](AGENTS.md).

## License

The playbook is licensed under the [MIT License](LICENSE).
