#!/usr/bin/env bash
# Brings the new version to the customers, but only if the pipeline was green. The orders stay.
cd "$(dirname "$0")" || exit 1
tail -n 1 build.log 2>/dev/null | grep -q '^PIPELINE GREEN' || { echo "The pipeline is not green. Nothing was released. Run ./pipeline.sh first."; exit 1; }
./pack.sh box && docker compose --project-directory box up -d --build --quiet-pull || exit 1
docker compose --project-directory box exec -T db psql -q -U quickcart < shop/new-stock.sql || exit 1
for _ in $(seq 40); do curl -fs -o /dev/null localhost:8000/api/products/highlighter && break; sleep 1; done
echo; ./address.sh
