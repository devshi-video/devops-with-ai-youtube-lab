#!/usr/bin/env bash
# Puts all files of the shop into the folder "box", and packs them into the image quickcart:7. It does not start the shop.
# The four files in "shop" are the ones that we change in this lab. The other files come from the shop of the course.
set -e
cd "$(dirname "$0")"
docker info >/dev/null 2>&1 || { echo "Docker is not running. Start it and try again."; exit 1; }
rm -rf box; mkdir box
cp ../quickcart-shop/{gateway,logs}.py box/
cp -r ../quickcart-shop-postgres/{shop.py,shop.html,database.py,settings.py,requirements.txt,database} box/
cp shop/*.py files/* box/
printf '.env\n__pycache__/\n' > box/.dockerignore
echo "DB_PASSWORD=practice-only-123" > box/.env      # a practice password, only for this lab
docker compose --project-directory box build --quiet
echo "Packed: quickcart:7"
