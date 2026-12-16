# Apply the new per-language coding standards to the example projects

**Status:** in progress (go-ahead 2026-12-16)

**Priority:** 6

**Difficulty:** 6

**Created:** 2026-12-16 (William Emerison Six <billsix@gmail.com>)

## What was asked

> Make a task in Bill's Emacs configs, that's blocked until this first task is done, to
> apply those standards, and backport any new learnings to those guides.

## BLUF

Once each language here has a coding standard, bring every example project in this
repository up to its standard, and write back into the guides whatever applying them
taught. Done means each `<lang>/` project conforms, with its own `make format` and build
green, and each guide records the lessons, with its runCrushInContainer copy updated.

## Context

- The guides live in github.com/billsix/runClaudeInContainer `tasks/reference/` (mounted
  at `~/.claude/reference/`), with byte-identical copies in
  github.com/billsix/runCrushInContainer
  `client/entrypoint/dotfiles/.config/crush/reference/`.
- The languages: go, scala, kotlin, java, csharp, swift, typescript, ocaml, racket,
  ruby, zig, and the shells bash, ksh, zsh and nushell. Python, Rust, C, C++ and Haskell
  already have guides; `tasks/apply-naming-and-scope-rules-per-language.md` covers
  those.
- This repository is the maintainer's own, so a whole-project sweep to the standard is
  welcome.

## What the guides found in the examples (2026-12-16)

Found while writing the guides, not yet checked by running each example's gate; each
guide's section "What the billsEmacsConfigs example does today" has the detail.

- **No real formatter runs in three examples:** `ocaml/` (ocamlformat is not installed
  and there is no `.ocamlformat`), `racket/` (the `fmt` package is not installed;
  `racket-langserver` depends on `fixw`, not `fmt`) and `ruby/` (RuboCop is not
  installed). Their `format.sh` falls back every time. Fedora 45 packages none of
  ocamlformat, rubocop, steep or shfmt; the guides name opam, gem or a pinned upstream
  binary.
- **`swift/`'s `format.sh` skips silently** when swift-format is missing.
- **`java/`'s `make format` probably fails:** google-java-format 1.24.0 crashes on JDK
  25\.
- **`nushell/`'s `nu-check` without `--debug` never fails.**
- **`go/`:** `gofmt -l` exits 0 on a diff, so the guide uses `gofmt -d`; revive needs
  `-set_exit_status`. The example exits from helpers rather than returning an error to
  `main`; so does `zig/`.
- **`csharp/` targets net8.0 but the image installs dotnet 10.**
- **`typescript/` has no lockfile.**
- **Several `format` targets pass `-it`,** which a batch run must not
  (`shell-and-gate-scripts.md`, "Batch container runs don't take `-it`").
- **None of the `ocaml/`, `racket/` or `ruby/` `format.sh` scripts propagates a step's
  failure.**
- **Not verified online, to check while installing the tools:** `raco review`'s exit
  status; ocamlformat 0.30.0 as the pin; `dune fmt` against
  `dune build @fmt --auto-promote`; Fedora 45's dune version (3.21 or later); Typed
  Racket's `typed/rackunit`; that minitest is bundled with Fedora 45's Ruby; the reason
  syntax on a RuboCop or ShellCheck suppression.

## Plan

1. Per language, one commit: apply the guide to `<lang>/`, run its `make format` and
   build, and note here what changed and what was left alone and why.
2. Where a guide was wrong, unclear or silent, fix it in runClaudeInContainer and its
   runCrushInContainer copy (a branch in each), citing this task.
3. Point each `<lang>/CLAUDE.md` at its guide.

## Decisions

Go-ahead from William Emerison Six <billsix@gmail.com>, 2026-12-16; the choices below
were made by the agent at his direction, for him to review here.

01. **One branch, `apply-language-coding-standards`, and one commit per language**, so
    each language can be reviewed or reverted alone. Guide fixes go on a branch of the
    same name in runClaudeInContainer and runCrushInContainer, byte-identical.
02. **A tool Fedora does not package is installed pinned, in the image**, by a
    bind-mounted install script as the template does it: ocamlformat from opam, RuboCop
    from gem, the Racket `fmt` package from `raco pkg`, shfmt as the repositories
    already fetch it. An unpinned install would let the gate change under the example,
    the failure geometricalgebra hit with `ty`.
03. **A gate that cannot run its tool fails**, instead of falling back or skipping, and
    every `format.sh` that chains steps reports them all and fails if any failed
    (`status=0; … || status=1; exit $status`).
04. **Batch `make` targets drop `-it`** (format, example, build); `shell` keeps it.
05. **The version mismatches are fixed in the example, not worked around:** csharp
    targets the .NET the image installs; java uses a google-java-format release that
    runs on the image's JDK; typescript gets a lockfile.
06. **Error handling follows each guide:** Go and Zig return errors to `main` instead of
    exiting from helpers.
07. **Tests are added only where the guide's default test form is cheap in the example**
    (Go `Example` functions, Rust-style inline blocks where the language has them); none
    of the examples has tests today, and the request was to apply the standard, not to
    build a test suite.
08. **Each `<lang>/CLAUDE.md` names its guide** by its
    github.com/billsix/runClaudeInContainer path.
09. **Verification per language:** the image rebuilt, `make format` green and
    idempotent, `make example` rendering a PNG.
10. **The work is split across three helper agents** (five languages each, run in
    parallel), because each language needs its own image build; the agent that started
    this task reviews and commits each language's diff.
