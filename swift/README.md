# texExpToPng — Swift

The **Swift** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math
expression into a PNG by wrapping it in a `standalone` LaTeX document, compiling with
`latex`, and rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**sourcekit-lsp**). Nothing here depends on the other folders.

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

A Swift Package Manager project; CLI built with
[`swift-argument-parser`](https://github.com/apple/swift-argument-parser).

```sh
swift build -c release
./.build/release/texExpToPng --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (Swift toolchain + TeX Live + Emacs):

```sh
make image     # build the image (texexptopng-swift) — swift builds the binary
make format    # swift format + lint, SwiftLint, then swift build
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + sourcekit-lsp
```

All building and dependency downloads happen at `make image` time (in the Dockerfile):
the Swift toolchain is installed to `/opt/swift`, and `swift build` pulls
`swift-argument-parser` — so `make example`/`make shell` do no runtime downloads. (Uses
the Swift 6.1.2 `fedora39` toolchain, which runs on Fedora 45.)

## License

MIT © William Emerison Six. See `LICENSE`.
