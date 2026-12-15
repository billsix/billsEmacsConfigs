# texExpToPng — C

The **C** implementation of texExpToPng and the reference/template folder for the
`billsEmacsConfigs` repo (one Emacs-LSP example project per language; see the repo root
`CLAUDE.md`). A small C CLI that renders a LaTeX/TeX math expression to a PNG: wraps the
expression in a `standalone` LaTeX document, runs `latex` to a DVI, then `dvipng` to
rasterize at a chosen DPI.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (clangd LSP). No
dependency on the sibling language folders. This C folder is derived from the top-level
`texExpToPng` repo; the other languages are ports of this same CLI.

## Status

- **Language:** C (`gnu11`), Meson + Ninja.
- **Deps:** `glib-2.0` (option parsing, file I/O, `g_spawn_command_line_sync`); libm
  (linked, unused). At runtime shells out to **`latex`** and **`dvipng`**.
- Single source file: `src/tex_exp_to_png.c`.

## How it works

`src/tex_exp_to_png.c`:

1. reads the expression from `--exp` (string) or `--file`,
2. writes a minimal `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

It checks each subprocess's exit status and prints the tool's stderr on failure.

## CLI

`--exp/-e` expression · `--file/-f` read from file · `--size/-s` DPI (required) ·
`--output/-o` PNG path (required) · `--bg/-b`, `--fg/-g` optional dvipng colors.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `c-mode`/`c++-mode` to **lsp-mode** with **clangd**
  (`clang-tools-extra`); `company` completion; `clang-format` on `C-c f`.
- clangd's project model comes from `compile_commands.json`, which `buildDebug.sh`
  generates via meson (at image-build time) and symlinks into the project root — so
  clangd works off the bat in `make shell`. Recompile edited source with
  `meson compile -C builddir`.

## Build / container workflow

Fedora-45 + podman template. Key `make` targets: `help` (default), `image` (builds
`texexptopng-c`: TeX Live + toolchain, **then compiles + installs the CLI as an
image-build stage**), `shell` (dev shell, formats first), `format`, `example`,
`update-emacs-packages`, `image-export`/`image-import`.

**All building happens in the Dockerfile.** After the toolchain install it COPYs
`meson.build` + `src/` and `RUN`s `buildDebug.sh` (meson setup + compile + install →
`texExpToPng` on `PATH`, `builddir` + `compile_commands.json` baked in). So
`make example` just runs the prebuilt binary via the entrypoint (mounts `./output` only,
no build), and `make shell` works off the bat (binary + clangd ready) with no runtime
build. For languages with third-party deps, the same stage also pre-downloads them (COPY
manifest → resolve → COPY source → build).

## Known carry-overs from texExpToPng (not yet fixed here)

- **`exit()` bashrc trap** drops the shell exit code (nested-quote bug), and
  **`buildDebug.sh`'s `ln -s`** lacks `-f` (non-idempotent). Same items as
  `texExpToPng/tasks/container-build-cleanup.md`.
