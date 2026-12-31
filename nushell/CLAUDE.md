# texExpToPng — Nushell

The **Nushell** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original as a Nushell script.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (`nu --lsp`). No
dependency on the sibling folders.

**Coding standard:** github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/nushell-coding-standard.md`. Read it before changing
the Nushell.

## Status

- **Language:** Nushell (no compile step — the script is the program).
- **Deps:** none beyond `latex`/`dvipng` (TeX Live). Uses nu's own builtins (`open`,
  `save`, `complete`, spread `...$args`).
- Source: `src/texExpToPng.nu`. Installed to `/usr/local/bin/texExpToPng`.
- Tests: `@example … --result` on the exported `texexptopng-dvipng-args`, run by
  `tools/check-examples.nu` (the checker from the coding standard).
- The flag names (`--exp`, `--bg`, `--fg`) are the ones every texExpToPng port shares,
  so they keep their short spelling.

## How it works

`src/texExpToPng.nu` (a `def main [...]`):

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (nu flags),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `^latex formula.tex` → `formula.dvi` (checked via `| complete`),
4. `^dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

**Errors:** a failing external command is captured with `| complete`; `texexptopng-run`
raises it with `error make` ("<tool> command failed" plus its stderr), as `main` does
for a bad command line. An uncaught error ends the script with exit status 1; nothing
calls `exit`.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` uses the built-in **eglot** with **`nu --lsp`** (Nushell's built-in language
  server); `nushell-mode` for syntax; `company` completion.

## Build / container workflow

Fedora-45 + podman template. No compile: the Dockerfile downloads the static Nushell
binary to `/opt/nushell` (→ `nu` on PATH), installs `nushell-mode` via MELPA, adds TeX
Live, and copies `src/texExpToPng.nu` onto `PATH`. `make example` runs the installed
script; `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format`
(`nu-check --debug` on every `.nu` file, then the `@example` checker; fails if any step
fails), `example`, `update-emacs-packages`, `image-export`/`image-import`.
