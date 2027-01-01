#!/usr/bin/env bash
# Makes a practice copy of the live shop, with its own servers and a copy of the orders. The live shop stays as it is.
cd "$(dirname "$0")" || exit 1
[ -d live ] || { echo "Run ./start.sh first."; exit 1; }
docker ps -aq --filter name=quickcart-practice | xargs -r docker rm -fv >/dev/null; docker network rm quickcart-practice >/dev/null 2>&1; docker volume rm quickcart-practice-orders >/dev/null 2>&1
rm -rf practice; mkdir practice; cp files/main.tf practice/; cp files/terraform.gitignore practice/.gitignore; cp -r live/.terraform live/.terraform.lock.hcl practice/
sed 's/"live"/"practice"/; s/8000/8001/' live/terraform.tfvars > practice/terraform.tfvars
source ./use-terraform.sh >/dev/null
echo "Building the practice copy."
(cd practice && terraform apply -auto-approve -no-color) >box/practice.log 2>&1 || { tail -20 box/practice.log; exit 1; }
for _ in $(seq 40); do curl -fs -o /dev/null localhost:8001/api/products/notebook && break; sleep 1; done
docker exec quickcart-live-database pg_dump -U quickcart --clean --if-exists quickcart | docker exec -i quickcart-practice-database psql -q -v ON_ERROR_STOP=1 -U quickcart quickcart >/dev/null || exit 1
if [ -n "$CODESPACE_NAME" ]; then echo "The practice shop: https://$CODESPACE_NAME-8001.$GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN"; else echo "The practice shop: http://localhost:8001"; fi
