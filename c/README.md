# texExpToPng — C

The **C** implementation of texExpToPng, and the reference/template project for
this repo (see the repo root `README.md`). A tiny CLI that turns a LaTeX/TeX math
expression into a PNG: it wraps the expression in a `standalone` LaTeX document,
compiles it with `latex`, and rasterizes the result with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs
LSP config (clangd for C). Nothing here depends on the other language folders.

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
  (e.g. `--bg Transparent --fg "rgb 1.0 1.0 1.0"`); default is black-on-white

Requires `latex` and `dvipng` (TeX Live) on `PATH`.

## Build

Built with Meson + Ninja; depends on `glib-2.0`.

```sh
meson setup builddir
meson compile -C builddir
```

Or use the bundled Fedora podman container (TeX Live + Emacs LSP included):

```sh
make image     # build the image (texexptopng-c)
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + clangd LSP
```

## License

MIT © William Emerison Six. See `LICENSE`.
