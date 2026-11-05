# Upgrade the container base from Fedora 44 to Fedora 45 (done)

Fleet-wide Fedora 44 → 45 bump (William Emerison Six <billsix@gmail.com>,
2026-11-05). Bumped the `FROM` line of all **20** per-language Dockerfiles
(`<lang>/Dockerfile`: bash c cpp csharp go haskell java kotlin ksh nushell ocaml
python racket ruby rust scala swift typescript zig zsh) to `fedora:45` and built
every image nested. Result: **all 20 build on Fedora 45.**

## What broke and how it was fixed

15 images built with only the `FROM` bump. 5 hit real F45 package changes:

- **bash, ksh, zsh — `No match for argument: shfmt`.** `shfmt` is no longer
  packaged in Fedora 45 (it survives only bundled inside
  `nodejs-bash-language-server`, not as a standalone package). Dropped `shfmt`
  from the dnf list and installed the upstream release binary (mvdan/sh
  `v3.14.1`, a single statically-linked Go binary) into `/usr/local/bin` in its
  own `RUN` layer, pinned by `ARG SHFMT_VERSION`. `entrypoint/format.sh` already
  no-ops when shfmt is absent, but these shell-config images are meant to carry it.
- **csharp — `No match for argument: dotnet-sdk-8.0`.** F45 dropped the 8.0 SDK;
  it ships `dotnet-sdk-10.0` (LTS) and `dotnet-sdk-11.0` (preview). Bumped to
  `dotnet-sdk-10.0`.
- **racket — `raco pkg install racket-langserver` failed: "SSL not available …
  could not load foreign library libcrypto.so".** F45 moved OpenSSL to 4.0.x;
  racket v9.3 dlopens the *unversioned* `libcrypto.so`/`libssl.so`, which now live
  only in `openssl-devel` (the base image ships just `libcrypto.so.4`). Added
  `openssl-devel` to the dnf list — the supported mechanism (provides the
  symlinks and self-heals across OpenSSL soname bumps); verified
  `ssl-secure-client-context` then succeeds. Chosen over hand-made symlinks.

## Verification

Two nested `make image` sweeps (1800s timeout each, continue-on-fail): the first
built 15/20 and surfaced the 5 failures; after the fixes, a focused rebuild of
bash/csharp/ksh/racket/zsh returned `EXIT=0` for all five. 20/20 green.
