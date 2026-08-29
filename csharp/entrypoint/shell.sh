#!/bin/env bash
# The image is built at `make image` time: dotnet published the app and csharp-ls
# is installed as a global tool (on PATH), so `texExpToPng` works and the LSP runs
# off the bat. Rebuild after editing source: dotnet build.
set -e
cd /root/texExpToPng
exec bash "$@"
