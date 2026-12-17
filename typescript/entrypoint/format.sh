#!/bin/env bash
# Format the TypeScript code with prettier, then type-check it with tsc and lint it
# with ESLint + typescript-eslint. Every step runs; the script fails if any step
# failed, and fails when a tool is missing.
cd /root/texExpToPng || exit 1

status=0
npx --no-install prettier --write src eslint.config.js || status=1
npx --no-install tsc --noEmit || status=1
npx --no-install eslint src || status=1
exit $status
