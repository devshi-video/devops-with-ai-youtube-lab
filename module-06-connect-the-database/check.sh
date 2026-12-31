#!/usr/bin/env bash
# Checks the shop and its database. For the last check, it closes both and starts them again.
cd "$(dirname "$0")/shop" 2>/dev/null || { echo "Run ./start.sh first."; exit 1; }
docker compose ps >/dev/null || { echo "Docker cannot read compose.yaml. Look at the message above. YAML needs exact spaces."; exit 1; }
passed=0; total=0
check() { total=$((total + 1)); if "${@:3}" >/dev/null 2>&1; then echo "PASS  $1"; passed=$((passed + 1)); else echo "FAIL  $1"; echo "      -> $2"; fi; }
in_shop() { docker compose exec -T shop "$@"; }
sql() { docker compose exec -T db psql -X -U quickcart -d quickcart -tAc "$1"; }
product_opens() { for _ in $(seq 10); do curl -fs localhost:8000/api/products/notebook | grep -q '"left"' && return 0; sleep 1; done; return 1; }
right_name() { [ "$(in_shop printenv DB_HOST)" = db ]; }
no_password_in_file() { ! grep -q practice-only compose.yaml && grep -q '^DB_PASSWORD=.' .env; }
not_in_image() { in_shop true && ! in_shop ls .env; }
door_closed() { docker compose ps db --format '{{.Ports}}' | grep -q 5432 && ! docker compose ps db --format '{{.Ports}}' | grep -q -- '->'; }
waits() { docker compose ps db --format '{{.Health}}' | grep -q '^healthy' && docker compose config | grep -q 'condition: service_healthy'; }
orders_stay() {
  before=$(sql 'SELECT count(*) FROM orders') && [ "$before" -gt 0 ] || return 1
  docker compose down && docker compose up -d || return 1
  product_opens && [ "$(sql 'SELECT count(*) FROM orders')" = "$before" ]
}
check "The product pages open" "Read: docker compose logs shop" product_opens
check "The shop looks for its database at the right name" "DB_HOST must be the service name (Step 3)" right_name
check "No password in compose.yaml" "Move it to .env (Step 5)" no_password_in_file
check "No .env file inside the image" "Add .env to .dockerignore, then: docker compose up -d --build" not_in_image
check "The database door is closed to the outside" "Remove the two lines with ports from db (Step 5)" door_closed
check "The shop waits until the database is ready" "Add healthcheck and depends_on (Step 6)" waits
echo "      Closing both boxes and starting them again ..."
check "Your orders are still there after that" "Place an order first, and add the volume (Step 4)" orders_stay
echo; echo "Result: $passed of $total passed."
[ "$passed" -eq "$total" ]
