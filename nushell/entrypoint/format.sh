#!/bin/env bash
# Nushell has no stable formatter, so this gate parse-checks every Nushell file
# (nu-check --debug, which exits 1 on a parse error; without --debug it exits 0
# either way) and runs the `@example ... --result` tests. Every step runs; the
# script fails if any step failed.
cd /root/texExpToPng || exit 1
status=0
for file in src/*.nu tools/*.nu; do
    nu --no-config-file --commands "nu-check --debug '$file'" || status=1
done
nu --no-config-file tools/check-examples.nu src/texExpToPng.nu || status=1
exit "$status"
