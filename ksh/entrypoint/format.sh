#!/bin/env bash
# Format the shell scripts with shfmt (options in .editorconfig), then lint them with
# ShellCheck (optional checks in .shellcheckrc). Every step runs; the script fails if
# any step failed, and fails when a tool is missing.
cd /root/texExpToPng || exit 1

declare -a scripts=(
    src/texExpToPng
    entrypoint/entrypoint.sh
    entrypoint/format.sh
    entrypoint/shell.sh
    entrypoint/install-shfmt.sh
)

status=0
# `shfmt -w` replaces a file by renaming a new one over it, which fails on a script
# bind-mounted as a single file; writing the formatted text through the existing file
# keeps the mount.
declare formatted
formatted="$(mktemp)"
for script in "${scripts[@]}"; do
    if shfmt "$script" >"$formatted"; then
        cmp -s "$formatted" "$script" || cat "$formatted" >"$script"
    else
        status=1
    fi
done
rm -f "$formatted"
shellcheck "${scripts[@]}" || status=1
exit $status
