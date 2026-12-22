# A comment above every regular expression

**Completed:** 2026-12-22, on branch `regex-comments-2026-12-22` (William Emerison Six
<billsix@gmail.com>, 2026-12-22: approved the fan-out,
`tasks/archive/2026/12/22/comment-above-every-regex-fan-out.md` in
github.com/billsix/runClaudeInContainer).

## What was done

Every regular expression in this repository's own code got a plain-words comment above
it, per "A regular expression gets a comment above it" in
github.com/billsix/runClaudeInContainer `tasks/reference/code-style-conventions.md`.
`tasks/adhoc/comment-above-every-regex/discover.sh` (the fan-out's discovery script,
plus `--extended-regexp` and the C, JavaScript and Emacs Lisp idioms) listed 20 sites in
`data/regex-sites.txt`; 20 comments were added. The script and its list were removed
when this task was archived; they are in the work commit.

- The 20 sites are the `help` targets of the 20 language folders' `Makefile`s, each a
  `grep --extended-regexp` that lists the targets with a `## description` comment; each
  comment went above `.PHONY: help`, outside the recipe.
- Excluded beyond the fan-out's standing exclusions: every folder's vendored `elpa/`.

## Verification

`make -C <folder> help` still prints the target list in all 20 folders. No code that
runs was changed, so no image was built.
