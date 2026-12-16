#!/usr/bin/env bash
# install-shfmt.sh -- install shfmt (github.com/mvdan/sh), the shell formatter
# `make format` runs, from its upstream release binary: Fedora 45 does not package it.
#
# Pinned by version and SHA-256, so the formatter cannot change under the example; bump
# SHFMT_VERSION and SHFMT_SHA256 together. x86_64 only. Runs on a bare Fedora host as
# well as in the image build.
set -euo pipefail

declare -r SHFMT_VERSION=v3.14.1
# SHA-256 of the release asset below, as pinned by github.com/billsix/runClaudeInContainer
# `entrypoint/01b-install-binary-tools.sh` (the project publishes no checksum file).
declare -r SHFMT_SHA256=76e77641faa025814b77f153b29796b8e6fa2fca03e0c76a691608b86c7ea7bf

declare tmp
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/shfmt" \
    "https://github.com/mvdan/sh/releases/download/${SHFMT_VERSION}/shfmt_${SHFMT_VERSION}_linux_amd64"
echo "$SHFMT_SHA256  $tmp/shfmt" | sha256sum -c --quiet -
install -m 0755 "$tmp/shfmt" /usr/local/bin/shfmt
shfmt --version
