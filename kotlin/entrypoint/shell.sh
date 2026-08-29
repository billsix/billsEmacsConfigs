#!/bin/env bash
# The image is built at `make image` time: gradle built the shaded jar and the
# kotlin-language-server is under /opt (on PATH), so `texExpToPng` works and the
# LSP runs off the bat. Rebuild after editing source: gradle shadowJar.
set -e
cd /root/texExpToPng
exec bash "$@"
