#!/bin/env bash
# The image is built at `make image` time: deps installed (node_modules), tsc
# compiled to dist/, and typescript-language-server is on PATH — so `texExpToPng`
# works and ts-ls runs off the bat. Recompile edited source: npm run build.
set -e
cd /root/texExpToPng
exec bash "$@"
