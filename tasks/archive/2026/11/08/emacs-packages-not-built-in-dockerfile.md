# Emacs packages are not installed or compiled in any folder's Dockerfile

Done 2026-11-08 (William Emerison Six <billsix@gmail.com> asked for it). Part of
github.com/billsix/runClaudeInContainer `tasks/emacs-contract-conformance.md` (the
build-time MELPA install and the run-time compile items, which named all 20
billsEmacsConfigs folders).

## What was wrong

Every language folder's `Dockerfile` copied `install-melpa-packages.el` and ran
`emacs --batch --load /root/.emacs.d/install-melpa-packages.el` under `USE_EMACS=1`: a
network download plus byte-compile of the MELPA set at image build. Each Makefile then
mounted the folder's vendored `.emacs.d/` over `/root/.emacs.d`, so the result was never
used.

## What changed

The 20 folders were uniform (same `COPY` line, same `emacs --batch` line inside the
`USE_EMACS` `if`, same whole-`.emacs.d` mount, `init.el` starting with
`(package-initialize)`, `*.elc` already gitignored, no directory `COPY` that could bake
`elpa/`). One idempotent codemod
(`tasks/adhoc/emacs-packages-not-built-in-dockerfile/codemod.sh`, removed in the archive
commit) made the same three-line change in each folder:

- `Dockerfile`: deleted the `install-melpa-packages.el` `COPY` and the `emacs --batch`
  line; `USE_EMACS` now installs only the Emacs binary.
- `init.el`: `(byte-recompile-directory package-user-dir 0)` after
  `(package-initialize)`, so the first Emacs start in `make shell` compiles the vendored
  packages into the mounted host `elpa/`.

The whole-`.emacs.d` mount stays (no Emacs config is baked, so config edits stay live).
`CLAUDE.md` "Conventions" records the rule.

## Verification (2026-11-08, nested podman in the runClaudeInContainer sandbox)

- The codemod is idempotent: a second run left the diff byte-identical. The diff is
  exactly 20 × the same three lines (2 removed per `Dockerfile`, 1 added per `init.el`).
- Full `make image` for `c/` (the reference template every folder was cloned from) and
  `bash/` (the smallest image): both succeeded with no MELPA fetch; neither image has
  `/root/.emacs.d`.
- Emacs in batch with each folder's `.emacs.d` mount, `--network=none`
  (runClaudeInContainer `tasks/adhoc/emacs-no-build-time-compile/emacs-start-check.sh`):
  exit 0, 317 (`c/`) and 308 (`bash/`) `.elc` in the host `elpa/`; no untracked files.
- `tools/check_helm_file_at_point.sh` (runClaudeInContainer) on `c/` and `bash/`: 7/7.
- Not built: the other 18 folders' images (each a different language toolchain). Their
  change is the identical three lines, so a `c/`/`bash/` pass covers them.
- Found, not fixed (contract-level): the run-time compile logs
  `Cannot open load file … compat-macs.el` for compat's `compat-26.el`…`compat-30.el` on
  every start; harmless on Emacs 31.
