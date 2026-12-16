#!/bin/env bash
# Formats the shell files in place (shfmt; its settings are in .editorconfig),
# then checks that they are formatted, parse-checks the zsh program (zsh -n;
# ShellCheck does not read zsh), lints the bash test files (shellcheck) and
# runs them (bats). Every step runs; the script fails if any step failed.
cd /root/texExpToPng || exit 1
declare -a zsh_files=(src/texExpToPng)
declare -a bash_files=(test/*.bats)
status=0
shfmt -w "${zsh_files[@]}" "${bash_files[@]}" || status=1
shfmt -d "${zsh_files[@]}" "${bash_files[@]}" || status=1
for file in "${zsh_files[@]}"; do
    zsh -n "$file" || status=1
done
shellcheck "${bash_files[@]}" || status=1
bats test/ || status=1
exit "$status"
