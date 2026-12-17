#!/usr/bin/env bash
# install-gate-tools.sh -- install the pinned tools `make format` runs: ktlint (the
# formatter) to /usr/local/bin/ktlint and detekt-cli (the lint) to
# /opt/detekt-cli.jar. Fedora 45 packages neither. Bump a version and its SHA-256
# together: download the new release asset and `sha256sum` it.
set -euo pipefail

readonly KTLINT_VERSION=1.8.0
readonly KTLINT_SHA256=a3fd620207d5c40da6ca789b95e7f823c54e854b7fade7f613e91096a3706d75
readonly DETEKT_VERSION=1.23.8
readonly DETEKT_SHA256=2ce2ff952e150baf28a29cda70a363b0340b3e81a55f43e51ec5edffc3d066c1

declare tmp
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/ktlint" \
    "https://github.com/pinterest/ktlint/releases/download/${KTLINT_VERSION}/ktlint"
echo "$KTLINT_SHA256  $tmp/ktlint" | sha256sum -c --quiet -
install -m 0755 "$tmp/ktlint" /usr/local/bin/ktlint
ktlint --version

curl -fsSL -o "$tmp/detekt-cli.jar" \
    "https://github.com/detekt/detekt/releases/download/v${DETEKT_VERSION}/detekt-cli-${DETEKT_VERSION}-all.jar"
echo "$DETEKT_SHA256  $tmp/detekt-cli.jar" | sha256sum -c --quiet -
install -m 0644 "$tmp/detekt-cli.jar" /opt/detekt-cli.jar
java -jar /opt/detekt-cli.jar --version
