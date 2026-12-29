set -ex
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
cd module-01-price-change
no ./check.sh
cp ravi-laptop/prices.py server/
./check.sh
