# Python profile

uv for projects and environments, ruff for formatting and linting, mypy for
types, pytest for tests.

## Summary

| Concern | Tool | Why |
| --- | --- | --- |
| Project, venv, lock file, Python install | [uv](https://docs.astral.sh/uv/) | One fast tool replaces pip, venv, pip-tools and pyenv. `uv.lock` is cross-platform. |
| Format | `ruff format` | Black-compatible and much faster. Same binary as the linter. |
| Lint | `ruff check` | Replaces flake8, isort, pyupgrade and many plugins. |
| Types | mypy | The reference checker. Pyright is a fine alternative; pick one. |
| Tests | pytest | The de facto standard. |

The tool versions live in `pyproject.toml` as exact dev dependencies, so
`uv run` always uses the locked version.

## Scaffold

An application or CLI with a console script, packaged under `src/`:

```bash
uv init --package example-cli
cd example-cli
```

A library:

```bash
uv init --lib render-core
```

Use `--package` for anything you will install or ship. It creates the `src/`
layout and a build backend, so tests import the installed package and not
files that happen to be on the path. Plain `uv init` (no flag) makes a
non-packaged app; use it only for scripts and notebooks.

Then add the pinned dev tools. Each line pins one tool so Renovate can bump
it; you can also run them as one `uv add --dev` command.

```bash
# renovate: datasource=pypi depName=ruff
uv add --dev ruff==0.17.6
# renovate: datasource=pypi depName=mypy
uv add --dev mypy==2.4.1
# renovate: datasource=pypi depName=pytest
uv add --dev pytest==9.2.0
```

`uv init` creates a git repository unless it is already inside one, writes
`.python-version` with the current Python minor version and fills `authors`
from your git config. Check `authors` before the first commit of a public
project.

## Layout

```text
example-cli/
├── .python-version      Python version uv installs and uses
├── pyproject.toml       metadata, dependencies, [tool.mypy], [tool.pytest]
├── uv.lock              commit it
├── ruff.toml            from the kit
├── src/example_cli/
│   └── __init__.py
└── tests/
    └── test_example_cli.py
```

Create `tests/` yourself; `uv init` does not.

## Tooling

Add these sections to `pyproject.toml`. The kit does not ship them because
the kit never edits a file the scaffolder created.

```toml
[tool.mypy]
strict = true
files = ["src", "tests"]

[tool.pytest.ini_options]
addopts = ["-ra", "--strict-markers", "--strict-config"]
testpaths = ["tests"]
```

- `strict = true` is cheap on a new project and expensive to add later.
  Relax single flags with a comment rather than turning strict off.
- Ruff reads `target-version` from `requires-python`. Keep `requires-python`
  honest (`>=3.13` if you test on 3.13).
- Pyright instead of mypy: `uv add --dev pyright==<version>` and change the
  `mypy` step in `tools/check.d/50-python.sh`. Do not run both.

## Kit overlay

`tools/kit.sh add common python` adds:

| File | Purpose | Adapt |
| --- | --- | --- |
| `ruff.toml` | Line length 100 and a small, high-signal rule set (`E W F I B UP SIM RUF`). | Add rules or ignores with a comment saying why. |
| `tools/check.d/50-python.sh` | The check below. | Set `PYTHON_DIR` if the project is not at the root. |
| `tools/fmt.d/50-python.sh` | `ruff format`, then `ruff check --fix`. | Same `PYTHON_DIR`. |
| `.github/workflows/ci-python.yml` | Thin Linux CI. | Path filters if Python lives in a subdirectory. |

Ruff settings live in `ruff.toml`, not in `pyproject.toml`, so the kit can
ship them without touching the scaffolder's file. If you prefer a
`[tool.ruff]` table, move the settings there and delete `ruff.toml`; ruff uses
`ruff.toml` first when both exist.

## Checks

`tools/check.d/50-python.sh`, from `PYTHON_DIR` (default: repository root):

1. `uv run ruff format --check .`
2. `uv run ruff check .`
3. `uv run mypy src` (or `.` when there is no `src/`). With `files` set in
   `[tool.mypy]`, you can change this to plain `uv run mypy`.
4. `uv run pytest -q`. "No tests collected" counts as a pass, so a brand-new
   project passes.

Once `uv.lock` exists, every step uses `uv run --locked`, which fails when
the lock file is out of date with `pyproject.toml`. Exit 3 (skipped) when `uv`
is not installed. Exit 1 when `pyproject.toml` is missing from `PYTHON_DIR`.

## CI

`.github/workflows/ci-python.yml` runs on `ubuntu-latest`:
`astral-sh/setup-uv` (pinned to an exact release, because that action does not
publish major-version tags), `extractions/setup-just@v4`, then `just check`.
uv installs the Python version from `.python-version`, so no `setup-python`
step is needed.

To test several Python versions, add a matrix and run
`uv run --python ${{ matrix.python }} pytest` in an extra step.

## .gitignore additions

None. `uv init` writes `.gitignore` with `__pycache__/`, `*.py[oc]`, `build/`,
`dist/`, `wheels/`, `*.egg-info` and `.venv`. Append the lines from
`kit/common/.gitignore`, and add `.mypy_cache/`, `.pytest_cache/` and
`.ruff_cache/` if your editor shows them (the tools also write their own
`.gitignore` inside those folders).

## Platform notes

- **macOS, Linux:** install uv with the official installer or a package
  manager. uv downloads a matching Python build; no system Python needed.
- **Windows:** uv works natively (PowerShell installer). `just check` needs
  Git Bash for the shell scripts. Virtual environments use `Scripts\`
  instead of `bin/`; always go through `uv run` and the difference never
  shows.
- Native extensions: prefer wheels. If a dependency builds from source,
  document the compiler it needs in `PROJECT_CONTEXT.md`.

## Updating

- Renovate bumps the dev tool pins in `pyproject.toml` and `uv.lock`. After a
  ruff bump, run `just fmt`: new ruff versions sometimes format differently.
- Newer Python: change `.python-version` and `requires-python`, then
  `uv sync` and `just check`.
- uv itself: `uv self update` (installer) or your package manager. The CI
  action version is bumped by Renovate.
