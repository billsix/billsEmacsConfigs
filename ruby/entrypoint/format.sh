#!/bin/env bash
cd /root/texExpToPng
if command -v rubocop >/dev/null; then
    rubocop -A src/texExpToPng.rb
else
    ruby -c src/texExpToPng.rb
fi
