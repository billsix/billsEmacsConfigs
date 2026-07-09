# texExpToPng — Kotlin

The **Kotlin** implementation of texExpToPng and one of the per-language folders
in `billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a
LaTeX/TeX math expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` →
`dvipng`. Port of the C original, written with `clikt`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/`
(kotlin-language-server LSP). No dependency on the sibling folders.

## Status

- **Language:** Kotlin/JVM (bytecode target 21), Gradle 9.6.1 (Kotlin DSL) with
  the `application` plugin's `installDist` distribution. Runs on Fedora's stock
  JDK 25.
- **Dep:** [`clikt`](https://ajalt.github.io/clikt/) for the CLI. Runtime shells
  out to **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/main/kotlin/Main.kt`. Launcher
  `build/install/texexptopng/bin/texexptopng`.

## How it works

`Main.kt`:
1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (clikt),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints "<tool> command failed" and aborts.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `kotlin-mode` to **lsp-mode** with the fwcd
  **kotlin-language-server** (installed under `/opt/server`, on PATH at image
  build); `company` completion.

## Build / container workflow

Fedora-44 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`java-latest-openjdk-devel`, TeX Live) it
downloads Gradle + kotlin-language-server + ktlint, then COPYs the Gradle files +
`src/` and `gradle shadowJar` (pulling the Kotlin/shadow plugins + clikt) builds
the fat jar, plus a `texExpToPng` wrapper on PATH (`java -jar …`). So `make
example` runs the prebuilt jar, and `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (ktlint),
`example`, `update-emacs-packages`, `image-export`/`image-import`.
