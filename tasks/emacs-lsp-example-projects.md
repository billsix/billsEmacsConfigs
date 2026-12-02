# billsEmacsConfigs: one Emacs-LSP example project per language

**Status:** Phase 1 COMPLETE 2026-07-09 — **20 language folders** built + verified
nested (`make image` + `make example` renders the sample PNG for each): C, C++,
Python, Rust, Go, TypeScript, Java, Kotlin, C#, Swift, Haskell, Scala, Bash, Zsh,
Ksh, Nushell (first batch) + Ruby, Zig, Racket, OCaml (second batch). Each staged
(elpa packages left unstaged per Bill). **Remaining:**
Phase 2 polish — the REQUIRED emacs-package decoupling from `make image` (decision
#4) before Bill vendors+commits packages; interactive Emacs LSP not exercised
(no TTY); optional top-level README/conformance pass.

**Priority:** 3

**Difficulty:** 9

**Created:** 2026-07-09

## Goal

Turn the (currently empty) `billsEmacsConfigs` repo into a collection of small,
self-contained **Emacs + LSP example projects**, one subfolder per language.
Each is a ready-to-go containerized dev environment — Dockerfile, Makefile,
`entrypoint/`, vendored `.emacs.d/` — so that when Bill needs to work in a
language, he already has a working Emacs LSP setup for it, exactly the way
`texExpToPng` provides one for C.

**Core deliverable per project: a faithful reimplementation of the texExpToPng
CLI in that language.** Not a hello-world — each subfolder is `texExpToPng`
rewritten idiomatically in its language, so LSP has real, non-trivial code to
work against (option parsing, file I/O, subprocess spawning, error handling).
The program's behavior matches the C original:

- parse `--exp`/`-e` (or `--file`/`-f`), `--size`/`-s` (DPI, required),
  `--output`/`-o` (required), plus optional `--bg`/`-b` and `--fg`/`-g`,
- write a minimal `standalone` LaTeX doc wrapping the expression to `formula.tex`,
- shell out to `latex formula.tex`, then
  `dvipng -D <size> -T tight [-bg ..][-fg ..] -o <output> formula.dvi`,
- check each subprocess's exit status and surface its stderr on failure.

So each **image** needs TeX Live (`latex` + `dvipng`) **and** the language
toolchain **and** that language's LSP server + emacs. Each subfolder should:

- follow Bill's Fedora-44 + Podman container template (see the conformance
  reference in `github.com/billsix/runClaudeInContainer:entrypoint/dotfiles/.claude/CLAUDE.md`),
- install TeX Live + the language toolchain + its LSP server in the image,
- ship a vendored `.emacs.d/` wired to **only** that language's LSP client,
- expose the familiar make targets (`help`, `image`, `shell`, `format`,
  `example`/run, `update-emacs-packages`, `image-export`/`image-import`),
- have `make example` render the same sample (`E = 5 + m c^2` @ 800 DPI) as the
  C original, proving the port works end-to-end.

## Reference model

`texExpToPng` (C) is the working template to clone from. Relevant pieces:

- **Dockerfile** — `FROM fedora:44`, dnf-cache idiom, `ARG USE_EMACS=0`; when
  `USE_EMACS=1` installs `emacs` and runs
  `emacs --batch --load .../install-melpa-packages.el` to bake packages in.
- **Makefile** — `USE_EMACS=1` default; `ELPA_MOUNT` bind-mounts the vendored
  `entrypoint/dotfiles/.emacs.d/` into `/root/.emacs.d/` (`:U,z`);
  `update-emacs-packages` regenerates the vendored `elpa/` from the package list.
- **`.emacs.d/`** — `init.el` + `preferences.el` + `helm.el` +
  `install-melpa-packages.el` + a vendored `elpa/` tree (committed as Bill's
  config backup, regenerated via the make target, not hand-edited).
- **LSP-per-language pattern** — Bill's *canonical* dotfiles
  (`/foo/opt/dotfiles/.emacs.d/`) model the LSP wiring cleanly: a per-language
  file (`c++-mode.el`, `python-mode.el`) does `(add-hook '<lang>-mode-hook 'lsp)`.
  Reuse that *wiring* per project, but each project configures **only its own
  language** (no multi-language init).

> Note: before cloning the C example, settle the texExpToPng config cleanup
> (`texExpToPng/tasks/reconcile-emacs-c-lsp-config.md`) so the C/C++ examples
> inherit a clean, single-LSP-client config rather than the diverged copy.

## Languages (this batch)

