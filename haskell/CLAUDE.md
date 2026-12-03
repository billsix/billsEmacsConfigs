# texExpToPng — Haskell

The **Haskell** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `optparse-applicative`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/`
(haskell-language-server LSP). No dependency on the sibling folders.

## Status

- **Language:** Haskell (GHC 9.10, Cabal). Uses Fedora's stock GHC.
- **Dep:**
  [`optparse-applicative`](https://hackage.haskell.org/package/optparse-applicative) for
  the CLI (`process` for subprocesses). Runtime shells out to **`latex`** and
  **`dvipng`** (TeX Live).
- Source: `src/Main.hs`. Binary `texExpToPng`.

## How it works

`src/Main.hs`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (optparse-applicative),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

A non-zero subprocess exit prints "<tool> command failed" and aborts.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `haskell-mode` to **lsp-mode** via **lsp-haskell**, driving
  **haskell-language-server** (installed to `/opt/hls`, on PATH at image build); the
  wrapper selects the binary matching the project's GHC. `company` completion.

## Build / container workflow

Fedora-44 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`ghc`, `cabal-install`, TeX Live) it downloads
haskell-language-server, then COPYs the `.cabal` + `src/` and `cabal install` (pulling
optparse-applicative from Hackage) installs the binary to `/usr/local/bin`. So
`make example` runs the prebuilt binary, and `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (ormolu/fourmolu
if present), `example`, `update-emacs-packages`, `image-export`/`image-import`.
