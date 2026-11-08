#!/usr/bin/env bash
#
# codemod.sh -- stop every language folder's image from installing Emacs packages.
# Per folder: delete the install-melpa-packages.el COPY and the `emacs --batch` line
# from the Dockerfile, and add the run-time compile after (package-initialize) in
# init.el. Idempotent: a second run changes nothing. Run from anywhere.
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
cd "$root"

status=0
for d in */; do
  d="${d%/}"
  df="$d/Dockerfile"
  init="$d/entrypoint/dotfiles/.emacs.d/init.el"
  [ -f "$df" ] && [ -f "$init" ] || continue
  sed -i \
    -e '\|^COPY entrypoint/dotfiles/.emacs.d/install-melpa-packages.el /root/.emacs.d/install-melpa-packages.el$|d' \
    -e '\|^ *emacs --batch --load /root/.emacs.d/install-melpa-packages.el && \\$|d' \
    "$df" || status=1
  if ! grep -q '^(byte-recompile-directory package-user-dir 0)$' "$init"; then
    sed -i '0,/^(package-initialize)$/s//(package-initialize)\n(byte-recompile-directory package-user-dir 0)/' "$init" || status=1
  fi
  echo "$d: $(grep -c 'emacs --batch' "$df") batch left, $(grep -c byte-recompile "$init") recompile"
done
exit $status
