# texExpToPng — Rust

The **Rust** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written idiomatically with `clap`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (rust-analyzer LSP).
No dependency on the sibling language folders.

## Status

- **Language:** Rust (edition 2021), Cargo.
- **Dep:** [`clap`](https://docs.rs/clap) (derive) for the CLI. Runtime shells out to
  **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/main.rs`. Binary named `texExpToPng` (`[[bin]]` in `Cargo.toml`).

## How it works

`src/main.rs`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (clap derive),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints the tool's stderr and aborts (mirrors the C original).

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `rust-mode` to **lsp-mode** with **rust-analyzer** (installed via dnf,
  on PATH); lsp-mode uses the `Cargo.toml` dir as the project root. `company`
  completion.

## Build / container workflow

Fedora-44 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`rust`, `cargo`, `rust-analyzer`, `rustfmt`, TeX
Live) it COPYs `Cargo.toml` + `src/` and `cargo build --release` (pulling `clap` from
crates.io into the image's `~/.cargo`) and installs the binary to `/usr/local/bin`. So
`make example` runs the prebuilt binary, and `make shell` works off the bat (binary on
PATH, deps cached so rust-analyzer runs offline).

Targets: `help` (default), `image`, `shell` (formats first), `format` (cargo fmt),
`example`, `update-emacs-packages`, `image-export`/`image-import`.
