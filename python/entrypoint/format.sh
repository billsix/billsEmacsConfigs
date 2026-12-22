#!/bin/env bash
source /venv/bin/activate
cd /root/texExpToPng
# Runs both steps and fails if either did.
status=0
ruff check --fix src || status=1
ruff format --line-length=80 src || status=1
exit $status
