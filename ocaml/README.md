# texExpToPng — OCaml

The **OCaml** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math
expression into a PNG by wrapping it in a `standalone` LaTeX document, compiling with
`latex`, and rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**ocaml-lsp-server**). Nothing here depends on the other folders.

## Usage

```sh
texExpToPng --exp "E = 5 + m c^2" --size 800 --output out.png
# or read the expression from a file:
texExpToPng --file expr.tex --size 800 --output out.png
```

- `--exp` / `-e` — the LaTeX expression (or `--file` / `-f` to read from a file)
- `--size` / `-s` — output DPI (required)
- `--output` / `-o` — PNG path (required)
- `--bg` / `-b`, `--fg` / `-g` — optional dvipng background/foreground colors

Requires `latex` and `dvipng` (TeX Live) on `PATH`.

## Build

A Dune project; CLI built with [`cmdliner`](https://erratique.ch/software/cmdliner).

```sh
dune build
dune exec src/main.exe -- --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (TeX Live + ocaml-lsp-server + Emacs):

```sh
make image     # build the image (texexptopng-ocaml) — dune builds the binary
make format    # dune fmt (ocamlformat), dune build, dune runtest
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + ocaml-lsp-server
```

All building happens at `make image` time (in the Dockerfile): dune compiles a native
executable using Fedora's `ocaml` + `cmdliner` and runs the expect tests, and
`ocamlformat` (pinned) and `ocaml-lsp-server` are installed via opam — so
`make example`/`make shell` do no runtime downloads.

## License

MIT © William Emerison Six. See `LICENSE`.
