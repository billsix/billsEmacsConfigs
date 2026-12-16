#!/usr/bin/env bash
# Format the Scala sources with scalafmt, through scala-cli, pinned by .scalafmt.conf.
#   format.sh          rewrite the files in place
#   format.sh --check  print the diff and fail if a file would change (the gate)
# scala-cli reads .scalafmt.conf from the workspace root, so it formats `.`, not `src`.
# The compiler's -Werror check runs in `scala-cli package` at image build. A missing
# scala-cli fails the script.
if [[ -d /root/texExpToPng ]]; then
    cd /root/texExpToPng || exit 1
fi

case "${1:-}" in
    "") scala-cli fmt . ;;
    --check) scala-cli fmt --check . ;;
    *)
        echo "usage: format.sh [--check]" >&2
        exit 2
        ;;
esac
