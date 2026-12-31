# texExpToPng — C# / .NET

The **C#** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `CommandLineParser`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (csharp-ls via
eglot). No dependency on the sibling folders.

## Coding standard

github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/csharp-coding-standard.md`. `make format` is the gate:
`dotnet format` (style decisions in `.editorconfig`), then `dotnet build`, which treats
every warning, analyzer and code-style finding included, as an error; it fails if either
step fails. The image's `dotnet publish` skips the code-style findings
(`-p:EnforceCodeStyleInBuild=false`): `make format` rebuilds the image first, and a
style finding there would stop it before `dotnet format` could fix it. Error strategy:
`Run` throws `ToolFailedException`; `Execute` reports it and returns exit status 1.

## Status

- **Language:** C# / .NET 10 (Fedora's `dotnet-sdk-10.0`; `net10.0`, SDK pinned in
  `global.json`), `dotnet publish` (framework-dependent).
- **Dep:** [`CommandLineParser`](https://github.com/commandlineparser/commandline)
  (NuGet) for the CLI. Runtime shells out to **`latex`** and **`dvipng`** (TeX Live).
- Source: `Program.cs`. Published to `bin/publish/texExpToPng.dll`.

## How it works

`Program.cs`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (CommandLineParser),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints "<tool> command failed" and exits 1.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` uses the built-in **eglot** with **csharp-ls** (installed as a global dotnet
  tool, on PATH at image build); `company` completion. (eglot rather than lsp-mode here,
  so no OmniSharp runtime download.)

## Build / container workflow

Fedora-45 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`dotnet-sdk-10.0`, TeX Live) it installs csharp-ls as
a global tool, then COPYs the csproj + `Program.cs` and `dotnet publish` (pulling
CommandLineParser from NuGet) → app, plus a `texExpToPng` wrapper on PATH (`dotnet …`).
So `make example` runs the prebuilt app, and `make shell` works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (dotnet format +
build), `example`, `update-emacs-packages`, `image-export`/`image-import`.
