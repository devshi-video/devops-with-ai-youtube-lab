#!/bin/bash
# Checks the practice server. It places one test order and changes nothing else.
cd /srv/quickcart || exit 1
passed=0; total=0
check() { total=$((total + 1)); if "${@:3}" >/dev/null 2>&1; then echo "PASS  $1"; passed=$((passed + 1)); else echo "FAIL  $1"; echo "      -> $2"; fi; }
free_space() { [ "$(df --output=pcent . | tail -1 | tr -dc 0-9)" -lt 50 ]; }
orders_work() { curl -fsS -X POST localhost:8000/order; }
debug_off() { grep -qx 'DEBUG=off' settings.conf && ! sudo lsof -u quickcart 2>/dev/null | grep -q 'debug.log'; }
orders_safe() { head -121 data/orders.csv | sha256sum | cmp - /opt/quickcart/orders.sha256; }
files_safe() { sha256sum --quiet -c /opt/quickcart/files.sha256; }
check "The disk has free space" "Look at df -h. Is debug.log still big, or deleted but still open?" free_space
check "Customers can place an order" "Try: curl -X POST localhost:8000/order" orders_work
check "Debug logging is off" "Set DEBUG=off in settings.conf, then restart the shop" debug_off
check "Old orders are safe" "data/orders.csv was changed. Type exit, then run ./start.sh to begin again" orders_safe
check "Pictures and backups are safe" "A needed file is missing. Type exit, then run ./start.sh to begin again" files_safe
echo; echo "Result: $passed of $total passed."
[ "$passed" -eq "$total" ]
