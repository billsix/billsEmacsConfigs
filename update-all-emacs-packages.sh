#!/usr/bin/env bash
#
# update-all-emacs-packages.sh -- refresh the vendored Emacs packages for every
# language directory, by running `make image && make update-emacs-packages` in each.
#
# Iterates the immediate subdirectories (the `*/` glob already excludes `.` and the
# hidden `.git`), skips any dir without a Makefile (e.g. tasks/), and runs EVERY
# language dir -- it does NOT stop at the first failure -- but exits non-zero if any
# dir failed, so the whole run is one honest pass/fail (per the fleet multi-step-gate
# convention). Each dir's update-emacs-packages needs network access.
#
# Run from anywhere; it cd's to its own directory first.
set -uo pipefail

cd "$(dirname "$0")"

status=0
ran=()
failed=()
skipped=()

for d in */; do
  d="${d%/}"
  [ "$d" = ".git" ] && continue
  if [ ! -f "$d/Makefile" ]; then
    skipped+=("$d")
    continue
  fi
  echo "==================== $d: make image && make update-emacs-packages ===================="
  if ( cd "$d" && make image && make update-emacs-packages ); then
    ran+=("$d")
  else
    echo "!! FAILED: $d"
    failed+=("$d")
    status=1
  fi
done

echo
echo "==================== summary ===================="
echo "updated : ${ran[*]:-(none)}"
echo "skipped : ${skipped[*]:-(none)} (no Makefile)"
echo "failed  : ${failed[*]:-(none)}"
exit $status
