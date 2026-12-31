# Python: wrapped calls stack one argument per line (trailing commas)

**Created:** 2026-12-04 (William Emerison Six <billsix@gmail.com>). **Done:**
2026-12-04, overnight batch, branch `overnight-2026-12-04`.

## What was done

The shared Python coding standard says a wrapped call, signature or display stacks its
items one per line, by a trailing comma after the last item
(github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/python-coding-standard.md`, "A wrapped call stacks its
arguments one per line"). The shared tool `add_trailing_commas.py` (same repository,
`tasks/reference/`) added the commas, and `ruff format` stacked them.

- **Scope:** the two tracked `.py` files of this repository's own,
  `python/src/texexptopng/`, at `python/entrypoint/format.sh`'s `--line-length=80`. Left
  out: the treemacs scripts vendored under `java/` and `scala/` `entrypoint/dotfiles/`.
  No image of the `python/` example was built tonight, so ruff ran in the sandbox:
  0.17.6, the version the image's unpinned `pip install ruff` gets from PyPI today.
- **Baseline:** 1 file(s) had drifted from the pinned ruff; commit `f22b68b` formatted
  them first.
- **Commits:** 2 commas in 1 files, then `ruff format` (`eda51f0`). A second run of the
  tool added nothing. The format commits are in `.git-blame-ignore-revs`.
- **Gates:** `ruff format --check` clean and both files compile. `ruff check` reports
  one finding that predates this work, `PLW1510` (`subprocess.run` without `check=`) at
  `python/src/texexptopng/__main__.py:25`, left as it was; `format.sh` does not fail on
  it, since it ends with `ruff format`'s status.
