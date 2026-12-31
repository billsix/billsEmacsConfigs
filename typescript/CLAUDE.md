# texExpToPng — TypeScript

The **TypeScript** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written with `commander`.

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/`
(typescript-language-server LSP). No dependency on the sibling folders.

## Coding standard

github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/typescript-coding-standard.md`, on its npm fallback
(the project stays on Node): exact versions in `package.json`, a committed
`package-lock.json` installed with `npm ci --ignore-scripts`. `make format` is the gate:
prettier rewrites, `tsc --noEmit` type-checks (strict extras in `tsconfig.json`), ESLint
\+ typescript-eslint lints (`eslint.config.js`); it fails if any step fails. Error
strategy: `run` throws `ToolFailedError`; `main` reports it and sets
`process.exitCode = 1`.

## Status

- **Language:** TypeScript (Node, ES modules), compiled with `tsc` to `dist/`.
- **Dep:** [`commander`](https://github.com/tj/commander.js) for the CLI (`typescript`,
  `prettier`, `eslint`, `typescript-eslint` as devDeps). Runtime shells out to
  **`latex`** and **`dvipng`** (TeX Live).
- Source: `src/main.ts`. Compiled entry `dist/main.js`.

## How it works

`src/main.ts`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (commander),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

Non-zero subprocess exit prints "<tool> command failed" and the tool's stderr, and exits
1\.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `typescript-mode` to **lsp-mode** with **typescript-language-server**
  (installed globally via npm at image build, pinned); `company` completion.

## Build / container workflow

Fedora-45 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`nodejs`, `npm`, TeX Live) it `npm i -g`
typescript-language-server, then COPYs `package.json`, `package-lock.json`,
`tsconfig.json`, `eslint.config.js` and `src/`, runs `npm ci --ignore-scripts` (the
locked commander/typescript/prettier/eslint set) + `npm run build` (tsc → `dist/`), and
installs a `texExpToPng` wrapper on PATH that runs the built `dist/main.js`. So
`make example` runs the prebuilt dist, and `make shell` works off the bat (ts-ls on
PATH, deps installed).

Targets: `help` (default), `image`, `shell` (formats first), `format` (prettier + tsc +
ESLint), `example`, `update-emacs-packages`, `image-export`/`image-import`.
