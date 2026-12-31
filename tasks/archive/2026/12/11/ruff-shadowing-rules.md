# Turn on ruff's shadowing rules

**Created and completed:** 2026-12-11 (William Emerison Six <billsix@gmail.com> decided
the rule; the agent applied it in the overnight batch on branch `ruff-shadowing-rules`).
**Source:** github.com/billsix/runClaudeInContainer
`tasks/archive/2026/12/11/python-error-on-shadowed-names.md` (the rule, "Shadowing a
builtin is an error" in its
`tasks/reference/coding-standards/python-coding-standard.md`, and the sweep of every
Python project of the maintainer's).

## What was done

`python/pyproject.toml` gained a `[tool.ruff.lint]` table whose `extend-select` holds
the six rules. There were no findings.

## Verification

The format gate (`make shell-exec CMD=/usr/local/bin/format.sh` in `python/`) exited 0
but printed one `PLW1510` finding in `src/texexptopng/__main__.py`, which the
configuration at HEAD reports too; the agent fixed it in its own commit. The gate exits
0 on a `ruff check` failure because `python/entrypoint/format.sh` does not propagate the
status of its steps.
