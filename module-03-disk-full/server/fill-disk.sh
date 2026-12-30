#!/bin/bash
# Puts the shop's files on the small disk and fills it, as on the day of the ticket.
set -e
cd /srv/quickcart
mkdir -p data logs pictures backups
printf 'SHOP_NAME=QuickCart\nDEBUG=on\n' > settings.conf
python3 /opt/quickcart/old-orders.py > /opt/quickcart/orders.sha256
for p in notebook pen eraser; do head -c 2M /dev/urandom > pictures/$p.jpg; done
head -c 5M /dev/urandom > backups/orders-2026-12-27.tar.gz
printf '2026-12-25 18:02:11 INFO debug turned on by ravi to study a slow page\n2026-12-28 23:58:40 INFO order saved\n2026-12-29 09:12:03 ERROR could not save order: No space left on device\n2026-12-29 09:12:41 ERROR could not save order: No space left on device\n' > logs/app.log
line="2026-12-26 10:15:00 DEBUG page=/notebook step=1 $(printf 'x%.0s' $(seq 400))"
yes "$line" 2>/dev/null | head -c 100M > logs/debug.log 2>/dev/null || true      # stops when the disk is full
sha256sum backups/* pictures/* > /opt/quickcart/files.sha256
chown -R quickcart:quickcart /srv/quickcart
