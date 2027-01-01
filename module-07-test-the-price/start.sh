#!/usr/bin/env bash
# Opens the shop as it is after yesterday's release. It deletes the practice orders of this lab, but not your files.
cd "$(dirname "$0")" || exit 1
docker info >/dev/null 2>&1 || { echo "Docker is not running. Start it and try again."; exit 1; }
docker compose -p quickcart-7 down -v >/dev/null 2>&1
echo "Starting the shop and its database. The first time takes a few minutes."
./release.sh
