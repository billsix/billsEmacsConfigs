# texExpToPng — Kotlin

The **Kotlin** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math
expression into a PNG by wrapping it in a `standalone` LaTeX document, compiling with
`latex`, and rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**kotlin-language-server**). Nothing here depends on the other folders.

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

A Gradle (Kotlin DSL) project; CLI built with [`clikt`](https://ajalt.github.io/clikt/).

```sh
gradle installDist
./build/install/texexptopng/bin/texexptopng --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (TeX Live + kotlin-language-server + Emacs):

```sh
make image     # build the image (texexptopng-kotlin) — gradle builds the app
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + kotlin-language-server
make format    # format, then lint (rewrites files)
make check     # the gate: fail on a format diff or a lint finding, rewrite nothing
```

All building and dependency downloads happen at `make image` time (in the Dockerfile):
`gradle installDist` pulls the Kotlin plugin and `clikt` and builds a runnable
distribution — so `make example`/`make shell` do no runtime downloads. Uses Gradle 9.6.1
on Fedora's stock JDK 25 (bytecode target 21).

## License

MIT © William Emerison Six. See `LICENSE`.
