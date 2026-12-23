# Apply the new per-language coding standards to the example projects

**Done:** 2026-12-16 (go-ahead from William Emerison Six <billsix@gmail.com>,
2026-12-16)

## What was asked

> Make a task in Bill's Emacs configs, that's blocked until this first task is done, to
> apply those standards, and backport any new learnings to those guides.

## What was done

All 15 example projects without a guide of their own (bash, csharp, go, java, kotlin,
ksh, nushell, ocaml, racket, ruby, scala, swift, typescript, zig, zsh) were brought up
to their coding standard from github.com/billsix/runClaudeInContainer
`tasks/reference/`, one commit per language on branch `apply-language-coding-standards`.
Each `<lang>/CLAUDE.md` names its guide and states the project's error strategy and
gate.

The pattern was the same in every language:

- **A formatter and linter, pinned, in the image.** A tool Fedora 45 does not package is
  installed by a bind-mounted `entrypoint/install-*.sh` at a pinned version (and
  checksum where upstream publishes one): ocamlformat from opam, RuboCop from gem, the
  Racket `fmt` package, shfmt, google-java-format 2.0.0, ktlint 1.8.0 and detekt-cli
  1.23.8, staticcheck/revive/exhaustive, swift-format.
- **A `make check` beside `make format`**: the same steps without rewriting. Both run
  every step and fail if any failed, a missing tool included.
- **The compiler's warnings are errors** where the language has them
  (`-Xlint:all -Werror` with Error Prone, Kotlin `allWarningsAsErrors`, Scala
  `-Werror -Wunused:all -Wnonunit-statement -Wshadow:all`, C# `TreatWarningsAsErrors`,
  …).
- **Every binding carries its type** where the language allows one, and errors return to
  `main`, which prints once and exits 1.
- **Batch targets dropped `-it`**; `shell` keeps it. The `COPY entrypoint/*.sh` lines
  moved to the end of each Dockerfile, so editing a script rebuilds only those layers.
- **Dependencies are downloaded into a committed image layer**, not a cache mount, so
  `make shell` works offline (Maven `~/.m2`, Gradle, `go mod download`, coursier,
  `Package.resolved` for Swift).
- **Tests were added only where the guide's default form is cheap:** Go's
  `Example_dvipngArgs`. The other examples have none (decision 07 below).

Commit `fa0ab76` also changed the bare `cd /root/texExpToPng` in four entrypoints
(csharp, swift, typescript, zig) to `cd … || exit 1` (ShellCheck SC2164).

### Verification

Each language's image was rebuilt; `make format` ran twice with no rewrite on the second
run; `make example` rendered the 712×101 PNG. For the ten languages verified by the
helper agents, a planted format error or warning was also shown to fail the gate. The
Markdown files passed the pinned mdformat check.

### What applying the guides found that predated this work

- **The ruby, nushell and zsh images had no `/root/texExpToPng`,** so `make example` ran
  in `/`. They now create it.
- **Fedora 45's `java-latest-openjdk-devel` is JDK 27**, not the LTS; and
  google-java-format 1.24.0, which the image used, crashes on JDK 25, so `make format`
  had been failing. java now installs `java-25-openjdk-devel` and `maven-openjdk25`.
- **csharp-ls 0.11.0 did not start** on the image's .NET 10; `DOTNET_ROLL_FORWARD=Major`
  fixes it, and the project now targets the installed SDK (`global.json`).
- **No real formatter ran in ocaml, racket or ruby**, and swift's `format.sh` skipped
  silently without swift-format.
- **The java example had never been through google-java-format** (both 1.37 and 2.0
  stack picocli's multi-element `@Option`s).
- **zsh's README named the bash image**; ocaml's build needed `ocaml-cmdliner-devel`.

### Guide corrections

Written back while applying them, on branch `apply-language-coding-standards`:
github.com/billsix/runClaudeInContainer commits `9ad3902` (csharp, nushell, ocaml,
racket, ruby, shell, swift, typescript, zig, and `shell-and-gate-scripts.md`) and
`f373176` (go, java, kotlin, scala), mirrored byte-identically into
github.com/billsix/runCrushInContainer; and the `cd <dir> || exit 1` entrypoint rule in
the personal template, github.com/billsix/dotfiles branch
`apply-language-coding-standards`.

### Left alone

- **The bare `cd` in the c, cpp, haskell, python and rust entrypoints** (SC2164): those
  languages are covered by
  `tasks/archive/2026/12/23/apply-naming-and-scope-rules-per-language.md`, not this
  task.
- **detekt runs without type resolution**: detekt-cli 1.23.8 is built against Kotlin
  2.0.21 and the build uses 2.2.20, so its type-resolved rules (`NoNameShadowing`) are
  off until a detekt for 2.2 ships.

### Incident

Building fifteen images at once filled the 2.7 TB container store to 9 MB free. The
builds were stopped and re-run one at a time with a 25 GB free-space floor.

## Decisions

Go-ahead from William Emerison Six <billsix@gmail.com>, 2026-12-16; the agent made these
choices at his direction.

01. **One branch, one commit per language**, so each can be reviewed or reverted alone.
02. **A tool Fedora does not package is installed pinned, in the image**, by a
    bind-mounted install script; an unpinned install would let the gate change under the
    example (geometricalgebra's `ty` failure).
03. **A gate that cannot run its tool fails**, and every chained `format.sh` reports all
    steps and fails if any failed.
04. **Batch `make` targets drop `-it`**; `shell` keeps it.
05. **Version mismatches are fixed in the example, not worked around** (csharp's target
    framework, java's formatter and JDK, typescript's lockfile).
06. **Error handling follows each guide**: helpers return errors to `main`.
07. **Tests only where the guide's default form is cheap**; the request was to apply the
    standard, not to build test suites.
08. **Each `<lang>/CLAUDE.md` names its guide.**
09. **Verification per language:** rebuilt image, `make format` green and idempotent,
    `make example` renders the PNG.
10. **The work was split across three helper agents**, five languages each; the agent
    that started the task reviewed and committed every language. The java/kotlin/scala/
    go/bash agent stalled before reporting, so its five languages were verified by the
    main agent.
