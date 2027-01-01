#!/usr/bin/env bash
# Starts the shop, the practice cloud and the page with the bill. Run it again to do the lab again: everything starts new.
cd "$(dirname "$0")" || exit 1
docker info >/dev/null 2>&1 || { echo "Docker is not running. Start it and try again."; exit 1; }
docker compose -p quickcart-9 down -v >/dev/null 2>&1
rm -rf box; mkdir box
cp ../quickcart-shop/{cart,gateway,invoice,logs}.py box/
cp -r ../quickcart-shop-postgres/{shop.py,shop.html,database.py,settings.py,requirements.txt,database} box/
cp ../quickcart-shop-postgres/from-module-9/*.py files/* box/; cp ../quickcart-shop-postgres/from-module-9/*.sql box/database/
printf '.env\n__pycache__/\n' > box/.dockerignore
echo "DB_PASSWORD=practice-only-123" > box/.env      # a practice password, only for this lab
echo "Starting the shop and the practice cloud. The first time takes a few minutes."
docker compose --project-directory box up -d --build --quiet-pull || { echo; echo "This did not work. Is another shop still open? Try: docker rm -f shop   and: docker compose -p quickcart-8 down"; exit 1; }
for _ in $(seq 60); do docker compose -p quickcart-9 exec -T cloud python -c 'import urllib.request as u; u.urlopen("http://localhost:5000/moto-api/")' >/dev/null 2>&1 && break; sleep 1; done
docker compose -p quickcart-9 exec -T cloud python /lab/cloud/make-cloud.py || exit 1
for _ in $(seq 40); do curl -fs -o /dev/null localhost:8000/api/products/notebook && curl -fs -o /dev/null localhost:8001 && break; sleep 1; done
echo; ./address.sh
if [ -n "$CODESPACE_NAME" ]; then echo "The bill: https://$CODESPACE_NAME-8001.$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN"; else echo "The bill: http://localhost:8001"; fi
