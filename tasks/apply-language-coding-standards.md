# Apply the new per-language coding standards to the example projects

**Status:** blocked

**Blocked on:** github.com/billsix/runClaudeInContainer
`tasks/coding-standards-for-the-remaining-languages.md` being done (a coding standard
for each language here that had none).

**Recheck:** in a runClaudeInContainer session,
`ls ~/.claude/reference/ | grep -c coding-standard` shows the new guides, and that task
is under `tasks/archive/` in runClaudeInContainer.

**Priority:** 8 (blocked)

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

## Plan

1. Per language, one commit: apply the guide to `<lang>/`, run its `make format` and
   build, and note here what changed and what was left alone and why.
2. Where a guide was wrong, unclear or silent, fix it in runClaudeInContainer and its
   runCrushInContainer copy (a branch in each), citing this task.
3. Point each `<lang>/CLAUDE.md` at its guide.
