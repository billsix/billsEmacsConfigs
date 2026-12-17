#!/usr/bin/env bash
# install-google-java-format.sh -- install the pinned google-java-format jar, the
# formatter `make format` runs, to /opt/google-java-format.jar. Fedora 45 does not
# package it. 2.0.0 runs on the image's JDK 25; 1.24.0 does not. Bump GJF_VERSION and
# GJF_SHA256 together: download the new all-deps jar and `sha256sum` it.
set -euo pipefail

readonly GJF_VERSION=2.0.0
readonly GJF_SHA256=c78feb48c549fa7114b7ea11db3b456808f7b371ffe84e6643a44dd2f9588639

declare tmp
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/google-java-format.jar" \
    "https://github.com/google/google-java-format/releases/download/v${GJF_VERSION}/google-java-format-${GJF_VERSION}-all-deps.jar"
echo "$GJF_SHA256  $tmp/google-java-format.jar" | sha256sum -c --quiet -
install -m 0644 "$tmp/google-java-format.jar" /opt/google-java-format.jar
java -jar /opt/google-java-format.jar --version
