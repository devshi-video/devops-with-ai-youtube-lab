#!/usr/bin/env bash
# Opens the shop that the customers see now: yesterday's version, without the highlighter. It deletes the practice orders of this lab.
cd "$(dirname "$0")" || exit 1
docker info >/dev/null 2>&1 || { echo "Docker is not running. Start it and try again."; exit 1; }
docker compose -p quickcart-8 down -v >/dev/null 2>&1
./pack.sh box || exit 1
cp ../quickcart-shop/{prices,product_page}.py box/; sed -i.old 's/^PENCIL = .*/PENCIL = 6/' box/prices.py      # before the highlighter
sed -i.old '/POSTGRES_USER/{n;s/ DB_PASSWORD/ POSTGRES_PASSWORD/;}' box/compose.yaml      # before Ravi's change
echo "Starting the shop and its database. The first time takes a few minutes."
docker compose --project-directory box up -d --build --quiet-pull || { echo; echo "This did not work. Is another shop still open? Try: docker rm -f shop   and: docker compose -p quickcart-7 down"; exit 1; }
for _ in $(seq 40); do curl -fs -o /dev/null localhost:8000/api/products/notebook && break; sleep 1; done
echo; ./address.sh
