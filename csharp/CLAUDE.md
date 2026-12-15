# texExpToPng — C# / .NET

The **C#** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `CommandLineParser`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (csharp-ls via
eglot). No dependency on the sibling folders.

## Status

- **Language:** C# / .NET 8, `dotnet publish` (framework-dependent).
- **Dep:** [`CommandLineParser`](https://github.com/commandlineparser/commandline)
  (NuGet) for the CLI. Runtime shells out to **`latex`** and **`dvipng`** (TeX Live).
- Source: `Program.cs`. Published to `bin/publish/texExpToPng.dll`.

## How it works

`Program.cs`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (CommandLineParser),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints "<tool> command failed" and aborts.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` uses the built-in **eglot** with **csharp-ls** (installed as a global dotnet
  tool, on PATH at image build); `company` completion. (eglot rather than lsp-mode here,
  so no OmniSharp runtime download.)

## Build / container workflow

Fedora-45 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`dotnet-sdk-8.0`, TeX Live) it installs csharp-ls as
a global tool, then COPYs the csproj + `Program.cs` and `dotnet publish` (pulling
CommandLineParser from NuGet) → app, plus a `texExpToPng` wrapper on PATH (`dotnet …`).
So `make example` runs the prebuilt app, and `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (dotnet format),
`example`, `update-emacs-packages`, `image-export`/`image-import`.