C · C++ · Python · Java · Kotlin · Rust · Go · TypeScript · C#/.NET · Swift ·
Haskell · Scala · Bash · Zsh · Ksh · Nushell

**Second batch (slated 2026-07-09):** Racket · OCaml · Ruby · Zig — all
Fedora-packageable (`racket`, `ocaml`+`ocaml-dune`+`ocaml-cmdliner`, `ruby`,
`zig 0.16.0`); zls 0.16.0 matches Fedora's zig.

### Candidate languages (backlog — suggested, not yet slated)

Fills-a-gap suggestions to consider for later batches:
- **Lisp family (biggest gap):** Clojure (`clojure-lsp`, JVM), Common Lisp
  (SLIME/Sly — note: not really LSP), Fennel. (Racket is being done now.)
- **ML / functional beyond Haskell:** F# (`fsautocomplete`, .NET), Elm, PureScript.
  (OCaml being done now.)
- **BEAM / actor:** Elixir (`elixir-ls`), Erlang (`erlang_ls`), Gleam (typed BEAM).
- **Mainstream dynamic:** PHP (`intelephense`), Perl (`Perl::LanguageServer`),
  Lua (`lua-language-server`). (Ruby being done now.)
- **Scientific (fits the LaTeX/math theme):** Julia (`LanguageServer.jl`),
  R (`languageserver`), Fortran (`fortls`).
- **Modern systems:** Nim (`nimlangserver`), Crystal (`crystalline`), Odin (`ols`),
  V (`v-analyzer`), D (`serve-d`). (Zig being done now.)
- **Other:** Dart (`dart language-server`), Groovy.
- Containerization ease (from the 2026-07-09 survey): Lua/Perl/R/Fortran in dnf
  (easy); Gleam single-binary (easy); Clojure/Elixir/Julia moderate.

### Per-language toolchain / LSP cheat-sheet

Details to verify per project as it's built; captured here so the plan is concrete.

| Language | LSP server | Install in image (Fedora 44) | Emacs mode / package | Build / project model | Formatter |
|----------|-----------|------------------------------|----------------------|-----------------------|-----------|
| **C** | clangd | `dnf: clang clang-tools-extra` | `c-mode` + lsp-mode | meson/ninja → `compile_commands.json` | clang-format |
| **C++** | clangd | `dnf: clang clang-tools-extra` | `c++-mode` + lsp-mode | meson/cmake → `compile_commands.json` | clang-format |
| **Python** | **pyright** | `dnf: python3 nodejs npm` + `npm i -g pyright` (or `pip install pyright`) | `python-mode` + `lsp-pyright` | interpreted — no build; run the script | ruff (or black) |
| **Java** | Eclipse JDT LS (jdtls) | JDK (`dnf: java-latest-openjdk-devel`) + `lsp-java` downloads jdtls | `java-mode` + `lsp-java` | Maven or Gradle | google-java-format |
| **Kotlin** | kotlin-language-server (fwcd) | JDK + fetch/build KLS release | `kotlin-mode` + lsp-mode | Gradle | ktlint / ktfmt |
| **Rust** | rust-analyzer | rustup (`rust-analyzer` component) or `dnf: rust-analyzer` | `rust-mode`/`rustic` + lsp-mode | cargo (auto project model) | rustfmt |
| **Go** | gopls | `dnf: golang` + `go install golang.org/x/tools/gopls@latest` | `go-mode` + lsp-mode | go modules | gofmt / goimports |
| **TypeScript** | typescript-language-server (or vtsls) | `dnf: nodejs npm` + `npm i -g typescript typescript-language-server` | `typescript-mode` / `tsx` + lsp-mode | npm + `tsconfig.json` | prettier |
| **C# / .NET** | Roslyn / OmniSharp (`csharp-ls` alt) | .NET SDK (`dnf: dotnet-sdk-8.0` or MS repo) | `csharp-mode` + `lsp-csharp` | `dotnet` / MSBuild | `dotnet format` / csharpier |
| **Swift** | sourcekit-lsp | Swift toolchain for Fedora (tarball; no official dnf) | `swift-mode` + lsp-mode | Swift Package Manager (`swift build`) | swift-format |

Riskiest installs to scope early: **Swift** (no official Fedora package — toolchain
tarball, may be the fiddliest base image), **C#/.NET** (SDK via MS repo or dnf
module), **Kotlin** (KLS is not on MELPA-adjacent infra; needs a release fetch).

### Dependency management (Bill, 2026-07-09)

