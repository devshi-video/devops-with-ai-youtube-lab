set -ex
cd module-01-price-change
! ./check.sh
cp ravi-laptop/prices.py server/
./check.sh
