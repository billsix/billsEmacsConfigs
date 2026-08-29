#!/bin/env bash
# The image is built at `make image` time: the release binary is installed and
# `clap` is cached in ~/.cargo, so `texExpToPng` is on PATH and rust-analyzer
# works off the bat (offline) on the mounted source. Rebuild: cargo build.
set -e
cd /root/texExpToPng
exec bash "$@"
