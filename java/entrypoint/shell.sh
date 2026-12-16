#!/usr/bin/env bash
# The image is built at `make image` time: mvn packaged the shaded jar and jdtls
# is installed under /opt, so `texExpToPng` works and lsp-java finds its server
# off the bat. Rebuild after editing source: mvn package.
set -e
cd /root/texExpToPng
exec bash "$@"
