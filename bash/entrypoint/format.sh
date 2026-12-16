#!/usr/bin/env bash
# Format the script with shfmt and lint it with ShellCheck.
#   format.sh          rewrite the script in place, then lint
#   format.sh --check  print shfmt's diff instead of rewriting (the gate), then lint
# shfmt reads its options from .editorconfig. Every step runs; the script fails if
# any step failed, including a missing tool.
if [[ -d /root/texExpToPng ]]; then
    cd /root/texExpToPng || exit 1
fi

status=0
case "${1:-}" in
    "") shfmt -w src/texExpToPng || status=1 ;;
    --check) shfmt -d src/texExpToPng || status=1 ;;
    *)
        echo "usage: format.sh [--check]" >&2
        exit 2
        ;;
esac
shellcheck src/texExpToPng || status=1
exit "$status"
