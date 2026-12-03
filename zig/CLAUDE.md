# texExpToPng — Zig

The **Zig** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (zls). No dependency
on the sibling folders.

## Status

- **Language:** Zig 0.16 (Fedora `zig`).
- **Deps:** standard library only (manual arg parsing, `std.process.Child`). Runtime
  shells out to **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/main.zig`. Binary `texExpToPng`.

## How it works

`src/main.zig`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (a `while` loop),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

A non-zero subprocess exit prints "<tool> command failed" and aborts.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `zig-mode` to **lsp-mode** with **zls** (0.16.0, matching Fedora's
  zig; installed to `/usr/local/bin` at image build); `company` completion.

## Build / container workflow

Fedora-44 + podman template. **All building happens in the Dockerfile:** after the
toolchain (`zig`, TeX Live) it downloads zls, then COPYs `src/` and
`zig build-exe … -O ReleaseSafe` installs the binary to `/usr/local/bin`. So
`make example` runs the prebuilt binary, and `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (zig fmt),
`example`, `update-emacs-packages`, `image-export`/`image-import`.
