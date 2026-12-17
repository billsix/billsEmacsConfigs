# texExpToPng — Go

The **Go** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math expression
into a PNG by wrapping it in a `standalone` LaTeX document, compiling with `latex`, and
rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**gopls**). Nothing here depends on the other language folders.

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

A Go module; CLI flags via [`spf13/pflag`](https://github.com/spf13/pflag).

```sh
go build -o texExpToPng .
./texExpToPng --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (TeX Live + gopls + Emacs):

```sh
make image     # build the image (texexptopng-go) — go-builds + caches deps
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + gopls LSP
make format    # format, then lint (rewrites files)
make check     # the gate: fail on a format diff or a lint finding, rewrite nothing
```

All building and dependency downloads happen at `make image` time (in the Dockerfile):
`go mod download` + `go build` pull `pflag` from the module proxy and install the binary
— so `make example`/`make shell` do no runtime downloads.

## License

MIT © William Emerison Six. See `LICENSE`.
