# Python: wrapped calls stack one argument per line (trailing commas)

**Status:** in progress (overnight batch, 2026-12-04)

**Priority:** 3

**Difficulty:** 2

**Created:** 2026-12-04 (William Emerison Six <billsix@gmail.com>)

## BLUF

The shared Python coding standard says a wrapped call, signature or display stacks its
items one per line, by a trailing comma after the last item
(github.com/billsix/runClaudeInContainer `tasks/reference/python-coding-standard.md`, "A
wrapped call stacks its arguments one per line"). Add those commas with the shared tool
`add_trailing_commas.py` (same repository, `tasks/reference/`), then `ruff format`. Done
means a second run of the tool adds nothing and the gates pass.

## Scope

the two tracked `.py` files of this repository's own, `python/src/texexptopng/`, at
`python/entrypoint/format.sh`'s `--line-length=80`. Left out: the treemacs scripts
vendored under `java/` and `scala/` `entrypoint/dotfiles/`. No image of the `python/`
example was built tonight, so ruff ran in the sandbox: 0.17.6, the version the image's
unpinned `pip install ruff` gets from PyPI today.

## Progress

- [x] `ruff format` on the 1 file(s) that had drifted from the pinned ruff (commit
  `f22b68b`).
- [x] The tool added 2 commas in 1 files (this commit).
- [ ] `ruff format`, then the gates.
