# texExpToPng — Haskell

The **Haskell** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math
expression into a PNG by wrapping it in a `standalone` LaTeX document, compiling with
`latex`, and rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**haskell-language-server**). Nothing here depends on the other folders.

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

A Cabal project; CLI built with
[`optparse-applicative`](https://hackage.haskell.org/package/optparse-applicative).

```sh
cabal build
cabal run texExpToPng -- --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (TeX Live + GHC + HLS + Emacs):

```sh
make image     # build the image (texexptopng-haskell) — cabal builds the binary
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + haskell-language-server
```

All building and dependency downloads happen at `make image` time (in the Dockerfile):
`cabal install` pulls `optparse-applicative` from Hackage and installs the binary — so
`make example`/`make shell` do no runtime downloads. Uses Fedora's stock GHC (9.10) +
the HLS generic binary.

## License

MIT © William Emerison Six. See `LICENSE`.
