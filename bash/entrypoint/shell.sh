#!/usr/bin/env bash
# The CLI is a shell script installed to /usr/local/bin at image build, and
# bash-language-server is installed globally (on PATH), so `texExpToPng` works
# and the LSP runs off the bat. No build step (the script is the program).
set -e
cd /root/texExpToPng
exec bash "$@"
