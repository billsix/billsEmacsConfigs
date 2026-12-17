#!/bin/env bash
# Installs the Ruby gate's tools, which Fedora does not package (RuboCop,
# Steep) or does not install with ruby (minitest), at the exact versions a
# Gemfile.lock records, into the system gem directory.
#
# Usage: install-ruby-gate-tools.sh <directory holding Gemfile and Gemfile.lock>
set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "usage: $0 <directory holding Gemfile and Gemfile.lock>" >&2
    exit 2
fi
# BUNDLE_FROZEN refuses to install anything the lockfile does not name.
BUNDLE_GEMFILE="$1/Gemfile" BUNDLE_FROZEN=true BUNDLE_PATH__SYSTEM=true bundle install
BUNDLE_GEMFILE="$1/Gemfile" bundle exec rubocop --version
BUNDLE_GEMFILE="$1/Gemfile" bundle exec steep --version
