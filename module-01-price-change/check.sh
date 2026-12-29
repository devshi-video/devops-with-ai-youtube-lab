#!/usr/bin/env bash
# Checks whether the shop on the server works and shows the right price.
cd "$(dirname "$0")/server" || exit 1
result=$(python3 -B -c 'import product_page, cart, invoice; print(product_page.show(), cart.total(2), invoice.bill(2))' 2>&1)
if [ "$result" = "Notebook: ₹65 130 Bill: 2 notebooks = ₹130" ]; then
  echo "PASS  The shop works and the notebook costs ₹65."
else
  echo "FAIL  The shop on the server does not work yet."
  echo "      -> $(echo "$result" | tail -1)"
  exit 1
fi