Each port should use its language's **idiomatic dependency/build manager**, and
pulling those dependencies is a welcome, expected part of project setup — not
something to avoid. Where idiomatic, use a real arg-parsing library (clap,
picocli, System.CommandLine, swift-argument-parser, …) rather than hand-rolling —
it exercises the package manager and gives the LSP more symbols to resolve.
Standard manager per language:

| Language | Dependency / build manager | Manifest | Registry |
|----------|----------------------------|----------|----------|
| C | none (system libs via `pkg-config`; glib from dnf) | `meson.build` | — |
| C++ | system libs / header-only; vcpkg or Conan (no single standard) | `meson.build`/`CMakeLists` | — |
| Python | pip + venv (or uv) | `requirements.txt` / `pyproject.toml` | PyPI |
| Java | **Maven** (or Gradle) | `pom.xml` / `build.gradle` | Maven Central |
| Kotlin | **Gradle** (Kotlin DSL) | `build.gradle.kts` | Maven Central |
| Rust | **Cargo** | `Cargo.toml` | crates.io |
| Go | **Go modules** | `go.mod` | module proxy |
| TypeScript | **npm** (or pnpm/yarn) | `package.json` | npm registry |
| C#/.NET | **NuGet** (`dotnet add package`) | `*.csproj` | nuget.org |
| Swift | **Swift Package Manager** | `Package.swift` | git-based |

**Caching caveat — interacts with the "build in the example target" decision.**
A toolchain-only image would re-download deps on *every* ephemeral
`make example`/`make shell` run. To avoid that, **pre-fetch deps at image-build
time** (a Dockerfile step that warms the cache: `cargo fetch`, `go mod download`,
`mvn -o`/`gradle --offline` after a resolve, `npm ci`, `dotnet restore`,
`swift package resolve`) so the in-container build is fast and offline. This
means the per-language Dockerfile COPYs the manifest (e.g. `Cargo.toml`) and
resolves deps before the source is mounted — the standard layer-caching pattern.
(The C template needs none of this — no third-party deps beyond system glib.)

## Decisions (settled 2026-07-09)

1. **Fully standalone projects — no dependencies between them.** Each subfolder
   is its own project: its own Dockerfile, its own Makefile, its own vendored
   `.emacs.d/` (with its own `elpa/` and `update-emacs-packages`), configuring
   LSP for **only that one language**. No shared config, no shared base image, no
   top-level Makefile coupling. You can `cd` into any one and it stands alone —
   copy it out of the repo and it still works. (N copies of the elpa tree is the
   accepted cost of standalone-ness.)
2. **One image per project, minimal.** Each Dockerfile installs only that
   language's toolchain + LSP server + emacs — nothing another project needs. No
   `FROM` a shared base.

3. **Each project reimplements the texExpToPng CLI** in its language (see Goal),
   not a hello-world. Same options, same latex→dvipng pipeline, same
   `make example` sample. This is the standard "real code" for LSP to work on.
4. **Emacs packages are vendored ONLY via `make update-emacs-packages`** (Bill,
   2026-07-09). The committed `elpa/` tree is the single source of truth; the
   `update-emacs-packages` target is the *only* thing that pulls/refreshes it.
   **`make image` must not pull or touch emacs packages** in the end state — it
   builds the image (emacs binary + toolchain + app) and relies on the committed
   `elpa/` being bind-mounted at `make shell` time.
   - **Temporary during this work:** the current templates DO pull packages in
     `make image` (the `image` target passes `$(ELPA_MOUNT)` to `podman build`
     and the Dockerfile runs `emacs --batch --load install-melpa-packages.el`),
     which is how testing vendored e.g. `python/elpa`. Bill is fine with this for
     now. **Before final commit it must be removed** — see the Phase 2 task.
   - **Hardened the `update-emacs-packages` flow 2026-07-09** (all 20 folders),
     after Bill's first pass failed transiently on 9 (python, rust, typescript,
     swift, scala, zsh, ruby, zig, racket → no `elpa/`). Three fixes: (a) `mkdir
     -p …/elpa` before the `find … -delete` (container- and host-side) so a fresh
     checkout / cached `make image` can't leave `elpa/` absent → the old
     "no such folder" failure; (b) dropped the brittle `set -e` in the container
     `-c` so a benign emacs warning can't abort before packages are written;
     (c) added `compat` first to every `install-melpa-packages.el` so the
     intermittent `compat-31` macro-expansion error can't occur. Re-running the
     9 (Bill is doing this) now succeeds reliably.

