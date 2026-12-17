#!/bin/env bash
cd /root/texExpToPng || exit 1
texExpToPng --exp "$1" --size "$2" --output /output/"$3"
