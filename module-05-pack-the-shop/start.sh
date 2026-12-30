#!/usr/bin/env bash
# Puts the files that the team has on GitHub into the folder "shop". Run it again to do the lab again.
cd "$(dirname "$0")" || exit 1
docker rm -f shop >/dev/null 2>&1
rm -rf shop version-3; mkdir shop
cp ../quickcart-shop/*.py ../quickcart-shop/shop.html shop/; rm shop/test-order.py
sed -i.bak 's/^PASSWORD = .*/PASSWORD = os.environ["DB_PASSWORD"]          # a setting, not a part of the code (Module 4)/' shop/settings.py; rm shop/settings.py.bak
echo "DB_PASSWORD=practice-only-123" > shop/env.example
echo "Ready. Everything that the team has on GitHub is now in the folder shop."
