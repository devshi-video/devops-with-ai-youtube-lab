#!/usr/bin/env bash
# The pipeline of the shop: builds a version, starts it with a database for tests, and places an order.
# It does not touch the live shop. Use: ./pipeline.sh 1.4.0
cd "$(dirname "$0")" || exit 1
new=${1:?Which version? For example: ./pipeline.sh 1.4.0}
live=1.3.0                 # this version is live now
database=$new              # the test database starts with the tables of this version
./build.sh "$live" >/dev/null && ./build.sh "$new" || exit 1

rm -rf box/test; mkdir -p box/test; cp -r "box/$database/database" box/test/
sed 's/^name: .*/name: quickcart-11-test/; s/image: quickcart:.*/image: quickcart:'"$new"'/; s/8000:8000/8011:8000/' files/compose.yaml > box/test/compose.yaml
echo "DB_PASSWORD=only-for-tests" > box/test/.env
cd box/test || exit 1
trap 'docker compose down -v >/dev/null 2>&1' EXIT
docker compose up -d --quiet-pull db --wait >/dev/null 2>&1 || exit 1
for file in ../../migrations/*.sql; do [ -e "$file" ] && { docker compose exec -T db psql -q -v ON_ERROR_STOP=1 -U quickcart < "$file" || { echo "PIPELINE RED"; exit 1; }; }; done
docker compose up -d shop >/dev/null 2>&1
for _ in $(seq 30); do curl -fs -o /dev/null localhost:8011/health && break; sleep 1; done
if SHOP=http://localhost:8011 python3 ../../../quickcart-shop/test-order.py; then echo "PIPELINE GREEN"; else docker compose logs --no-log-prefix shop | grep ERROR; echo "PIPELINE RED"; exit 1; fi
