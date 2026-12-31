# texExpToPng — Swift

The **Swift** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `swift-argument-parser`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (sourcekit-lsp via
eglot). No dependency on the sibling folders.

## Coding standard

github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/swift-coding-standard.md`. `make format` is the gate:
`swift format` rewrites and then lints `--strict` (`.swift-format`), SwiftLint lints
`--strict` (`.swiftlint.yml`, which carries the annotate-every-binding rule), and
`swift build` compiles with warnings as errors; it fails if any step fails or a tool is
missing. Error strategy: the nested `execute` throws `ToolFailure`; `run()` reports it
and throws `ExitCode(1)`.

## Status

- **Language:** Swift 6.1.2 (Swift Package Manager). Uses swift.org's `fedora39`
  toolchain tarball, which runs on Fedora 45. Fedora 45 also packages Swift
  (`swift-lang` 6.3.2, with `sourcekit-lsp` and `swift-format`); the image does not use
  it.
- **Dep:** [`swift-argument-parser`](https://github.com/apple/swift-argument-parser)
  (pinned `exact:` in `Package.swift`, resolved in the committed `Package.resolved`) for
  the CLI. Runtime shells out to **`latex`** and **`dvipng`** (TeX Live).
- Source: `Sources/texExpToPng/TexExpToPng.swift`. Binary `texExpToPng`.

## How it works

`TexExpToPng.swift`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (ArgumentParser),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints "<tool> command failed" and exits 1.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` uses the built-in **eglot** with **sourcekit-lsp** (from the Swift
  toolchain, on PATH at image build); `company` completion.

## Build / container workflow

Fedora-45 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain deps + TeX Live, it downloads the Swift 6.1.2
`fedora39` toolchain to `/opt/swift` and SwiftLint (pinned release binary,
`entrypoint/install-swiftlint.sh`), then COPYs `Package.swift` + `Sources/` and
`swift build -c release` (pulling swift-argument-parser via SPM) and installs the binary
to `/usr/local/bin`. So `make example` runs the prebuilt binary, and `make shell` works
off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (swift-format +
SwiftLint + build), `example`, `update-emacs-packages`, `image-export`/`image-import`.
