# texExpToPng — Bash

The **Bash** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original as a shell script.

**Coding standard:** github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/shell-coding-standard.md`, with
`shell-and-gate-scripts.md` for `entrypoint/format.sh`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (bash-language-server
LSP). No dependency on the sibling folders.

## Status

- **Language:** Bash (no compile step — the script is the program).
- **Deps:** none beyond coreutils + `latex`/`dvipng` (TeX Live).
- Source: `src/texExpToPng`. Installed to `/usr/local/bin/texExpToPng`.

## How it works

`src/texExpToPng`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (a `case` loop in
   `main`, called behind a source guard so a test can `source` the file),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

**Errors:** `set -euo pipefail`, plus an explicit `if ! cmd` check wherever the message
matters; every error goes through `die`, which prints to stderr and exits 1. A usage
error (an unknown option, an option without its value, a missing required one) and a
failed `latex` or `dvipng` ("<tool> command failed") both exit 1.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `sh-mode`/`bash-ts-mode` to **lsp-mode** with **bash-language-server**
  (installed globally via npm at image build); `company` completion.

## Build / container workflow

Fedora-45 + podman template. There's no compile: the Dockerfile installs
bash-language-server (npm), ShellCheck (dnf), shfmt (the pinned upstream binary, by
`entrypoint/install-shfmt.sh`, since Fedora 45 does not package it) and TeX Live, and
copies `src/texExpToPng` onto `PATH`. `make example` runs the installed script;
`make shell` works off the bat.

**Gate:** `make format` rewrites `src/texExpToPng` with shfmt (options in
`.editorconfig`, four-space indent) and lints it with ShellCheck (optional checks in
`.shellcheckrc`); `make check` is the same with `shfmt -d`, rewriting nothing. Both fail
if any step fails, including a missing tool. No tests yet (bats is the guide's form).

Targets: `help` (default), `image`, `shell` (formats first), `format`, `check`,
`example`, `update-emacs-packages`, `image-export`/`image-import`.
