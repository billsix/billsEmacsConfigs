#!/bin/env bash
# Installs ocamlformat, at the version an .ocamlformat file names, into an opam
# switch over the system OCaml compiler, and links it into /usr/local/bin.
# Fedora packages no ocamlformat. The pin lives in .ocamlformat (its `version =`
# line), so the formatter installed and the formatter the project asks for can
# never differ.
#
# Usage: install-ocamlformat.sh <path to .ocamlformat>
set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "usage: $0 <path to .ocamlformat>" >&2
    exit 2
fi
declare version
version="$(sed -n 's/^version *= *//p' "$1")"
if [[ -z "$version" ]]; then
    echo "$1 has no 'version =' line" >&2
    exit 1
fi

opam init --disable-sandboxing --bare -y
opam switch create default ocaml-system -y
opam install -y --switch=default "ocamlformat.$version"
ln -sf /root/.opam/default/bin/ocamlformat /usr/local/bin/ocamlformat
ocamlformat --version
