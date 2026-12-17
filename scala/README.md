# texExpToPng — Scala

The **Scala** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math
expression into a PNG by wrapping it in a `standalone` LaTeX document, compiling with
`latex`, and rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**Metals**). Nothing here depends on the other folders.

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

A scala-cli project (Scala 3); CLI built with [`scopt`](https://github.com/scopt/scopt).

```sh
scala-cli run src -- --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (TeX Live + scala-cli + Metals + Emacs):

```sh
make image     # build the image (texexptopng-scala) — scala-cli packages a jar
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + Metals
make format    # format the source (rewrites files)
make check     # the gate: fail if formatting would change a file, rewrite nothing
```

All building and dependency downloads happen at `make image` time (in the Dockerfile):
`scala-cli package` pulls Scala 3.10.1 + `scopt` from Maven Central and builds a fat jar
(run on Fedora's stock JVM) — so `make example`/`make shell` do no runtime downloads.

## License

MIT © William Emerison Six. See `LICENSE`.
