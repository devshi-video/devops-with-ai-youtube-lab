#!/usr/bin/env bash
# Brings the files from the folder "shop" to the customers: packs the image and starts the shop with it. The orders stay.
cd "$(dirname "$0")" || exit 1
./pack.sh || exit 1
docker compose --project-directory box up -d --quiet-pull || { echo; echo "This did not work. Is another shop still open? Try: docker rm -f shop   and: docker compose -p quickcart down"; exit 1; }
for _ in $(seq 40); do curl -fs -o /dev/null localhost:8000/api/products/notebook && break; sleep 1; done
echo; ./address.sh
