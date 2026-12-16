#!/bin/env bash
# The image is built at `make image` time: zig compiled the binary and zls is on
# PATH, so `texExpToPng` works and the LSP runs off the bat. Rebuild after editing
# source: zig build -Doptimize=ReleaseSafe --prefix /usr/local.
set -e
cd /root/texExpToPng
exec bash "$@"
