# texExpToPng — Java

The **Java** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `picocli`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (Eclipse JDT LS via
lsp-java). No dependency on the sibling folders.

## Status

- **Language:** Java 17, Maven (`maven-shade-plugin` → runnable uber jar).
- **Dep:** [`picocli`](https://picocli.info) for the CLI. Runtime shells out to
  **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/main/java/texexptopng/Main.java`. Artifact `target/texexptopng.jar`.

## How it works

`Main.java`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (picocli),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints "<tool> command failed" and aborts.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `java-mode` to **lsp-mode** via **lsp-java** with
  `lsp-java-server-install-dir` set to **/opt/jdtls** (pre-installed at image build, so
  no runtime download); `company` completion.

## Build / container workflow

Fedora-45 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`java-latest-openjdk-devel`, `maven`, TeX Live) it
downloads jdtls + google-java-format, then COPYs `pom.xml` + `src/` and `mvn package`
(pulling picocli + build plugins into the image's `~/.m2`) → shaded jar, plus a
`texExpToPng` wrapper on PATH (`java -jar …`). So `make example` runs the prebuilt jar,
and `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format`
(google-java-format), `example`, `update-emacs-packages`, `image-export`/`image-import`.
