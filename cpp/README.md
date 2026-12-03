# texExpToPng — C++

The **C++** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math expression
into a PNG by wrapping it in a `standalone` LaTeX document, compiling with `latex`, and
rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**clangd**). Nothing here depends on the other language folders.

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

Built with Meson + Ninja (C++17); CLI args via POSIX `getopt_long` (no external deps).

```sh
meson setup builddir
meson compile -C builddir
```

Or use the bundled Fedora podman container (TeX Live + clangd + Emacs included):

```sh
make image     # build the image (texexptopng-cpp)
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + clangd LSP
```

All building happens at `make image` time (in the Dockerfile) — `make example` runs the
prebuilt binary, `make shell` works off the bat with clangd's `compile_commands.json`
already present.

## License

MIT © William Emerison Six. See `LICENSE`.
