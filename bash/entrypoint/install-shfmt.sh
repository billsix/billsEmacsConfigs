#!/usr/bin/env bash
# install-shfmt.sh -- install shfmt (github.com/mvdan/sh), the shell formatter, from its
# pinned upstream release binary into /usr/local/bin. Fedora 45 does not package it.
# Bump SHFMT_VERSION and SHFMT_SHA256 together: download the new asset and
# `sha256sum` it (the project publishes no checksum file). x86_64 only.
set -euo pipefail

readonly SHFMT_VERSION=v3.14.1
readonly SHFMT_SHA256=76e77641faa025814b77f153b29796b8e6fa2fca03e0c76a691608b86c7ea7bf

declare tmp
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/shfmt" \
    "https://github.com/mvdan/sh/releases/download/${SHFMT_VERSION}/shfmt_${SHFMT_VERSION}_linux_amd64"
echo "$SHFMT_SHA256  $tmp/shfmt" | sha256sum -c --quiet -
install -m 0755 "$tmp/shfmt" /usr/local/bin/shfmt
shfmt --version
