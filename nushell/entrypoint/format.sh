#!/bin/env bash
cd /root/texExpToPng
# Nushell has no standard formatter; parse-check the script instead.
if command -v nu >/dev/null; then
    nu --commands $'nu-check src/texExpToPng.nu | if $in { print "syntax OK" } else { print "syntax errors" }'
fi
