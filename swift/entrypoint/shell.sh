#!/bin/env bash
# The image is built at `make image` time: swift built the release binary and the
# Swift toolchain (incl. sourcekit-lsp) is under /opt/swift on PATH, so
# `texExpToPng` works and the LSP runs off the bat. Rebuild: swift build -c release.
set -e
cd /root/texExpToPng
exec bash "$@"
