#!/usr/bin/env bash
# Format every Java source with google-java-format.
#   format.sh          rewrite the files in place
#   format.sh --check  list the files that would change and fail (the gate)
# The compiler's lint (-Xlint:all -Werror, Error Prone) runs in `mvn package` at image
# build. A missing formatter fails the script.
if [[ -d /root/texExpToPng ]]; then
    cd /root/texExpToPng || exit 1
fi

declare -a mode_args
case "${1:-}" in
    "") mode_args=(--replace) ;;
    --check) mode_args=(--dry-run --set-exit-if-changed) ;;
    *)
        echo "usage: format.sh [--check]" >&2
        exit 2
        ;;
esac
shopt -s globstar
java -jar /opt/google-java-format.jar "${mode_args[@]}" src/**/*.java
