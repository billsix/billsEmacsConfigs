# texExpToPng — C# / .NET

The **C#** implementation of texExpToPng: a CLI that turns a LaTeX/TeX math expression
into a PNG by wrapping it in a `standalone` LaTeX document, compiling with `latex`, and
rasterizing with `dvipng`.

Standalone — this folder has its own Dockerfile, Makefile, and vendored Emacs LSP config
(**csharp-ls** via eglot). Nothing here depends on the other folders.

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

A .NET (net10.0) project; CLI built with
[`CommandLineParser`](https://github.com/commandlineparser/commandline).

```sh
dotnet publish -c Release -o bin/publish
dotnet bin/publish/texExpToPng.dll --exp "E = 5" --size 800 --output out.png
```

Or use the bundled Fedora podman container (TeX Live + csharp-ls + Emacs):

```sh
make image     # build the image (texexptopng-csharp) — dotnet publishes the app
make format    # dotnet format, then build with warnings as errors
make example   # render a sample expression to ./output/
make shell     # dev shell with Emacs + csharp-ls
```

All building and dependency downloads happen at `make image` time (in the Dockerfile):
`dotnet publish` pulls `CommandLineParser` from NuGet, and csharp-ls is installed as a
global tool — so `make example`/`make shell` do no runtime downloads.

## License

MIT © William Emerison Six. See `LICENSE`.
