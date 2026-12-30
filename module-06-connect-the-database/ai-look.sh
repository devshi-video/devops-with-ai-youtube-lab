#!/usr/bin/env bash
# The only commands that AI may use in Lab 6. Every one of them looks, and none of them changes anything.
cd "$(dirname "$0")/shop" || exit 1
hide() { sed -E 's/((PASSWORD|password)[A-Za-z_]*[:=] *)[^ ]+/\1(hidden)/'; }
case "$1" in
  status)  docker compose ps -a ;;
  logs)    case "$2" in
             shop|db) docker compose logs --no-log-prefix --tail 40 "$2" 2>&1 ;;
             *) echo "Not allowed. You may read the logs of: shop, db"; exit 1 ;;
           esac ;;
  file)    hide < compose.yaml ;;
  volumes) docker volume ls --filter label=com.docker.compose.project=quickcart ;;
  knock)   case "$2" in
             db|localhost) docker compose exec -T shop python knock.py "$2" 5432 ;;
             *) echo "Not allowed. You may knock at: db, localhost"; exit 1 ;;
           esac ;;
  visit)   curl -sS -m 5 http://localhost:8000/api/products/notebook ;;
  sql)     case "$2" in
             ""|*\\*) echo "Not allowed. Give one SQL question, without a backslash."; exit 1 ;;
             *) docker compose exec -T db psql -X -U ai_reader -d quickcart -c "$2" 2>&1 ;;      # this user can only read
           esac ;;
  *)       echo "Not allowed. You may use: status, logs shop, logs db, file, volumes, knock db, knock localhost, visit, sql \"SELECT ...\""; exit 1 ;;
esac
