# texExpToPng — Java

The **Java** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math expression
into a PNG by wrapping it in a `standalone` LaTeX document, compiling with `latex`, and
rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**Eclipse JDT LS** via lsp-java). Nothing here depends on the other folders.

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

A Maven project; CLI built with [`picocli`](https://picocli.info).

```sh
mvn package
java -jar target/texexptopng.jar --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (TeX Live + JDT LS + Emacs included):

```sh
make image     # build the image (texexptopng-java) — mvn packages the shaded jar
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + Eclipse JDT LS
make format    # format the source (rewrites files)
make check     # the gate: fail if formatting would change a file, rewrite nothing
```

All building and dependency downloads happen at `make image` time (in the Dockerfile):
`mvn package` pulls `picocli` + build plugins and produces a shaded runnable jar; jdtls
is pre-installed to `/opt/jdtls` — so nothing downloads at runtime.

## License

MIT © William Emerison Six. See `LICENSE`.
