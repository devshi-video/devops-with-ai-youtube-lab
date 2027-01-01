#!/usr/bin/env bash
# Looks at the live shop and at your files. It changes nothing.
cd "$(dirname "$0")" || exit 1
[ -d server ] || { echo "Run ./start.sh first."; exit 1; }
passed=0; total=0
check() { total=$((total + 1)); if "${@:3}" >/dev/null 2>&1; then echo "PASS  $1"; passed=$((passed + 1)); else echo "FAIL  $1"; echo "      -> $2"; fi; }
ask() { docker compose -p quickcart-11 exec -T db psql -U quickcart -Atc "$1"; }
version() { grep -q 'image: quickcart:${VERSION}' server/compose.yaml && [ "$(docker inspect quickcart-11-shop-1 --format '{{.Config.Image}}')" = quickcart:1.4.0 ] && curl -fs localhost:8000/health; }
note() { [ "$(ask "SELECT count(*) FROM orders WHERE gift_note <> ''")" -ge 1 ]; }
old() { [ "$(ask "SELECT count(*) FROM orders WHERE number = 1001")" = 1 ]; }
back() { sed 's/#.*//' deploy.sh | grep -q 'start "\$old"'; }
first() { a=$(sed 's/#.*//' deploy.sh | grep -n 'migrations/\*.sql' | head -1 | cut -d: -f1); b=$(grep -n 'if start "\$new"' deploy.sh | cut -d: -f1); [ -n "$a" ] && [ "$a" -lt "$b" ]; }
repeat() { grep -qi 'ADD COLUMN IF NOT EXISTS gift_note' migrations/*.sql; }
real() { grep -q '^database=\$live' pipeline.sh; }
pipeline() { python3 check-pipeline.py ../.github/workflows/release.yml; }
check "Version 1.4.0 is live, and it has a version number" "Write \${VERSION} into server/compose.yaml (Step 3), and release 1.4.0 (Step 6)" version
check "A customer bought something with a gift note" "Buy a present in the browser, and write a gift note (Step 6)" note
check "The old orders are still there" "Run ./start.sh, buy something, and do the lab again" old
check "A red release goes back by itself" "Finish the TODO in deploy.sh (Step 5)" back
check "The database changes before the shop" "Finish the TODO in deploy.sh (Step 6)" first
check "The change of the database can run two times" "Use IF NOT EXISTS in migrations/001-gift-note.sql (Step 6)" repeat
check "The pipeline tests with the old database" "Change one line in pipeline.sh (Step 7)" real
if [ -f ../.github/workflows/release.yml ]; then check "The release pipeline has no permanent keys, and waits for a person" "Compare it with files/release.yml (Step 10)" pipeline; else echo "SKIP  The release pipeline on GitHub. This is only for your own copy (Step 10)"; fi
echo; echo "Result: $passed of $total passed."
[ "$passed" -eq "$total" ]
