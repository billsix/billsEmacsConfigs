#!/bin/env bash
cd /root/texExpToPng
if command -v ocamlformat >/dev/null; then
    dune fmt 2>/dev/null || ocamlformat --inplace src/main.ml
else
    echo "ocamlformat not available; type-checking instead"
    dune build @check
fi
