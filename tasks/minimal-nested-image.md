# Lean image for nested-podman builds — what "minimal" means for billsEmacsConfigs

**Status:** proposed — research done 2026-09-10 (survey of the Dockerfile + Makefile
from the runClaudeInContainer sandbox); **implementation needs go-ahead**. One of the
per-project children of runClaudeInContainer
`tasks/minimal-image-for-nested-podman-standard.md` (the convention: every
optional-feature build flag defaults to its lean value when `NESTED_PODMAN=1`); the
fleet-wide findings table is runClaudeInContainer
`tasks/reference/minimal-nested-images.md`. Created 2026-09-10 at the maintainer's
request (William Emerison Six <billsix@gmail.com>: "go through all of my projects with
CLAUDE.md … research what a minimal nested podman container would be for them").

**Priority:** 6

**Difficulty:** 2

## BLUF

Make `make image` inside a sandbox (which exports `NESTED_PODMAN=1`) build a lean image
that fits the nested RAM store and still runs this project's gate, while a host
`make image` stays byte-identical — via the idiom
`FLAG ?= $(if $(filter 1,$(NESTED_PODMAN)),0,1)` on each optional-feature flag (the
`PODMAN_RUN_FLAGS` pattern applied to build flags; reference implementation:
runCrushInContainer `client/Makefile`, `FULL_TOOLCHAIN`). Done = the flags below carry
the nested-aware default, a nested `make image` builds and passes the gate, both image
sizes are measured and recorded here and in `CLAUDE.md`.

## Context — read first

- runClaudeInContainer `tasks/reference/minimal-nested-images.md` — the standard, the
  idiom, the rules (a project's *gates* and *product build deps* are never trimmed; only
  editors, docs toolchains, notebooks, GUI extras), and every project's row.
- This repo's `Dockerfile`, `Makefile` (flag block + `image` target),
  `entrypoint/*install*.sh`.
- The flag-coverage rule (cross-project `CLAUDE.md` › "Verification gates in nested
  containers"): a lean build verifies nothing about the layers it skips — when a change
  touches what a skipped layer consumes, build with that flag ON.

## Findings (2026-09-10)

**What the image installs today.** Twenty language folders, each a texExpToPng-shaped
project: `USE_EMACS=1` (plain `=`) gating emacs + a vendored MELPA config, plus that
language's toolchain and TeX. Emacs+LSP *is* the point of these folders; the CLI they
wrap is the part an agent can build and test nested.

**What "minimal" is here.** `USE_EMACS` → 0 when nested, in all twenty Makefiles — the
lean image builds and runs the CLI; the Emacs config (which needs MELPA, i.e. the
network, at build time anyway) is the host's business. Decided 2026-09-10 (William
Emerison Six <billsix@gmail.com>: "sure, turn it off"): Emacs is **off** nested.

**Notes.** Sequence after texExpToPng (the reference template) so the two stay
identical.

## Plan

- [ ] One codemod over `*/Makefile`: `USE_EMACS=1` →
  `USE_EMACS ?= $(if $(filter 1,$(NESTED_PODMAN)),0,1)` (save under `tasks/adhoc/`,
  idempotent, run twice).
- [ ] Nested-build two samples (`c`, `python`); measure; note in the root `CLAUDE.md`
  conventions.
- [ ] Record both sizes (host full vs nested lean) here and in `CLAUDE.md`; add the
  standard's one-line rule to `CLAUDE.md` ("nested = lean image automatically; `FLAG=1`
  overrides").

## Open questions

None — the standard's decisions (dnf-only, gates never trimmed) were the maintainer's on
2026-09-10; anything project-specific to decide is flagged inline above.
