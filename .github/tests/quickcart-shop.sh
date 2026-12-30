set -e
cd quickcart-shop; rm -f quickcart.db /tmp/jar
./start.sh > /tmp/shop.log 2>&1 & 
for _ in $(seq 60); do curl -fs localhost:8000/health && break; sleep 1; done; cat /tmp/shop.log
ask() { curl -s -b /tmp/jar -c /tmp/jar -w ' %{http_code}\n' -H 'Content-Type: application/json' "$@"; }
want() { echo "$out"; echo "$out" | grep -q -- "$1" || { echo "Expected: $1"; exit 1; }; }
address='"address":{"name":"Shreya","phone":"9000000000","street":"12 Practice Road","city":"Bengaluru","pin":"560001"}'
card='"card":{"number":"4111111111111111","expiry":"12/30","cvv":"123"}'
order() { out=$(ask -d "$1" localhost:8000/api/orders); }
curl -s localhost:8000 | grep 'Notebook: ₹65'; curl -s -H 'Accept: text/html' localhost:8000 | grep -q 'Practice shop'
echo "=== without a login"; out=$(ask localhost:8000/api/orders); want ' 401'; order "{\"cart\":{\"pen\":1},$address,$card}"; want ' 401'
echo "=== login"; out=$(ask -d '{"username":"shreya","password":"wrong"}' localhost:8000/api/login); want ' 401'; out=$(ask -d '{"username":"Shreya","password":"test"}' localhost:8000/api/login); want ' 200'
echo "=== refused orders"
order "{\"cart\":{\"pen\":1},$address,\"card\":{\"number\":\"4242424242424242\",\"expiry\":\"12/30\",\"cvv\":\"123\"}}"; want ' 402'
order "{\"cart\":{},$address,$card}"; want ' 400'; order "{\"cart\":{\"pen\":-1},$address,$card}"; want ' 400'; order "{\"cart\":{\"car\":1},$address,$card}"; want ' 400'; order "{\"cart\":{\"pen\":1},$card}"; want ' 400'; order 'x'; want ' 400'
echo "=== an order, the server counts the total"
order "{\"cart\":{\"notebook\":1,\"pen\":2},\"total\":1,$address,$card}"; want ' 201'; want '"total":105'; want '"number":1001'
want "\"placed_on\":\"$(TZ=Asia/Kolkata date +%F)\""; want "\"delivery_on\":\"$(TZ=Asia/Kolkata date -d '+2 days' +%F)\""
echo "=== the order is still there after a restart"
pkill -f 'python3 -B shop.py'; sleep 1; ./start.sh > /tmp/shop.log 2>&1 & sleep 4
out=$(ask localhost:8000/api/orders); want '"number":1001'
echo "=== no card number and no password in the database"
if grep -aq 4111111111111111 quickcart.db; then echo "The card number was saved!"; exit 1; fi
python3 -c "import sqlite3; h=sqlite3.connect('quickcart.db').execute('select password_hash from customers').fetchone()[0]; assert h!='test' and len(h)>50"
out=$(ask -d '{}' localhost:8000/api/logout); want ' 200'; out=$(ask localhost:8000/api/orders); want ' 401'
pkill -f 'python3 -B shop.py'; echo "The shop works."
