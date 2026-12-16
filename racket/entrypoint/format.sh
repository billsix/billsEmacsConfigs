#!/bin/env bash
# Formats the Racket source in place (raco fmt), then checks that it is
# formatted, lints it (raco review), compiles it with the type checker
# (raco make) and runs its test submodules (raco test). Every step runs; the
# script fails if any step failed.
cd /root/texExpToPng || exit 1
declare -r WIDTH=102
declare -a sources=(src/texExpToPng.rkt)
status=0
raco fmt -i --width "$WIDTH" "${sources[@]}" || status=1
# raco fmt has no check mode: format to stdout and compare.
for source in "${sources[@]}"; do
    raco fmt --width "$WIDTH" "$source" | diff -u "$source" - || status=1
done
raco review "${sources[@]}" || status=1
raco make "${sources[@]}" || status=1
raco test "${sources[@]}" || status=1
exit "$status"
