#!/usr/bin/env bash
# Brings one version to the live shop. Use: ./deploy.sh 1.3.0
cd "$(dirname "$0")/server" || exit 1
new=${1:?Which version? For example: ./deploy.sh 1.3.0}
old=$(sed -n 's/^VERSION=//p' .env)

start() {      # writes the version into .env, and starts it
  sed -i.old "s/^VERSION=.*/VERSION=$1/" .env && rm -f .env.old
  docker compose up -d --no-build --pull never shop >/dev/null 2>&1 || return 1
  for _ in $(seq 30); do curl -fs -o /dev/null localhost:8000/health && return; sleep 1; done; return 1
}

check() {      # can a customer really buy something?
  python3 ../../quickcart-shop/test-order.py
}

grep -q '^VERSION=' .env || { echo "First write VERSION into server/.env and server/compose.yaml (Step 3)."; exit 1; }

# TODO in Step 6: change the database first

if start "$new" && check; then
  echo "RELEASE OK: version $new is live."
  exit 0
fi
# TODO in Step 5: the check is red. What now?
echo "The check is red, and version $new is still live."
exit 1
