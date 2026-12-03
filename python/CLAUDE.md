# texExpToPng — Python

The **Python** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written idiomatically with `click`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (basedpyright LSP).
No dependency on the sibling language folders.

## Status

- **Language:** Python ≥ 3.11, `pyproject.toml` package (setuptools, src layout).
- **Dep:** [`click`](https://click.palletsprojects.com/) for the CLI. Runtime shells out
  to **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/texexptopng/__main__.py`. Entry point `texExpToPng`.

## How it works

`src/texexptopng/__main__.py`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (click),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints the tool's stderr and aborts (mirrors the C original).

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `python-mode` to **lsp-mode** with **basedpyright** via `lsp-pyright`
  (`basedpyright-langserver` pip-installed in `/venv`; its wheel brings Node.js, no
  npm); `company` completion.
- `pyrightconfig.json` points basedpyright at the `/venv`, so it resolves `click`.
- Needs `make update-emacs-packages` to vendor `lsp-pyright` into `elpa/` before the
  shell LSP works (same one-time step as the C folder's clang-format).

## Build / container workflow

Fedora-44 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`python3`, TeX Live) it creates `/venv` and
`pip install -e .` (pulling `click`) + `ruff` + `basedpyright`. So `make example` just
runs the prebuilt package via the entrypoint, and `make shell` works off the bat (venv
auto-activated in `~/.bashrc`).

Targets: `help` (default), `image`, `shell` (formats first), `format` (ruff), `example`,
`update-emacs-packages`, `image-export`/`image-import`.
