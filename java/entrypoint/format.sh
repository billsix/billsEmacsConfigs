#!/bin/env bash
cd /root/texExpToPng
find src -name '*.java' -print0 | xargs -0 -r java -jar /opt/google-java-format.jar --replace
