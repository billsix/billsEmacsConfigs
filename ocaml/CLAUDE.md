# texExpToPng — OCaml

The **OCaml** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `cmdliner`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (ocaml-lsp-server).
No dependency on the sibling folders.

**Coding standard:** github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/ocaml-coding-standard.md`. Read it before changing the
OCaml.

## Status

- **Language:** OCaml (Fedora 45's `ocaml`, 5.5), Dune (Fedora's `ocaml-dune`; the
  project says `(lang dune 3.24)`). The executable is native; Fedora's native `cmdliner`
  archive is in `ocaml-cmdliner-devel`.
- **Dep:** [`cmdliner`](https://erratique.ch/software/cmdliner) (Fedora
  `ocaml-cmdliner-devel`) + `unix`. Runtime shells out to **`latex`** and **`dvipng`**.
- Source: `src/texexptopng.ml` (+ `.mli`), a library holding the logic and its inline
  expect tests (`ppx_expect`, Fedora `ocaml-ppx-expect-devel`); `src/main.ml` (+ an
  empty `main.mli`), the thin command-line front end. Binary `texExpToPng` (from
  `main.exe`).
- Warnings: the root `dune` file's `env` stanza turns every warning on as an error
  (`-w +a-40-41-42 -warn-error +a -strict-sequence`), whatever the dune profile.
- Layout: `ocamlformat`, configured and pinned (`version = 0.30.0`) in `.ocamlformat`;
  `entrypoint/install-ocamlformat.sh` installs that version from opam.

## How it works

`src/main.ml` and `src/texexptopng.ml`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (cmdliner),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

**Errors:** exceptions, caught once in `main`. `Texexptopng.run` raises `Command_failed`
when a subprocess does not exit 0; `main` catches it (and a usage error, `Sys_error`,
`Unix.Unix_error`), prints a message to stderr and returns exit status 1. Only
`main.ml`'s last line calls `exit`.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `tuareg-mode` to **lsp-mode** with **ocaml-lsp-server** (`ocamllsp`,
  installed via opam at image build against the system compiler and linked into
  `/usr/local/bin`); `company` completion. (The opam install is best-effort — the binary
  and the gate work regardless.)

## Build / container workflow

Fedora-45 + podman template. **The app builds with Fedora's toolchain in the
Dockerfile:** after `ocaml` + `ocaml-dune` + `ocaml-cmdliner` + TeX Live it COPYs
`dune-project` + `src/` and `dune build` compiles the native exe, installed to
`/usr/local/bin`, after `dune runtest` passes. Before that, opam (system switch)
installs the pinned `ocamlformat` and `ocaml-lsp-server`; only their two binaries are
linked into `/usr/local/bin`, so the `dune` on `PATH` stays Fedora's. So `make example`
runs the prebuilt binary, and `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (`dune fmt`, then
`dune build @fmt`, `dune build` and `dune runtest`; fails if any step fails), `example`,
`update-emacs-packages`, `image-export`/`image-import`.
