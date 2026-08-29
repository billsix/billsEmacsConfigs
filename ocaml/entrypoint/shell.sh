#!/bin/env bash
# The image is built at `make image` time: dune built + installed the binary and
# ocaml-lsp-server (ocamllsp) is on PATH, so `texExpToPng` works and the LSP runs
# off the bat. Rebuild after editing source: dune build.
set -e
cd /root/texExpToPng
exec bash "$@"
