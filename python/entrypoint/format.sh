#!/bin/env bash
source /venv/bin/activate
cd /root/texExpToPng
ruff check --fix src
ruff format --line-length=80 src
