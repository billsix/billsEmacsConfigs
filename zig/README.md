# texExpToPng — Zig

The **Zig** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math expression
into a PNG by wrapping it in a `standalone` LaTeX document, compiling with `latex`, and
rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**zls**). Nothing here depends on the other folders.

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

Compiled with the Zig toolchain (0.16); CLI parsing uses the standard library (no
third-party deps).

```sh
zig build -Doptimize=ReleaseSafe
zig build test
./zig-out/bin/texExpToPng --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (TeX Live + zls + Emacs):

```sh
make image     # build the image (texexptopng-zig) — compiles the binary
make format    # zig fmt, then build and run the tests
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + zls
```

All building happens at `make image` time (in the Dockerfile); `zls` 0.16.0 (matching
Fedora's `zig` 0.16.0) is installed for the LSP — so `make example`/ `make shell` do no
runtime downloads.

## License

MIT © William Emerison Six. See `LICENSE`.
