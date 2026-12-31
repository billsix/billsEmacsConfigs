# texExpToPng — Racket

The **Racket** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original (the Lisp of the collection).

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (racket-langserver).
No dependency on the sibling folders.

**Coding standard:** github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/racket-coding-standard.md`. Read it before changing
the Racket.

## Status

- **Language:** Typed Racket (`#lang typed/racket/base`; Fedora `racket`, 9.3), compiled
  to a launcher with `raco exe`, which runs the `main` submodule.
- **Deps:** the Racket distribution only (`racket/cmdline`, `racket/system`,
  `racket/file`, `typed/rackunit`). Runtime shells out to **`latex`** and **`dvipng`**
  (TeX Live).
- Source: `src/texExpToPng.rkt`. Binary `texExpToPng`. Its `test` submodules sit beside
  the functions they check (`raco test`).
- Gate tools, not in Fedora: `raco fmt` (the `fmt` package, width 102) and `raco review`
  (the `review` package), pinned by commit in `entrypoint/install-racket-gate-tools.sh`.

## How it works

`src/texExpToPng.rkt`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (`command-line`),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

**Errors:** `raise-user-error`. `run` raises one when a program is missing or exits
non-zero ("<tool> command failed"), as does the flag validation; the `main` submodule
catches `exn:fail:user` and `exn:fail:filesystem`, prints the message to stderr and
exits 1. Only `main` calls `exit`.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `racket-mode` to **lsp-mode** with **racket-langserver** (installed
  via `raco pkg` at image build; started as `racket -l racket-langserver`); `company`
  completion.

## Build / container workflow

Fedora-45 + podman template. **All building + package installs happen in the
Dockerfile:** after `racket` + TeX Live it `raco pkg install`s racket-langserver and the
pinned gate tools, then COPYs `src/`, runs `raco test` and `raco exe` compiles the
launcher to `/usr/local/bin`. So `make example` runs the prebuilt binary, and
`make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (`raco fmt -i`,
then a `raco fmt` diff check, `raco review`, `raco make`, `raco test`; fails if any step
fails), `example`, `update-emacs-packages`, `image-export`/`image-import`.
