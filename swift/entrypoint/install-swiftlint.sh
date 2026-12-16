#!/usr/bin/env bash
# install-swiftlint.sh -- install SwiftLint (github.com/realm/SwiftLint), which carries
# the annotate-every-binding check (`explicit_type_interface`) that swift-format lacks,
# from its upstream Linux release: no Fedora 45 package ships it.
#
# Installs the release's statically linked `swiftlint-static` binary as `swiftlint`.
# Pinned by version and SHA-256, so the linter cannot change under the example; bump
# SWIFTLINT_VERSION and SWIFTLINT_SHA256 together (download the zip, `sha256sum` it).
# x86_64 only. Runs on a bare Fedora host as well as in the image build.
set -euo pipefail

declare -r SWIFTLINT_VERSION=0.65.1
declare -r SWIFTLINT_SHA256=caeed6f4a679c35539ffaf124f6c4ab4a8416917f7d8796279dc52b74026059d

declare tmp
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/swiftlint.zip" \
    "https://github.com/realm/SwiftLint/releases/download/${SWIFTLINT_VERSION}/swiftlint_linux_amd64.zip"
echo "$SWIFTLINT_SHA256  $tmp/swiftlint.zip" | sha256sum -c --quiet -
unzip -q "$tmp/swiftlint.zip" swiftlint-static -d "$tmp"
install -m 0755 "$tmp/swiftlint-static" /usr/local/bin/swiftlint
swiftlint version
