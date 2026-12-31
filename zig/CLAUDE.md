# texExpToPng — Zig

The **Zig** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (zls). No dependency
on the sibling folders.

## Coding standard

github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/zig-coding-standard.md`. `make format` is the gate:
`zig fmt`, `zig build`, `zig build test`; it fails if any step fails. Error strategy:
helpers return errors (`parseArgs` an explicit `ParseError` set, the rest inferred);
only `main` reports and exits. Memory comes from the process arena
(`std.process.Init.arena`), freed at exit.

## Status

- **Language:** Zig 0.16 (Fedora `zig`).
- **Deps:** standard library only (a `StaticStringMap` of flag spellings,
  `std.process.spawn`). Runtime shells out to **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/main.zig` (with its `test` blocks), built by `build.zig`. Binary
  `texExpToPng`.

## How it works

`src/main.zig`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (`parseArgs`: each flag
   maps to a `Flag` enum and an exhaustive `switch`),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

A non-zero subprocess exit prints "<tool> command failed" and exits 1; so does a bad
command line, with a message naming the argument at fault.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `zig-mode` to **lsp-mode** with **zls** (0.16.0, matching Fedora's
  zig; installed to `/usr/local/bin` at image build); `company` completion.

## Build / container workflow

Fedora-45 + podman template. **All building happens in the Dockerfile:** after the
toolchain (`zig`, TeX Live) it downloads zls, then COPYs `build.zig`, `build.zig.zon`
and `src/`, and `zig build -Doptimize=ReleaseSafe --prefix /usr/local` installs the
binary to `/usr/local/bin`. So `make example` runs the prebuilt binary, and `make shell`
works off the bat.

Targets: `help` (default), `image`, `shell` (formats first), `format` (zig fmt + build +
test), `example`, `update-emacs-packages`, `image-export`/`image-import`.
