#!/bin/env bash
# The image is built at `make image` time: cabal built + installed the binary and
# haskell-language-server is under /opt on PATH, so `texExpToPng` works and the
# LSP runs off the bat. Rebuild after editing source: cabal build.
set -e
cd /root/texExpToPng
exec bash "$@"
