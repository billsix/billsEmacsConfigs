#!/usr/bin/env bash
# The image is built at `make image` time: scala-cli packaged the app jar and
# Metals is installed (on PATH), so `texExpToPng` works and the LSP runs off the
# bat. Rebuild after editing source: scala-cli --power package src --assembly.
set -e
cd /root/texExpToPng
exec bash "$@"
