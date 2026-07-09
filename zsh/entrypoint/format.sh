#!/bin/env bash
cd /root/texExpToPng
if command -v shfmt >/dev/null; then
    shfmt -w -i 4 src/texExpToPng
else
    echo "shfmt not available; skipping"
fi
