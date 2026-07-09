# billsEmacsConfigs

A collection of **Emacs + LSP example projects, one per language**. Each
subfolder is a small, self-contained containerized dev environment (Dockerfile,
Makefile, `entrypoint/`, vendored `.emacs.d/`) with a working Emacs LSP setup for
that language — so that when I need to work in a language, I already have a
ready-to-go editor + toolchain for it.

Every project is **the same program**, [`texExpToPng`](../texExpToPng),
reimplemented idiomatically in each language: a CLI that renders a LaTeX/TeX math
expression to a PNG by shelling out to `latex` + `dvipng`. That gives the LSP
real, non-trivial code to work against (option parsing, file I/O, subprocess
spawning, error handling) rather than a hello-world.

## Design rules

- **Standalone.** Each folder is its own project — own Dockerfile, Makefile,
  vendored `.emacs.d/` (own `elpa/`), and `update-emacs-packages`. No shared
  config, no shared base image, no top-level build coupling. Copy any one folder
  out of the repo and it still works.
- **Minimal image per project.** Each Dockerfile installs only what that language
  needs: TeX Live (`latex` + `dvipng`) + the language toolchain + its LSP server
  + Emacs configured for **only** that language.
- **Familiar make targets** in each: `help` (default), `image`, `shell`,
  `format`, `example` (renders the sample `E = 5 + m c^2` @ 800 DPI),
  `update-emacs-packages`, `image-export` / `image-import`.

## Languages

| Folder | Language | LSP server | Dep / build |
|--------|----------|-----------|-------------|
| [`c/`](c/) | C | clangd | glib · meson |
| [`cpp/`](cpp/) | C++ | clangd | getopt · meson |
| [`python/`](python/) | Python | pyright | click · pip/venv |
| [`rust/`](rust/) | Rust | rust-analyzer | clap · cargo |
| [`go/`](go/) | Go | gopls | pflag · go modules |
| [`typescript/`](typescript/) | TypeScript | typescript-language-server | commander · npm/tsc |
| [`java/`](java/) | Java | Eclipse JDT LS (jdtls) | picocli · maven |
| [`kotlin/`](kotlin/) | Kotlin | kotlin-language-server | clikt · gradle |
| [`csharp/`](csharp/) | C# / .NET | csharp-ls | CommandLineParser · dotnet |
| [`swift/`](swift/) | Swift | sourcekit-lsp | ArgumentParser · SwiftPM |
| [`haskell/`](haskell/) | Haskell | haskell-language-server | optparse-applicative · cabal |
| [`scala/`](scala/) | Scala | Metals | scopt · scala-cli |
| [`bash/`](bash/) | Bash | bash-language-server | — (shell script) |
| [`zsh/`](zsh/) | Zsh | bash-language-server | — (shell script) |
| [`ksh/`](ksh/) | Ksh | bash-language-server | — (shell script) |
| [`nushell/`](nushell/) | Nushell | `nu --lsp` | — (nu script) |
| [`ruby/`](ruby/) | Ruby | ruby-lsp | — (OptionParser) |
| [`zig/`](zig/) | Zig | zls | — (std) |
| [`racket/`](racket/) | Racket | racket-langserver | — (racket/cmdline) |
| [`ocaml/`](ocaml/) | OCaml | ocaml-lsp-server | cmdliner · dune |

All 16 are built + verified: `make image` compiles/installs in the Dockerfile and
`make example` renders the sample PNG. `c/` is the reference template the other
folders were cloned from and adapted.

## Naming

Folders are named by language; each image is `texexptopng-<lang>` (e.g.
`texexptopng-c`). See `tasks/emacs-lsp-example-projects.md` for the full plan.

## License

MIT © William Emerison Six.
