# Upgrade the container base from Fedora 44 to Fedora 45

**Status:** in progress
**Priority:** 4
**Difficulty:** 7

## BLUF
Bump all ~24 per-language Dockerfiles (`<lang>/Dockerfile`) to `fedora:45` and
build each language-toolchain image nested (maintainer chose: build all 24).
"Done" = every language image builds on 45; document any that can't.

## Context
Fleet-wide Fedora 44 → 45 bump (William Emerison Six <billsix@gmail.com>,
2026-11-05). Fedora 45: GCC 16.2 / clang LLVM 23, Python 3.15, glibc 2.44. Each
`<lang>/` sets up a language toolchain + emacs; risk is per-language: a toolchain
package renamed/dropped in F45, a version bump, or emacs/MELPA. Build them in a
loop; a failure is isolated to one language.

## Plan
1. Bump all ~24 FROM lines. 2. Build each `<lang>` image nested, batch by batch;
log per-language result here. 3. Fix per-language breakage minimally (discretion).
4. Stage by path; archive.

## Notes / findings — per-language build results
(appended as the builds run)
