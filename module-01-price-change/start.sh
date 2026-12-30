#!/usr/bin/env bash
# Makes the two computers of the story as folders. Run it again to do the lab again.
cd "$(dirname "$0")" || exit 1
. ../tools/get-flask.sh
rm -rf ravi-laptop server; mkdir ravi-laptop server
cp ../quickcart-shop/*.py ../quickcart-shop/shop.html ravi-laptop/; rm ravi-laptop/test-order.py
cp ravi-laptop/* server/; rm server/prices.py          # Sunita copied the files from Ravi's message. One is missing
echo "Ready. Ravi's computer is the folder ravi-laptop, and the real shop is the folder server."
own_computer_note
