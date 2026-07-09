# texExpToPng — TypeScript

The **TypeScript** implementation of texExpToPng and one of the per-language
folders in `billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders
a LaTeX/TeX math expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` →
`dvipng`. Port of the C original, written with `commander`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/`
(typescript-language-server LSP). No dependency on the sibling folders.

## Status

- **Language:** TypeScript (Node), compiled with `tsc` to `dist/`.
- **Dep:** [`commander`](https://github.com/tj/commander.js) for the CLI
  (`typescript`, `prettier` as devDeps). Runtime shells out to **`latex`** and
  **`dvipng`** (TeX Live).
- Source: `src/main.ts`. Compiled entry `dist/main.js`.

## How it works

`src/main.ts`:
1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (commander),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints the tool's stderr and aborts (mirrors the C original).

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `typescript-mode` to **lsp-mode** with
  **typescript-language-server** (installed globally via npm at image build);
  `company` completion.

## Build / container workflow

Fedora-44 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`nodejs`, `npm`, TeX Live) it `npm i -g`
typescript-language-server, then COPYs `package.json`/`tsconfig.json`/`src/`,
runs `npm install` (pulling commander/typescript/prettier) + `npm run build`
(tsc → `dist/`), and installs a `texExpToPng` wrapper on PATH that runs the built
`dist/main.js`. So `make example` runs the prebuilt dist, and `make shell` works
off the bat (ts-ls on PATH, deps installed).

Targets: `help` (default), `image`, `shell` (formats first), `format` (prettier),
`example`, `update-emacs-packages`, `image-export`/`image-import`.
