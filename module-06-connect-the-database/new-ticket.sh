#!/usr/bin/env bash
# A new ticket: Sunita changed the database password in .env, and started the shop again.
cd "$(dirname "$0")/shop" 2>/dev/null || { echo "Run ./start.sh first."; exit 1; }
grep -q '^DB_PASSWORD=' .env 2>/dev/null && ! grep -q practice-only compose.yaml || { echo "Finish Step 5 first: the password must be in the file .env, and not in compose.yaml."; exit 1; }
echo "DB_PASSWORD=practice-only-456" > .env
docker compose up -d || exit 1
sleep 2
echo
echo 'New ticket from Sunita: "I changed the database password in .env, as we learned in Module 4. Now every product shows an error again."'
