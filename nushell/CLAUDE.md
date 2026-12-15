# texExpToPng — Nushell

The **Nushell** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original as a Nushell script.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (`nu --lsp`). No
dependency on the sibling folders.

## Status

- **Language:** Nushell (no compile step — the script is the program).
- **Deps:** none beyond `latex`/`dvipng` (TeX Live). Uses nu's own builtins (`open`,
  `save`, `complete`, spread `...$args`).
- Source: `src/texExpToPng.nu`. Installed to `/usr/local/bin/texExpToPng`.

## How it works

`src/texExpToPng.nu` (a `def main [...]`):

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (nu flags),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `^latex formula.tex` → `formula.dvi` (checked via `| complete`),
4. `^dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

A non-zero subprocess exit (from `complete`) prints "<tool> command failed" + stderr and
aborts.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` uses the built-in **eglot** with **`nu --lsp`** (Nushell's built-in language
  server); `nushell-mode` for syntax; `company` completion.

## Build / container workflow

Fedora-45 + podman template. No compile: the Dockerfile downloads the static Nushell
binary to `/opt/nushell` (→ `nu` on PATH), installs `nushell-mode` via MELPA, adds TeX
Live, and copies `src/texExpToPng.nu` onto `PATH`. `make example` runs the installed
script; `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (`nu-check`),
`example`, `update-emacs-packages`, `image-export`/`image-import`.
