#!/usr/bin/env bash
# Checks whether the shop on the server works, and shows the right price in all three places.
cd "$(dirname "$0")/server" 2>/dev/null || { echo "Run ./start.sh first."; exit 1; }
result=$(python3 -B -c 'import product_page, cart, invoice; two = {"notebook": 2}; print(product_page.PRODUCTS[0]["price"], cart.total(two), invoice.lines(two)[0]["price"])' 2>&1)
if [ "$result" = "65 150 65" ]; then
  echo "PASS  The shop works, and the notebook costs ₹65 on the page, in the cart and on the invoice."
else
  echo "FAIL  The shop on the server does not work yet."
  echo "      -> $(echo "$result" | tail -1)"
  exit 1
fi
