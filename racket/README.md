# texExpToPng — Racket

The **Racket** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math
expression into a PNG by wrapping it in a `standalone` LaTeX document, compiling with
`latex`, and rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**racket-langserver**). Nothing here depends on the other folders.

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

A Typed Racket program (CLI via `racket/cmdline`); run directly or compile with
`raco exe`.

```sh
racket src/texExpToPng.rkt --exp "E = 5" --size 800 --output out.png
# or: raco exe -o texExpToPng src/texExpToPng.rkt
```

Or use the bundled Fedora podman container (TeX Live + racket-langserver + Emacs):

```sh
make image     # build the image (texexptopng-racket) — raco exe compiles the CLI
make format    # raco fmt, raco review, raco make (type-checks), raco test
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + racket-langserver
```

All building happens at `make image` time (in the Dockerfile); racket-langserver is
installed via `raco pkg` for the LSP — so `make example`/`make shell` do no runtime
downloads.

## License

MIT © William Emerison Six. See `LICENSE`.
