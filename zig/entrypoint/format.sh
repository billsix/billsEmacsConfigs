#!/bin/env bash
# Format the Zig sources with `zig fmt`, then build and run the tests. Every step
# runs; the script fails if any step failed.
cd /root/texExpToPng || exit 1

status=0
zig fmt src build.zig build.zig.zon || status=1
zig build || status=1
zig build test --summary all || status=1
exit $status
