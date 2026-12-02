# texExpToPng — Scala

The **Scala** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `scopt`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (Metals LSP). No
dependency on the sibling folders.

## Status

- **Language:** Scala 3.5.2, built with scala-cli (`--assembly` fat jar). Runs on
  Fedora's stock JVM (java-25).
- **Dep:** [`scopt`](https://github.com/scopt/scopt) for the CLI. Runtime shells out to
  **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/texExpToPng.scala` (with `//> using` directives). Artifact
  `texExpToPng.jar`.

## How it works

`src/texExpToPng.scala`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (scopt),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

A non-zero subprocess exit prints "<tool> command failed" and aborts.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `scala-mode` to **lsp-mode** via **lsp-metals**, driving **Metals**
  (installed via coursier at image build, on PATH); `company` completion.

## Build / container workflow

Fedora-44 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`java-25-openjdk-devel`, TeX Live) it downloads
scala-cli + coursier and installs Metals, then COPYs `src/` and `scala-cli package`
(pulling Scala + scopt from Maven Central) builds a fat jar, plus a `texExpToPng`
wrapper on PATH (`java -jar …`). So `make example` runs the prebuilt jar, and
`make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (scala-cli fmt),
`example`, `update-emacs-packages`, `image-export`/`image-import`.
