# texExpToPng — TypeScript

The **TypeScript** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math
expression into a PNG by wrapping it in a `standalone` LaTeX document, compiling with
`latex`, and rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**typescript-language-server**). Nothing here depends on the other folders.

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

A Node/TypeScript project; CLI built with
[`commander`](https://github.com/tj/commander.js).

```sh
npm ci --ignore-scripts && npm run build
node dist/main.js --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (TeX Live + ts-language-server + Emacs):

```sh
make image     # build the image (texexptopng-typescript) — npm ci + tsc
make format    # prettier, then tsc --noEmit and ESLint
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + typescript-language-server LSP
```

All building and dependency downloads happen at `make image` time (in the Dockerfile):
`npm ci --ignore-scripts` installs the locked `commander`, `typescript`, `prettier` and
`eslint` set and `tsc` compiles to `dist/`, so `make example`/`make shell` do no runtime
downloads.

## License

MIT © William Emerison Six. See `LICENSE`.
