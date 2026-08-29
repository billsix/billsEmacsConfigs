#!/bin/env bash
# The image is built at `make image` time: zig compiled the binary and zls is on
# PATH, so `texExpToPng` works and the LSP runs off the bat. Rebuild after editing
# source: zig build-exe src/main.zig -O ReleaseSafe --name texExpToPng.
set -e
cd /root/texExpToPng
exec bash "$@"
