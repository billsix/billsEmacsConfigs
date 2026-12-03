# texExpToPng — Python

The **Python** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math
expression into a PNG by wrapping it in a `standalone` LaTeX document, compiling with
`latex`, and rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**basedpyright** via `lsp-pyright`). Nothing here depends on the other language
folders.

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

A `pyproject.toml` package (CLI built with
[`click`](https://click.palletsprojects.com/)).

```sh
python3 -m venv venv && . venv/bin/activate
pip install -e .
```

Or use the bundled Fedora podman container (TeX Live + basedpyright + Emacs included):

```sh
make image     # build the image (texexptopng-python) — installs deps + basedpyright
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + basedpyright LSP
```

All building and dependency downloads happen at `make image` time (in the Dockerfile):
the venv is created and `click` + `ruff` + `basedpyright` are pip-installed — so
`make example`/`make shell` do no runtime downloads.

## License

MIT © William Emerison Six. See `LICENSE`.
