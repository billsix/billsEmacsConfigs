#!/usr/bin/env bash
# Format the module with gofmt, then run the lint tools and the tests.
#   format.sh          rewrite files in place with gofmt, then lint and test
#   format.sh --check  print gofmt's diff instead of rewriting (the gate), then lint and test
# Every step runs; the script fails if any step failed, including a missing tool.
if [[ -d /root/texExpToPng ]]; then
    cd /root/texExpToPng || exit 1
fi

status=0
case "${1:-}" in
    "") gofmt -w . || status=1 ;;
    --check) ;; # the gofmt -d below is the check
    *)
        echo "usage: format.sh [--check]" >&2
        exit 2
        ;;
esac
# gofmt -l lists files but exits 0, so the check is -d, whose diff exits 1.
gofmt -d . || status=1
go vet ./... || status=1
staticcheck ./... || status=1
revive -config revive.toml -set_exit_status ./... || status=1
exhaustive -defrequire ./... || status=1
go test ./... || status=1
exit "$status"
