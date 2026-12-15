# texExpToPng — Ruby

The **Ruby** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original as a Ruby script.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (ruby-lsp). No
dependency on the sibling folders.

## Status

- **Language:** Ruby (Fedora `ruby`; no compile step — the script is the program).
- **Deps:** stdlib `OptionParser` only (no gems for the app). Runtime shells out to
  **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/texExpToPng.rb`. Installed to `/usr/local/bin/texExpToPng`.

## How it works

`src/texExpToPng.rb`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (`OptionParser`),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

A failed subprocess (`system` returns false) prints "<tool> command failed" and aborts.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `ruby-mode`/`ruby-ts-mode` to **lsp-mode** with **ruby-lsp**
  (installed as a gem at image build, on PATH); `company` completion.

## Build / container workflow

Fedora-45 + podman template. No compile: the Dockerfile installs `ruby` + `ruby-lsp`
(gem) + TeX Live and copies `src/texExpToPng.rb` onto `PATH`. `make example` runs the
installed script; `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (rubocop /
`ruby -c`), `example`, `update-emacs-packages`, `image-export`/`image-import`.
