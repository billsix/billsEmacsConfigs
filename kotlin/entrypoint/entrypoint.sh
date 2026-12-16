#!/usr/bin/env bash
# Render "$1" at "$2" DPI to /output/"$3" with the installed CLI (`make example`),
# working in a scratch directory for formula.tex and its by-products.
set -euo pipefail
declare scratch
scratch="$(mktemp -d)"
cd "$scratch"
exec texExpToPng --exp "$1" --size "$2" --output /output/"$3"
