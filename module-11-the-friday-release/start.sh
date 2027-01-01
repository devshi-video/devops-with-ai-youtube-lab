#!/usr/bin/env bash
# The live shop on Friday afternoon, before the release. Run it again to do the lab again: everything starts new.
cd "$(dirname "$0")" || exit 1
docker info >/dev/null 2>&1 || { echo "Docker is not running. Start it and try again."; exit 1; }
docker compose -p quickcart-11 down -v >/dev/null 2>&1; docker compose -p quickcart-11-test down -v >/dev/null 2>&1; docker image rm -f quickcart:latest quickcart:1.3.0 quickcart:1.4.0 >/dev/null 2>&1
rm -rf box server; mkdir server
echo "Starting the live shop. The first time takes a few minutes."
./build.sh 1.3.0 latest >/dev/null || exit 1
cp files/compose.yaml server/; cp -r box/1.3.0/database server/
echo "DB_PASSWORD=practice-only-123" > server/.env      # a practice password, only for this lab
(cd server && docker compose up -d --quiet-pull) || { echo; echo "This did not work. Is another shop still open? Try: docker rm -f shop quickcart-live-shop   and: docker compose -p quickcart-9 down"; exit 1; }
for _ in $(seq 40); do curl -fs -o /dev/null localhost:8000/api/products/notebook && break; sleep 1; done
echo; ./address.sh
