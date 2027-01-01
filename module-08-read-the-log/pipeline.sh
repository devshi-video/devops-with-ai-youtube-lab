#!/usr/bin/env bash
# The pipeline of the shop. GitHub runs it for each pull request, and you can run it on your own computer.
# It writes everything into build.log. At the end, it says only green or red.
cd "$(dirname "$0")" || exit 1
docker info >/dev/null 2>&1 || { echo "Docker is not running. Start it and try again."; exit 1; }
echo "The pipeline is running. This takes two or three minutes ..."
bash pipeline/steps.sh > build.log 2>&1; result=$?
[ "$result" -eq 0 ] && echo "PIPELINE GREEN" >> build.log || echo "Error: Process completed with exit code $result." >> build.log
tail -n 1 build.log; echo "The log has $(wc -l < build.log | tr -d ' ') lines: build.log"
exit "$result"
