#!/usr/bin/env bash
# Makes the folder "shop" with the files that Ravi pushed at 6 p.m., and starts the shop and its database.
# Run it again to do the lab again. It deletes the practice orders of this lab.
cd "$(dirname "$0")" || exit 1
docker info >/dev/null 2>&1 || { echo "Docker is not running. Start it and try again."; exit 1; }
[ -f shop/compose.yaml ] && DB_PASSWORD=x docker compose -f shop/compose.yaml down -v >/dev/null 2>&1
docker compose -p quickcart down -v >/dev/null 2>&1
rm -rf shop; mkdir shop
cp ../quickcart-shop/{cart,gateway,invoice,logs,prices,product_page}.py shop/
cp -r ../quickcart-shop-postgres/{shop.py,shop.html,database.py,settings.py,requirements.txt,database} shop/
cp files/* shop/
printf '.env\n.git\n__pycache__/\n' > shop/.dockerignore
echo ".env" > shop/.gitignore
echo "DB_PASSWORD=practice-only-123" > shop/env.example
cd shop || exit 1
echo "Starting the shop and its database. The first time takes a few minutes."
docker compose up -d --build --quiet-pull || { echo; echo "This did not work. Is another shop still open? Try: docker rm -f shop   Then run ./start.sh again."; exit 1; }
for _ in $(seq 40); do docker compose exec -T db pg_isready -q -h localhost -U quickcart && curl -fs -o /dev/null localhost:8000 && break; sleep 1; done
echo; ../address.sh
