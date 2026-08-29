#!/bin/env bash
# The CLI is a Nushell script installed to /usr/local/bin at image build, and nu
# (whose built-in LSP is `nu --lsp`) is on PATH — so `texExpToPng` works and the
# LSP runs off the bat. No build step (the script *is* the program).
set -e
cd /root/texExpToPng
exec bash "$@"
