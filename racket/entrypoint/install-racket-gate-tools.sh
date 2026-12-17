#!/bin/env bash
# Installs the Racket gate's tools, which Fedora does not package: the `fmt`
# package (raco fmt, the formatter) and the `review` package (raco review, the
# linter), installation-wide. The package catalog serves neither by version,
# so each is pinned to a commit of its source repository, and so are fmt's
# dependencies outside the main distribution, pretty-expressive and the
# pretty-expressive-lib it requires (one repository, one commit). Bump a pin by
# replacing its commit (the catalog's current one is the "checksum" at
# https://pkgs.racket-lang.org/pkg/<name>).
set -euo pipefail

# fmt 0.0.3
declare -r FMT_COMMIT=4e1ed68e596e656960b44a8244bb33eb4e65ec64
# pretty-expressive and pretty-expressive-lib 1.2, which fmt requires
declare -r PRETTY_EXPRESSIVE_COMMIT=8cdb90b6a86d30715de309e4fbc86ac72b5f0715
# review 0.2
declare -r REVIEW_COMMIT=8513e3c6646bd649113bdcb4b477cb866868ae18

raco pkg install --batch --auto --scope installation \
    "git+https://github.com/sorawee/pretty-expressive.git?path=pretty-expressive-lib#${PRETTY_EXPRESSIVE_COMMIT}" \
    "git+https://github.com/sorawee/pretty-expressive.git?path=pretty-expressive#${PRETTY_EXPRESSIVE_COMMIT}" \
    "git+https://github.com/sorawee/fmt.git#${FMT_COMMIT}" \
    "git+https://github.com/Bogdanp/racket-review.git#${REVIEW_COMMIT}"
raco fmt --help >/dev/null
raco review --help >/dev/null
