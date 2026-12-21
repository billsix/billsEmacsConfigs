# Container template conformance: python format.sh, .dockerignore, Markdown note

**Status:** in progress (fleet check, William Emerison Six <billsix@gmail.com>,
2026-12-21: "go ahead with the fleet conformance check")

**Priority:** 4

**Difficulty:** 2

**Source:** github.com/billsix/runClaudeInContainer
`tasks/review/2026/12/21/fleet-template-conformance.md`, findings 1 and 5 and
"Deliberate variations" (billsEmacsConfigs).

## BLUF

`python/entrypoint/format.sh` runs `ruff check --fix` then `ruff format`, so a lint
failure exits 0. Thirteen language containers copy `src/` with no `.dockerignore`, so
every build sends the 28 MB vendored `elpa/` and any build output to the builder. The
Markdown is formatted from the root by `tools/format-markdown.sh`, which `CLAUDE.md`
does not say. Done means all three are fixed.

## Plan

1. `python/entrypoint/format.sh`: run both steps, fail if either did.
2. A `.dockerignore` in `c`, `cpp`, `haskell`, `java`, `kotlin`, `ocaml`, `python`,
   `racket`, `rust`, `scala`, `swift`, `typescript`, `zig`: `.git`, `output`, `**/elpa`
   and the language's build folders from its `.gitignore`, none of them a `COPY` source.
3. `CLAUDE.md`: how the Markdown is formatted.
4. Build the python image; run its `format.sh`, and once with a failing `ruff`.

## Open questions

None.
