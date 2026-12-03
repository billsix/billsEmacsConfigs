# texExpToPng — Racket

The **Racket** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original (the Lisp of the collection).

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (racket-langserver).
No dependency on the sibling folders.

## Status

- **Language:** Racket (Fedora `racket`), compiled to a launcher with `raco exe`.
- **Deps:** standard library only (`racket/cmdline`, `racket/system`). Runtime shells
  out to **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/texExpToPng.rkt`. Binary `texExpToPng`.

## How it works

`src/texExpToPng.rkt`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (`command-line`),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

`system*` returning `#f` (non-zero exit) prints "<tool> command failed" and aborts.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `racket-mode` to **lsp-mode** with **racket-langserver** (installed
  via `raco pkg` at image build; started as `racket -l racket-langserver`); `company`
  completion.

## Build / container workflow

Fedora-44 + podman template. **All building + package installs happen in the
Dockerfile:** after `racket` + TeX Live it `raco pkg install`s racket-langserver, then
COPYs `src/` and `raco exe` compiles the launcher to `/usr/local/bin`. So `make example`
runs the prebuilt binary, and `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (raco fmt /
`raco expand` check), `example`, `update-emacs-packages`, `image-export`/`image-import`.
