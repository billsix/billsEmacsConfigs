# texExpToPng — Ksh

The **Ksh** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original as a shell script.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (bash-language-server
LSP). No dependency on the sibling folders.

## Coding standard

github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/shell-coding-standard.md`. `make format` is the gate:
shfmt rewrites the scripts (options in `.editorconfig`), then ShellCheck lints them
(optional checks in `.shellcheckrc`); it fails if either step fails. Error strategy:
strict mode, and every failure goes through `die`, which prints one line to stderr and
exits 1. Every function uses ksh93's `function name {` form so its `typeset` variables
are local.

## Status

- **Language:** Ksh (no compile step — the script is the program).
- **Deps:** none beyond coreutils + `latex`/`dvipng` (TeX Live).
- Source: `src/texExpToPng`. Installed to `/usr/local/bin/texExpToPng`.

## How it works

`src/texExpToPng`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (a `case` loop),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints "<tool> command failed" and exits 1; so do an unknown
flag and a flag missing its value.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `sh-mode`/`bash-ts-mode` to **lsp-mode** with **bash-language-server**
  (installed globally via npm at image build); `company` completion.

## Build / container workflow

Fedora-45 + podman template. There's no compile: the Dockerfile installs ShellCheck +
TeX Live (dnf), shfmt (pinned release binary, `entrypoint/install-shfmt.sh`),
bash-language-server (npm, pinned) and copies `src/texExpToPng` onto `PATH`.
`make example` runs the installed script; `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (shfmt +
ShellCheck), `example`, `update-emacs-packages`, `image-export`/`image-import`.
