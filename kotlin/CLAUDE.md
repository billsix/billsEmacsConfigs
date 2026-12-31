# texExpToPng — Kotlin

The **Kotlin** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `clikt`.

**Coding standard:** github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/kotlin-coding-standard.md` (every binding carries its
type, delegated properties and expression-bodied functions included).

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/`
(kotlin-language-server LSP). No dependency on the sibling folders.

## Status

- **Language:** Kotlin/JVM (bytecode target 21), Gradle 9.6.1 (Kotlin DSL) with the
  `application` plugin's `installDist` distribution. Runs on Fedora's stock JDK 25.
- **Dep:** [`clikt`](https://ajalt.github.io/clikt/) for the CLI. Runtime shells out to
  **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/main/kotlin/TexExpToPng.kt` (main class `TexExpToPngKt`). Launcher
  `build/install/texexptopng/bin/texexptopng`.

## How it works

`TexExpToPng.kt`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (clikt),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

**Errors:** clikt's: a usage error (including a missing `--exp`/`--file`) throws
`UsageError`, and a tool that exits non-zero throws
`CliktError("<tool> command failed")`; clikt's `main` prints either and exits 1. Nothing
calls `exitProcess`.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `kotlin-mode` to **lsp-mode** with the fwcd **kotlin-language-server**
  (installed under `/opt/server`, on PATH at image build); `company` completion.

## Build / container workflow

Fedora-45 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`java-25-openjdk-devel`, TeX Live) it downloads
Gradle + kotlin-language-server, installs the pinned ktlint 1.8.0 and detekt-cli 1.23.8
(`entrypoint/install-gate-tools.sh`), then COPYs the Gradle files + `src/` and
`gradle installDist` (pulling the Kotlin plugin + clikt into `~/.gradle`, a committed
layer) builds the application distribution, plus a `texExpToPng` wrapper on PATH. So
`make example` runs the prebuilt launcher, and `make shell` works off the bat.

**Gate:** the build compiles with `allWarningsAsErrors` and `extraWarnings`, so
`make image` fails on a warning. `make format` rewrites `src/**/*.kt` and `*.kts` with
ktlint (`.editorconfig`: 100 columns), then runs detekt's default rules; `make check`
runs ktlint without `--format`, rewriting nothing, then detekt. detekt runs without type
resolution: 1.23.8 is built against Kotlin 2.0.21 and the build uses 2.2.20, so the
rules that need types (`NoNameShadowing`) are off. No tests yet (kotlin.test is the
guide's form).

Targets: `help` (default), `image`, `shell` (formats first), `format`, `check`,
`example`, `update-emacs-packages`, `image-export`/`image-import`.
