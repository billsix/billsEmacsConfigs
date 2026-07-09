#!/bin/env bash
cd /root/texExpToPng
if command -v ormolu >/dev/null; then
    ormolu --mode inplace $(find src -name '*.hs')
elif command -v fourmolu >/dev/null; then
    fourmolu --mode inplace $(find src -name '*.hs')
else
    echo "no Haskell formatter available; skipping"
fi
