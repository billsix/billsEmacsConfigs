# texExpToPng — Ruby

The **Ruby** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math expression
into a PNG by wrapping it in a `standalone` LaTeX document, compiling with `latex`, and
rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**ruby-lsp**). Nothing here depends on the other folders.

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

There is no build — `src/tex_exp_to_png.rb` is a Ruby script (CLI via stdlib
`OptionParser`). Run it directly:

```sh
ruby src/tex_exp_to_png.rb --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (TeX Live + ruby-lsp + Emacs):

```sh
make image     # build the image (texexptopng-ruby) — installs ruby-lsp
make format    # rubocop -a, steep check, ruby -wc, the minitest files
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + ruby-lsp
```

The image installs ruby-lsp (gem) at `make image` time and copies the script onto `PATH`
— so `make example`/`make shell` do no runtime downloads.

## License

MIT © William Emerison Six. See `LICENSE`.
