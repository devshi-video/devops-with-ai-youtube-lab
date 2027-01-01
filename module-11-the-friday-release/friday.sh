#!/usr/bin/env bash
# Friday, 5:45 p.m.: Ravi releases version 1.4.0, as the team always did it.
cd "$(dirname "$0")" || exit 1
[ -d server ] || { echo "Run ./start.sh first."; exit 1; }
echo "5:45 p.m.  Ravi starts the pipeline for version 1.4.0, with gift notes."
./pipeline.sh 1.4.0 || exit 1
echo "5:52 p.m.  Green! Ravi releases it."
old=$(docker image inspect -f '{{.Id}}' quickcart:latest)
docker tag quickcart:1.4.0 quickcart:latest
(cd server && docker compose up -d shop) >/dev/null 2>&1
docker image rm quickcart:1.3.0 quickcart:1.4.0 "$old" >/dev/null 2>&1      # the server keeps only "latest", because its disk was full once
for _ in $(seq 30); do curl -fs -o /dev/null localhost:8000/health && break; sleep 1; done
echo "5:55 p.m.  The store opens. Ravi goes home."
