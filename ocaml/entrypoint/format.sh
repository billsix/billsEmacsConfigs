#!/bin/env bash
# Formats the OCaml and dune files in place (ocamlformat, through dune), then
# checks that nothing is left unformatted, builds with every warning an error,
# and runs the inline expect tests. Every step runs; the script fails if any
# step failed.
cd /root/texExpToPng || exit 1
status=0
# dune fmt exits non-zero when it promoted a change, so its own status is not
# the verdict; the check on the next line is.
dune fmt
dune build @fmt || status=1
dune build || status=1
dune runtest || status=1
exit "$status"
