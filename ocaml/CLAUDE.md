# texExpToPng — OCaml

The **OCaml** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `cmdliner`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (ocaml-lsp-server).
No dependency on the sibling folders.

## Status

- **Language:** OCaml 5.4 (Fedora `ocaml`), Dune. Built in **bytecode** mode
  (`byte_complete`) because Fedora's `ocaml-cmdliner` ships only bytecode (`.cma`, no
  native `.cmxa`).
- **Dep:** [`cmdliner`](https://erratique.ch/software/cmdliner) (Fedora
  `ocaml-cmdliner`) + `unix`. Runtime shells out to **`latex`** and **`dvipng`**.
- Source: `src/main.ml`. Binary `texExpToPng` (from `main.bc.exe`).

## How it works

`src/main.ml`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (cmdliner),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

A subprocess exiting non-zero (`Unix.waitpid`) prints "<tool> command failed" and
aborts.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `tuareg-mode` to **lsp-mode** with **ocaml-lsp-server** (`ocamllsp`,
  installed via opam at image build against the system compiler); `company` completion.
  (opam install is best-effort — the binary works regardless.)

## Build / container workflow

Fedora-44 + podman template. **The app builds with Fedora's toolchain in the
Dockerfile:** after `ocaml` + `ocaml-dune` + `ocaml-cmdliner` + TeX Live it COPYs
`dune-project` + `src/` and `dune build` compiles the bytecode exe, installed to
`/usr/local/bin`. Then `opam install ocaml-lsp-server` (system switch) provides the LSP.
So `make example` runs the prebuilt binary, and `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (ocamlformat /
`dune build @check`), `example`, `update-emacs-packages`, `image-export`/`image-import`.
