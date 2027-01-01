#!/usr/bin/env bash
# Builds the live shop with Terraform. Run it again to do the lab again: everything starts new.
cd "$(dirname "$0")" || exit 1
docker info >/dev/null 2>&1 || { echo "Docker is not running. Start it and try again."; exit 1; }
docker ps -aq --filter name=quickcart-live --filter name=quickcart-practice --filter name=quickcart-look | xargs -r docker rm -fv >/dev/null
docker network rm quickcart-live quickcart-practice quickcart-look >/dev/null 2>&1; docker volume rm quickcart-live-orders quickcart-practice-orders >/dev/null 2>&1
rm -rf box live practice; mkdir box live
cp ../quickcart-shop/{cart,gateway,invoice,logs}.py box/
cp -r ../quickcart-shop-postgres/{shop.py,shop.html,database.py,settings.py,requirements.txt,database} box/
cp ../quickcart-shop-postgres/from-module-9/*.py files/*Dockerfile box/; cp ../quickcart-shop-postgres/from-module-9/*.sql box/database/
echo "Building the shop. The first time takes a few minutes."
docker build -q -t quickcart:10 box >/dev/null && docker build -q -t quickcart-database:10 -f box/database.Dockerfile box >/dev/null || exit 1
cp files/main.tf live/; cp files/terraform.gitignore live/.gitignore
printf 'place       = "live"\nport        = 8000\ndb_password = "practice-only-123"\n' > live/terraform.tfvars      # a practice password, only for this lab
source ./use-terraform.sh >/dev/null
cd live || exit 1
terraform init -no-color >../box/init.log 2>&1 && terraform apply -auto-approve -no-color >../box/apply.log 2>&1 || { tail -20 ../box/init.log ../box/apply.log; echo "This did not work. Is another shop still open? Try: docker rm -f shop   and: docker compose -p quickcart-9 down"; exit 1; }
for _ in $(seq 40); do curl -fs -o /dev/null localhost:8000/api/products/notebook && break; sleep 1; done
echo; ../address.sh
