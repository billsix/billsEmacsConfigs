#!/usr/bin/env bash
# The image is built at `make image` time: the binary is installed and the module
# cache (pflag) is populated, so `texExpToPng` is on PATH and gopls works off the
# bat (offline) on the mounted source. Rebuild: go build.
set -e
cd /root/texExpToPng
exec bash "$@"
