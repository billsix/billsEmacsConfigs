# texExpToPng — Scala

The **Scala** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `scopt`.

**Coding standard:** github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/scala-coding-standard.md` (every `val` and `def`
carries its type).

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (Metals LSP). No
dependency on the sibling folders.

## Status

- **Language:** Scala 3.10.1 (a current release, as the guide asks of an application),
  built with scala-cli (`--assembly` fat jar). Compiles and runs on Fedora's stock JVM
  (java-25; `//> using jvm system`).
- **Dep:** [`scopt`](https://github.com/scopt/scopt) for the CLI. Runtime shells out to
  **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/texExpToPng.scala`; the `//> using` directives (Scala version, JVM,
  scopt, compiler options) are in `src/project.scala`. Artifact `texExpToPng.jar`.

## How it works

`src/texExpToPng.scala`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (scopt),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

**Errors:** `run` throws `ToolFailed("<tool> command failed")` when a tool exits
non-zero; `main` catches it once, prints the message and exits 1. A usage error
(scopt's, or a missing `--exp`/`--file`) prints its message in `main` and exits 1.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `scala-mode` to **lsp-mode** via **lsp-metals**, driving **Metals**
  (installed via coursier at image build, on PATH); `company` completion.

## Build / container workflow

Fedora-45 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`java-25-openjdk-devel`, TeX Live) it downloads
scala-cli + coursier and installs Metals, then COPYs `.scalafmt.conf` and `src/`;
`scala-cli package` (pulling Scala + scopt from Maven Central) builds a fat jar, and a
`scala-cli fmt` of the baked copy downloads the pinned scalafmt. The coursier cache is
in the image layers, so `make format` works offline. A `texExpToPng` wrapper goes on
PATH (`java -jar …`). So `make example` runs the prebuilt jar, and `make shell` works
off the bat.

**Gate:** the build compiles with
`-Werror -Wunused:all -Wnonunit-statement -Wshadow:all -deprecation -feature`, so
`make image` fails on a warning. `make format` runs `scala-cli fmt .` (scalafmt 3.11.5,
pinned in `.scalafmt.conf`: 100 columns, trailing commas); `make check` runs
`scala-cli fmt --check .`, rewriting nothing. They format `.`, not `src`, because
scala-cli reads `.scalafmt.conf` only from the workspace root. No tests yet (munit is
the guide's form).

Targets: `help` (default), `image`, `shell` (formats first), `format`, `check`,
`example`, `update-emacs-packages`, `image-export`/`image-import`.
