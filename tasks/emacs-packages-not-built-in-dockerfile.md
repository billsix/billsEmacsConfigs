# Emacs packages are not installed or compiled in any folder's Dockerfile

**Status:** in progress
**Priority:** 3
**Difficulty:** 2
Created 2026-11-08 (William Emerison Six <billsix@gmail.com> asked for it).
**Part of:** github.com/billsix/runClaudeInContainer `tasks/emacs-contract-conformance.md` (item 1, the
build-time MELPA install, and item 5, the run-time compile — "all 20 billsEmacsConfigs folders").

## BLUF

Every language folder's `Dockerfile` runs `emacs --batch --load install-melpa-packages.el` under
`USE_EMACS=1`, downloading and byte-compiling the MELPA set at image build, although `make shell` mounts
the vendored `.emacs.d/` over `/root/.emacs.d`. Done = no folder's image installs packages, every
`init.el` byte-compiles the vendored `elpa/` on Emacs's first start, and representative images build and
start Emacs cleanly.

## Context

- The Emacs contract: the `emacs-container-contract.md` reference doc in github.com/billsix/runClaudeInContainer
  `tasks/reference/`. Worked example: github.com/billsix/Craft
  `tasks/archive/2026/11/08/emacs-packages-not-built-in-dockerfile.md`.
- Survey (2026-11-08): all 20 folders are uniform. Each `Dockerfile` has the line
  `COPY entrypoint/dotfiles/.emacs.d/install-melpa-packages.el /root/.emacs.d/install-melpa-packages.el`
  and one `emacs --batch --load /root/.emacs.d/install-melpa-packages.el && \` line inside the
  `USE_EMACS` `if`; each Makefile mounts the whole `.emacs.d/` in `shell` and `update-emacs-packages`;
  each `init.el` starts with `(package-initialize)` and has no run-time compile; each `.gitignore`
  ignores `*.elc`; no folder `COPY`s a directory that would bake `elpa/`.

## Decisions

- **One idempotent codemod** (`tasks/adhoc/emacs-packages-not-built-in-dockerfile/codemod.sh`) applies the
  same three edits per folder: delete the two `Dockerfile` lines, add
  `(byte-recompile-directory package-user-dir 0)` after `(package-initialize)`.
- **Keep the whole-`.emacs.d` mount** (no Emacs config is baked, so config edits stay live).
- **Verification scope:** a full `make image` for `c/` (the reference template every folder was cloned
  from) and `bash/` (the smallest image). The other 18 are verified by diff identity: each folder's
  change must be exactly the same three-line delta. Building all 20 language toolchains would take hours
  for a change that touches none of them.

## Plan

1. Write and run the codemod; prove a second run changes nothing.
2. Update `CLAUDE.md`/`README.md` where they describe the build-time install.

## Verification

- Codemod idempotent (second run: empty `git diff` delta).
- Every folder's diff has the same shape (`-` the two `Dockerfile` lines, `+` the one `init.el` line).
- `c/` and `bash/`: `make image` with no MELPA fetch; Emacs in batch against the mount exits 0 and
  compiles `.elc` into the host `elpa/`; `git status` clean.

## Open questions

None.
