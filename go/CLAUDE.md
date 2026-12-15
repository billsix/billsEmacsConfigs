# texExpToPng — Go

The **Go** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written idiomatically with `spf13/pflag`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (gopls LSP). No
dependency on the sibling language folders.

## Status

- **Language:** Go (module `texexptopng`).
- **Dep:** [`spf13/pflag`](https://github.com/spf13/pflag) for GNU-style flags. Runtime
  shells out to **`latex`** and **`dvipng`** (TeX Live).
- Source: `main.go`. Binary `texExpToPng`.

## How it works

`main.go`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (pflag),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints the tool's output and aborts (mirrors the C original).

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `go-mode` to **lsp-mode** with **gopls** (installed to
  `/usr/local/bin` via `go install` at image build); `company` completion.

## Build / container workflow

Fedora-45 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`golang`, TeX Live) it `go install`s gopls, then
COPYs `go.mod` + `main.go` and `go mod download` + `go build` (pulling `pflag` into the
image's module cache) and installs the binary to `/usr/local/bin`. So `make example`
runs the prebuilt binary, and `make shell` works off the bat (binary on PATH, deps
cached so gopls runs offline).

Targets: `help` (default), `image`, `shell` (formats first), `format` (gofmt),
`example`, `update-emacs-packages`, `image-export`/`image-import`.
