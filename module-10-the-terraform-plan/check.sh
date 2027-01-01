#!/usr/bin/env bash
# Looks at the live servers and at your file. It changes nothing.
cd "$(dirname "$0")/live" 2>/dev/null || { echo "Run ./start.sh first."; exit 1; }
source ../use-terraform.sh >/dev/null
passed=0; total=0
check() { total=$((total + 1)); if "${@:3}" >/dev/null 2>&1; then echo "PASS  $1"; passed=$((passed + 1)); else echo "FAIL  $1"; echo "      -> $2"; fi; }
orders() { [ "$(docker exec quickcart-live-database psql -U quickcart -Atc 'SELECT count(*) FROM orders')" -ge 1 ]; }
backup() { grep -A1 '^COPY public.orders ' orders-backup.sql | tail -1 | grep -qv '^\\\.'; }
disk() { docker inspect quickcart-live-database --format '{{range .Mounts}}{{.Name}} {{end}}' | grep -qw quickcart-live-orders; }
named() { [ "$(docker exec quickcart-live-database hostname)" = quickcart-database ]; }
protected() { grep -Eq '^[^#]*prevent_destroy *= *true' main.tf; }
restart() { [ "$(docker inspect quickcart-live-shop --format '{{.HostConfig.RestartPolicy.Name}}')" = unless-stopped ]; }
renamed() { terraform state list | grep -q '^docker_volume.order_disk$'; }
same() { terraform plan -no-color -detailed-exitcode; }
check "The orders of our customers are still there" "Buy something, or restore the backup (Step 4)" orders
check "There is a backup with the orders in it" "Make orders-backup.sql (Step 4)" backup
check "The orders have their own disk" "Add the docker_volume to live/main.tf, and apply it (Step 4)" disk
check "The server of the database has its new name" "Change the hostname, and apply it (Step 5)" named
check "Terraform may not delete the disk" "Set prevent_destroy (Step 4)" protected
check "The change by hand is corrected" "Run terraform apply (Step 6)" restart
check "The disk has its new name in Terraform, without being deleted" "Use a moved block (Step 9)" renamed
check "The file and the servers are the same" "Run terraform plan, and read what is different" same
echo; echo "Result: $passed of $total passed."
[ "$passed" -eq "$total" ]
