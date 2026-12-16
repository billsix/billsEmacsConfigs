#!/bin/env bash
# Format the C# code with `dotnet format` (style rules in .editorconfig), then build
# it; the project treats warnings, analyzer and style findings included, as errors.
# Every step runs; the script fails if any step failed.
cd /root/texExpToPng || exit 1

status=0
dotnet format --no-restore || status=1
dotnet build --no-restore || status=1
exit $status
