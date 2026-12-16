#!/bin/env bash
# Format the Swift code with swift-format (.swift-format), lint it with swift-format
# and SwiftLint (.swiftlint.yml), then build it with warnings as errors. Every step
# runs; the script fails if any step failed, and fails when a tool is missing.
cd /root/texExpToPng || exit 1

status=0
swift format --in-place --recursive Sources Package.swift || status=1
swift format lint --strict --recursive Sources Package.swift || status=1
swiftlint lint --strict --quiet || status=1
swift build || status=1
exit $status
