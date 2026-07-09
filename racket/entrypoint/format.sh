#!/bin/env bash
cd /root/texExpToPng
if raco fmt --help >/dev/null 2>&1; then
    raco fmt -i src/texExpToPng.rkt
else
    echo "raco fmt not installed; syntax-checking instead"
    raco expand src/texExpToPng.rkt >/dev/null
fi
