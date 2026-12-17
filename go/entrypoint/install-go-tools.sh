#!/usr/bin/env bash
# install-go-tools.sh -- install the pinned Go lint tools `make format` runs into
# /usr/local/bin: staticcheck, revive and exhaustive. Fedora 45 packages none of them.
# Bump a version here to update it.
set -euo pipefail

readonly STATICCHECK_VERSION=2026.2.2
readonly REVIVE_VERSION=v1.17.1
readonly EXHAUSTIVE_VERSION=v0.18.0

export GOBIN=/usr/local/bin
go install "honnef.co/go/tools/cmd/staticcheck@${STATICCHECK_VERSION}"
go install "github.com/mgechev/revive@${REVIVE_VERSION}"
go install "github.com/nishanths/exhaustive/cmd/exhaustive@${EXHAUSTIVE_VERSION}"
staticcheck -version
revive -version