### Remaining (non-blocking) open questions
- Repo-level `README.md` indexing the subfolders — worth having, but purely
  descriptive (no build coupling, per decision #1).

## Plan

### Phase 0 — repo scaffolding & template
- [x] Create repo skeleton: top-level `README.md`, `CLAUDE.md`, `.gitignore`.
- [x] Establish the `c/` language template by copying a cleaned texExpToPng
      (stripped `*.elc`/`*.eln`, `.lsp-session-v1`, `eln-cache`), adapting
      `CONTAINER_NAME=texexptopng-c` and fixing the `example` target's hardcoded
      `podman`/image-name to `$(CONTAINER_CMD)`/`$(CONTAINER_NAME)`. Rewrote
      `c/README.md` + `c/CLAUDE.md` for the subfolder. Copy-to-start-from, not a
      shared dependency (decision #1).
- [x] **Build approach — REVISED to build in the Dockerfile** (Bill, 2026-07-09,
      superseding the earlier "build in the example target" choice). All building
      **and package downloads** happen as an image-build stage, so the image ships
      a ready-to-run binary and (for languages with deps) pre-downloaded deps —
      nothing builds or downloads at `make example`/run time. Implemented in `c/`:
      Dockerfile COPYs `meson.build` + `src/` after the toolchain install and
      `RUN`s `buildDebug.sh` (meson setup + compile + install → binary on PATH,
      `builddir` + `compile_commands.json` baked in). `make example` just runs the
      prebuilt binary via the entrypoint (mount `./output` only); `example.sh`
      removed. `shell.sh` reverted to plain `cd + exec bash` — the image is
      prebuilt so the shell (binary + clangd `compile_commands.json`) works off
      the bat with no runtime build. **Every language folder follows this
      pattern:** Dockerfile COPYs its manifest (`Cargo.toml`/`go.mod`/…), resolves
      deps, COPYs source, builds — all at image-build time.
- [x] Verify `c/` end-to-end **nested** with the Dockerfile-build design
      (2026-07-09). `make image` compiles + installs the CLI as an image-build
      stage (log: "Linking target texExpToPng" → "Installing texExpToPng to
      /usr/local/bin"); the image ships `texExpToPng` on `PATH` +
      `builddir`/`compile_commands.json`. `make example
      PODMAN_RUN_FLAGS=--cgroups=disabled` runs the prebuilt binary and renders a
      valid 712×101 PNG (no runtime build). Threaded a `PODMAN_RUN_FLAGS`
      passthrough through the run targets for nested support. **Not exercised:**
      interactive Emacs clangd session (needs a TTY/human).
- [ ] **Optional polish:** the `example` target only mounts `meson.build` +
      `src/tex_exp_to_png.c` individually, so adding a source file to the C port
      would need a new `-v`. Fine for a 1-file program; revisit if a language
      port grows multiple source files (mount the whole `src/` dir instead).

### Phase 1 — one subfolder per language
Each item = a standalone subfolder containing **texExpToPng reimplemented in
that language**, verified: `make image` + `make example` renders the sample PNG,
and `make shell` gives working LSP (hover/completion/goto-def in Emacs) + a
formatter. Every image also carries TeX Live (`latex` + `dvipng`).
- [ ] **C** — the original; port from cleaned texExpToPng (glib CLI).
- [ ] **C++** — clangd; port with a C++ toolchain (e.g. CLI11/argparse or glibmm).
- [x] **Python** — pyright via `lsp-pyright`. Done + verified nested
      (2026-07-09): `python/` — `click`-based CLI port
      (`src/texexptopng/__main__.py`), `pyproject.toml` package. Dockerfile builds
      the venv + `pip install -e .` (pulled click 8.4.2) + `ruff`, and
      `npm i -g pyright`, all at image-build time (2.3 GB image).
      `make example PODMAN_RUN_FLAGS=--cgroups=disabled` renders a valid 712×101
      PNG from the prebuilt package. `pyright` runs headlessly with **0 errors**
      (resolves `click` via `/venv` from `pyrightconfig.json`) — LSP server side
      proven; `texExpToPng` + `pyright-langserver` on PATH. `lsp-pyright` (+ the
      rest) was **auto-vendored into `elpa/` by `make image`** (the `ELPA_MOUNT`
      is mounted RW during `podman build`, so the image's `emacs --batch` install
      writes packages to the host tree) — so the Emacs shell LSP works off the
      bat; the `elpa/` packages are just left **unstaged** per Bill's request.
- [x] **Rust** — rust-analyzer + cargo. Done + verified nested (2026-07-09):
      `rust/` — `clap`-derive CLI port (`src/main.rs`), `Cargo.toml` with
      `[[bin]] name = texExpToPng`. Dockerfile `cargo build --release` (pulled
      clap v4.6.1 + deps from crates.io) + installs binary, all at image-build
      time (2.44 GB image); `rust-analyzer` + `rustfmt` via dnf; `init.el` hooks
      `rust-mode` → lsp-mode. `make example PODMAN_RUN_FLAGS=--cgroups=disabled`
      renders a valid 712×101 PNG. `cargo check --offline` succeeds in the image
      → clap is cached, so **rust-analyzer runs offline** in the shell (no runtime
      downloads). `texExpToPng` + `rust-analyzer` on PATH. `elpa/` auto-vendored
      by `make image` (unstaged, per decision #4).
- [ ] **Go** — gopls + modules (flag/pflag; os/exec).
- [ ] **TypeScript** — typescript-language-server + node (commander; child_process).
- [ ] **Java** — jdtls via lsp-java + Maven/Gradle (picocli; ProcessBuilder).
- [ ] **Kotlin** — kotlin-language-server + Gradle (clikt; ProcessBuilder).
- [ ] **C# / .NET** — Roslyn/OmniSharp + dotnet SDK (System.CommandLine; Process).
- [ ] **Swift** — sourcekit-lsp + Swift toolchain (ArgumentParser; Foundation Process).
- [ ] **Haskell** — haskell-language-server + GHC (cabal; `optparse-applicative`).
- [ ] **Scala** — Metals + scala-cli/sbt (`scopt`/`decline`).
- [ ] **Bash** — bash-language-server (getopts; the CLI is a shell script).
- [ ] **Zsh** — bash-language-server (zsh script; `zparseopts`).
- [ ] **Ksh** — bash-language-server (ksh script; getopts).
- [ ] **Nushell** — nushell's built-in LSP (`nu --lsp`); `.nu` script.
      Note: the shell-family ports have no compile step — `make example` runs the
      script directly (no build stage), and there's no third-party dep to pull.
- [x] **Racket** — `racket-langserver` (`raco pkg`); `racket/cmdline`; `raco exe`
      binary. Verified nested 2026-07-09.
- [x] **OCaml** — `ocaml-lsp-server` (opam, system switch — installed OK); dune +
      Fedora `ocaml-cmdliner`, **bytecode** build (`byte_complete`, since Fedora
      cmdliner ships no `.cmxa`). Verified nested 2026-07-09.
- [x] **Ruby** — `ruby-lsp` (gem); stdlib `OptionParser` (script, no compile).
      Verified nested 2026-07-09.
- [x] **Zig** — `zls` 0.16.0 (matches Fedora `zig` 0.16.0); std lib only. Rewrote
      for Zig 0.16's new IO model (`std.process.Init`, `std.Io.Threaded`).
      Verified nested 2026-07-09.

### Phase 2 — polish
- [ ] **REQUIRED before final commit — decouple emacs packages from `make image`**
      (per decision #4). In **every** folder (`c/`, `python/`, `rust/`, … and the
      upstream `texExpToPng`): (a) remove `$(ELPA_MOUNT)` from the `image` target's
      `podman build`, and (b) remove the `emacs --batch --load
      install-melpa-packages.el` line from the Dockerfile (keep `dnf install
      emacs`). Result: `make image` never pulls emacs packages; `make
      update-emacs-packages` (which installs via its own `podman run` step into
      the mounted host `elpa/`) is the sole vendoring target; `make shell` uses
      the committed `elpa/`. Do this once Bill is ready to vendor+commit packages.
- [ ] Top-level README documenting each subfolder + how to launch it.
- [ ] Conformance pass against Bill's container template (`github.com/billsix/runClaudeInContainer:entrypoint/dotfiles/.claude/CLAUDE.md`):
      make targets, build-arg defaults, `:Z`/`:z` mounts, `image-export`/`import`.
- [ ] Confirm each image runs **nested** (`--cgroups=disabled` auto-applies via
      `PODMAN_RUN_FLAGS`) per the sandbox
      rules, since that's how Bill will exercise them here.

## Notes

- Suggested build order (easy → hard): C → Python → C++ → Rust → Go → TypeScript
  → Java → Kotlin → C# → Swift. Front-loads quick wins (Python is interpreted, no
  build step) and defers the toolchain-fiddly ones (Swift, C#, Kotlin).
- This is a long task; consider splitting Phase 1 into per-language task docs
  (via `/findings-to-tasks` or `/new-task`) once Phase 0 nails the template.
