# texExpToPng — Bash

The **Bash** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX
math expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`.
Port of the C original as a shell script.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/`
(bash-language-server LSP). No dependency on the sibling folders.

## Status

- **Language:** Bash (no compile step — the script is the program).
- **Deps:** none beyond coreutils + `latex`/`dvipng` (TeX Live).
- Source: `src/texExpToPng`. Installed to `/usr/local/bin/texExpToPng`.

## How it works

`src/texExpToPng`:
1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (a `case` loop),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints "<tool> command failed" and aborts.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `sh-mode`/`bash-ts-mode` to **lsp-mode** with
  **bash-language-server** (installed globally via npm at image build); `company`
  completion.

## Build / container workflow

Fedora-44 + podman template. There's no compile: the Dockerfile installs
bash-language-server (npm) + shfmt + TeX Live and copies `src/texExpToPng` onto
`PATH`. `make example` runs the installed script; `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (shfmt),
`example`, `update-emacs-packages`, `image-export`/`image-import`.
