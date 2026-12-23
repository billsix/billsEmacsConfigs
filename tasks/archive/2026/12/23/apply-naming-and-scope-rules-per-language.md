# Apply the naming and scope rules, per language (C, C++, Haskell, Python, Rust, bash)

**Completed:** 2026-12-23 (William Emerison Six <billsix@gmail.com>), by the agent in an
overnight batch, on branch `naming-and-scope-2026-12-23`. Created 2026-11-25.

**Source:** github.com/billsix/towersofhanoi
`tasks/apply-naming-and-scope-rules-per-language-across-repositories.md` (the fleet task
that wrote this one).

## The rules

Five naming and scope rules, written per language in the coding standards of
github.com/billsix/runClaudeInContainer `tasks/reference/`: inline a binding used once;
a binding used twice does not automatically earn a name; declare at the point of use;
nest a one-caller helper in its caller (in C, a `static` function directly above it; not
in bash); shadow deliberately where the language allows it.

## Decisions

1. **In scope:** the example projects whose language had a guide before 2026-12-16 (C,
   C++, Haskell, Python, Rust), `update-all-emacs-packages.sh`, and the `entrypoint/`
   scripts added since the 2026-11-26 fleet pass.
2. **Out:** the other fifteen example projects, brought up to their language's guide on
   2026-12-16 (`tasks/archive/2026/12/16/apply-language-coding-standards.md`); `tools/`,
   copies of the fleet's shared scripts; Emacs Lisp.
3. **The examples are ports of one program,** so a change that would make one differ in
   shape from its siblings needed a reason from that language's standard.

## What changed

`c/src/tex_exp_to_png.c`: `read_file` and `print_usage`, each called once by `main`,
became `static`, as in github.com/billsix/tex-expression-to-png, which this example is
derived from.

## Left alone

- **C++:** the helpers are already in an anonymous namespace above `main`.
- **Haskell:** `template` and `optionsParser` have one caller each but stay at the top
  level: they are the document and the command line that every port of the program
  defines there. `dvipngArgs` takes several lines, so it keeps its name.
- **Python, Rust:** the one helper in each has two callers, and no local is bound once
  and read once on one line.
- **bash:** the leads were `readonly` version and checksum pins at the top of install
  scripts, which the rule keeps. `update-all-emacs-packages.sh` has no single-use
  assignment.

## Verification

The `texexptopng-c` image did not exist, and its build was queued behind other projects'
builds and cancelled without running, so `make image` and `make example` were not run
for `c/`. Instead the changed source was compiled with clang and Meson in the
`tex-expression-to-png` image: it built, rendered a PNG, and exited 1 on a missing
option. `clang-format` is clean with the project's `.clang-format`.
