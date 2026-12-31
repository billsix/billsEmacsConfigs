# texExpToPng — Java

The **Java** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `picocli`.

**Coding standard:** github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/java-coding-standard.md` (every local carries its
declared type; no `var`).

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (Eclipse JDT LS via
lsp-java). No dependency on the sibling folders.

## Status

- **Language:** Java 25 (`maven.compiler.release`, the LTS the image's
  `java-25-openjdk-devel` provides), Maven (`maven-shade-plugin` → runnable uber jar).
- **Dep:** [`picocli`](https://picocli.info) for the CLI. Runtime shells out to
  **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/main/java/texexptopng/Main.java`. Artifact `target/texexptopng.jar`.

## How it works

`Main.java`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (picocli),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

**Errors:** a usage error is a picocli parse error or, for the missing `--exp`/`--file`,
a return code of 1 from `call`. A failure while rendering (a tool that exits non-zero,
"<tool> command failed", or an unreadable file) is an `IOException` that reaches `main`,
whose execution-exception handler prints its message once and exits 1. No helper calls
`System.exit`.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `java-mode` to **lsp-mode** via **lsp-java** with
  `lsp-java-server-install-dir` set to **/opt/jdtls** (pre-installed at image build, so
  no runtime download); `company` completion.

## Build / container workflow

Fedora-45 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`java-25-openjdk-devel`, `maven-openjdk25`, TeX Live)
it downloads jdtls and the pinned google-java-format 2.0.0
(`entrypoint/install-google-java-format.sh`; 1.24.0 crashes on JDK 25), then COPYs
`pom.xml`, `.mvn/` and `src/` and runs `mvn package` (pulling picocli, Error Prone and
the build plugins into `~/.m2`, a committed layer) → shaded jar, plus a `texExpToPng`
wrapper on PATH (`java -jar …`). So `make example` runs the prebuilt jar, and
`make shell` works off the bat.

**Gate:** the build compiles with `-Xlint:all -Werror` and Error Prone 2.54.0 (its
`jdk.compiler` exports are in `.mvn/jvm.config`), so `make image` fails on a warning.
`make format` rewrites every `.java` file with google-java-format; `make check` runs it
with `--dry-run --set-exit-if-changed`, rewriting nothing. No tests yet (JUnit Jupiter
is the guide's form).

Targets: `help` (default), `image`, `shell` (formats first), `format`, `check`,
`example`, `update-emacs-packages`, `image-export`/`image-import`.
