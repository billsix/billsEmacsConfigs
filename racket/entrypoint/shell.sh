#!/bin/env bash
# The image is built at `make image` time: `raco exe` compiled the binary and
# racket-langserver is installed, so `texExpToPng` works and the LSP runs off the
# bat. Rebuild after editing source: raco exe -o texExpToPng src/texExpToPng.rkt.
set -e
cd /root/texExpToPng
exec bash "$@"
