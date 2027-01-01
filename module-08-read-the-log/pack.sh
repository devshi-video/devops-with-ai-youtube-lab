#!/usr/bin/env bash
# Puts all files of the shop into one folder. Use: ./pack.sh box
set -e
cd "$(dirname "$0")"; to=${1:-box}
rm -rf "$to"; mkdir "$to"
cp ../quickcart-shop/{gateway,logs}.py "$to/"
cp -r ../quickcart-shop-postgres/{shop.py,shop.html,database.py,settings.py,database} "$to/"
cp shop/*.py files/* "$to/"
printf '.env\n__pycache__/\n' > "$to/.dockerignore"
echo "DB_PASSWORD=practice-only-123" > "$to/.env"      # a practice password, only for this lab
