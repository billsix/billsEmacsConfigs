#!/bin/env bash
cd /root/texExpToPng
if command -v swift-format >/dev/null; then
    swift-format --in-place --recursive Sources
else
    echo "swift-format not available; skipping"
fi
