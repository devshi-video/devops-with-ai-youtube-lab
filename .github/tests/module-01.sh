set -ex
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
cd module-01-price-change
rm -rf ravi-laptop server; no ./check.sh
./start.sh; [ ! -f .venv/bin/activate ] || . .venv/bin/activate
cd ravi-laptop; python3 shop.py & sleep 3; curl -fs localhost:8000 | grep 'Notebook: ₹65'; kill $!; wait || true
cd ../server; no python3 shop.py; python3 shop.py 2>&1 | tail -1 | grep "No module named 'prices'"; cd ..
no ./check.sh
cp ravi-laptop/prices.py server/
./check.sh
cd server; python3 shop.py & shop=$!; sleep 3; python3 ../../quickcart-shop/test-order.py; kill $shop; wait || true
cd ..; ./start.sh; no ./check.sh
