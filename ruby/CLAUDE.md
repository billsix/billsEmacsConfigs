# texExpToPng — Ruby

The **Ruby** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original as a Ruby script.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (ruby-lsp). No
dependency on the sibling folders.

**Coding standard:** github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/ruby-coding-standard.md`. Read it before changing the
Ruby.

## Status

- **Language:** Ruby (Fedora 45's `ruby`, 4.0; no compile step — the script is the
  program).
- **Deps:** stdlib `OptionParser` only (no gems for the app). Runtime shells out to
  **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/tex_exp_to_png.rb` (module `TexExpToPng`; its run sequence is `main`,
  called under the `$PROGRAM_NAME == __FILE__` guard). Installed to
  `/usr/local/bin/texExpToPng`.
- Types: RBS signatures in `sig/`, checked by Steep (`Steepfile`); every local carries a
  `#:` type assertion.
- Tests: minitest, `test/test_tex_exp_to_png.rb`.
- Gate tools: RuboCop (`.rubocop.yml`), Steep and minitest, pinned in `Gemfile` and
  `Gemfile.lock` and installed by `entrypoint/install-ruby-gate-tools.sh`; the gate runs
  them with `bundle exec`.

## How it works

`src/texExpToPng.rb`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (`OptionParser`),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

**Errors:** exceptions. `run` and `parse` raise `TexExpToPng::Error`; `main` rescues it,
`OptionParser::ParseError` and `SystemCallError`, prints the message to stderr and
returns 1, which the last line passes to `exit`.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `ruby-mode`/`ruby-ts-mode` to **lsp-mode** with **ruby-lsp**
  (installed as a gem at image build, on PATH); `company` completion.

## Build / container workflow

Fedora-45 + podman template. No compile: the Dockerfile installs `ruby`, the pinned gate
gems, `ruby-lsp` (gem) and TeX Live, and copies `src/tex_exp_to_png.rb` onto `PATH`.
`make example` runs the installed script; `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (`rubocop -a`,
`steep check`, `ruby -wc`, the minitest files; fails if any step fails), `example`,
`update-emacs-packages`, `image-export`/`image-import`.
