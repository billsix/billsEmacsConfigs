# Container template conformance: python format.sh, .dockerignore, Markdown note

**Completed:** 2026-12-21, on branch `template-conformance-2026-12-21` (fleet check,
William Emerison Six <billsix@gmail.com>: "go ahead with the fleet conformance check").

**Source:** github.com/billsix/runClaudeInContainer
`tasks/review/2026/12/21/fleet-template-conformance.md`, findings 1 and 5.

## What was done

- `python/entrypoint/format.sh` runs `ruff check --fix` and `ruff format` with the
  `status=0; … || status=1; exit $status` shape, so a lint failure is no longer hidden
  by a successful format.
- A `.dockerignore` in each of the 13 language folders whose `Dockerfile` copies `src/`:
  `.git`, `output`, `**/elpa`, `*.tar`, and the language's build folders from its
  `.gitignore` (none of them a `COPY` source, checked against each `Dockerfile`).
- `CLAUDE.md`: the Markdown is formatted from the root with `tools/format-markdown.sh`.

## Verification

`make image` in `python/` built with the new `.dockerignore`. In that image, `format.sh`
exits 0 on the tree and changes nothing; with a probe file holding an undefined name in
`src/`, `ruff check` reports F821 and `format.sh` exits 1. The other twelve images were
not rebuilt: their `.dockerignore` excludes no path their `Dockerfile` copies.
