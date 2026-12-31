# texExpToPng — Go

The **Go** implementation of texExpToPng and one of the per-language folders in
`billsEmacsConfigs` (see the repo root `CLAUDE.md`). A CLI that renders a LaTeX/TeX math
expression to a PNG: wrap in a `standalone` LaTeX doc → `latex` → `dvipng`. Port of the
C original, written idiomatically with `spf13/pflag`.

**Coding standard:** github.com/billsix/runClaudeInContainer
`tasks/reference/coding-standards/go-coding-standard.md` (every binding carries its
type: `var x T = …`).

**Standalone:** own Dockerfile, Makefile, and vendored `.emacs.d/` (gopls LSP). No
dependency on the sibling language folders.

## Status

- **Language:** Go (module `texexptopng`).
- **Dep:** [`spf13/pflag`](https://github.com/spf13/pflag) for GNU-style flags. Runtime
  shells out to **`latex`** and **`dvipng`** (TeX Live).
- Source: `main.go`; its `Example` test is `main_test.go`. Binary `texExpToPng`.

## How it works

`main.go`:

1. parse `--exp`/`--file`, `--size`, `--output`, `--bg`, `--fg` (pflag),
2. write a `\documentclass{standalone}` + `amsmath` doc to `formula.tex`,
3. `latex formula.tex` → `formula.dvi`,
4. `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`.

**Errors:** helpers return an `error` (`run` wraps a failed tool's combined output in
it); only `main` prints an error to stderr and calls `os.Exit(1)`. A usage error, an
unreadable `--file` and a failed `latex` or `dvipng` all exit 1.

## Emacs LSP

- Vendored `entrypoint/dotfiles/.emacs.d/` bind-mounted into the container.
- `init.el` hooks `go-mode` to **lsp-mode** with **gopls** (installed to
  `/usr/local/bin` via `go install` at image build); `company` completion.

## Build / container workflow

Fedora-45 + podman template. **All building + package downloads happen in the
Dockerfile:** after the toolchain (`golang`, TeX Live) it `go install`s gopls and the
pinned lint tools (`entrypoint/install-go-tools.sh`: staticcheck 2026.2.2, revive
v1.17.1, exhaustive v0.18.0), then COPYs `go.mod` + `go.sum` and `go mod download`s
`pflag` into the image's module cache (a committed layer), then COPYs the source and
`go build`s the binary to `/usr/local/bin`. So `make example` runs the prebuilt binary,
and `make shell` works off the bat and offline.

**Gate:** `make format` runs `gofmt -w`, then `gofmt -d`, `go vet`, staticcheck
(`staticcheck.conf` adds ST1003), revive (`revive.toml`, `-set_exit_status`),
`exhaustive -defrequire` and `go test`; `make check` is the same without the rewrite.
Both run every step and fail if any failed, including a missing tool.

Targets: `help` (default), `image`, `shell` (formats first), `format`, `check`,
`example`, `update-emacs-packages`, `image-export`/`image-import`.
