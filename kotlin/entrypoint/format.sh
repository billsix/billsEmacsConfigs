#!/usr/bin/env bash
# Format the Kotlin sources and build scripts with ktlint (width from .editorconfig),
# then lint the sources with detekt's default rules.
#   format.sh          rewrite the files in place, then lint
#   format.sh --check  list each ktlint violation instead of rewriting (the gate), then lint
# detekt runs without type resolution: detekt 1.23.8 is built against Kotlin 2.0.21 and
# the build uses 2.2.20, so the rules that need types (NoNameShadowing) do not run. The
# compiler's warnings-as-errors check runs in the gradle build at image build. Every
# step runs; the script fails if any step failed, including a missing tool.
if [[ -d /root/texExpToPng ]]; then
    cd /root/texExpToPng || exit 1
fi

status=0
case "${1:-}" in
    "") ktlint --format 'src/**/*.kt' '*.kts' || status=1 ;;
    --check) ktlint 'src/**/*.kt' '*.kts' || status=1 ;;
    *)
        echo "usage: format.sh [--check]" >&2
        exit 2
        ;;
esac
java -jar /opt/detekt-cli.jar --input src --build-upon-default-config || status=1
exit "$status"
