# texExpToPng — Rust

The **Rust** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math expression
into a PNG by wrapping it in a `standalone` LaTeX document, compiling with `latex`, and
rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**rust-analyzer**). Nothing here depends on the other language folders.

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

A Cargo project; CLI built with [`clap`](https://docs.rs/clap).

```sh
cargo build --release
./target/release/texExpToPng --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (TeX Live + rust-analyzer + Emacs):

```sh
make image     # build the image (texexptopng-rust) — cargo-builds + caches deps
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + rust-analyzer LSP
```

All building and dependency downloads happen at `make image` time (in the Dockerfile):
`cargo build --release` pulls `clap` from crates.io and installs the binary — so
`make example`/`make shell` do no runtime downloads.

## License

MIT © William Emerison Six. See `LICENSE`.
