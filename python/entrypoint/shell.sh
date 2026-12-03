#!/bin/env bash
# The image is built at `make image` time: the venv is created and the package +
# deps (click) + basedpyright are installed. ~/.bashrc activates the venv, so the
# shell works off the bat (texExpToPng + basedpyright on PATH). No build needed here.
set -e
cd /root/texExpToPng
exec bash "$@"
