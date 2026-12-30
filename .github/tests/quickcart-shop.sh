set -e
cd quickcart-shop; rm -f quickcart.db /tmp/jar
./start.sh > /tmp/shop.log 2>&1 & shop=$!
for _ in $(seq 60); do curl -fs localhost:8000/health && break; sleep 1; done; cat /tmp/shop.log
ask() { curl -s -b /tmp/jar -c /tmp/jar -w ' %{http_code}\n' -H 'Content-Type: application/json' "$@"; }
want() { echo "$out"; echo "$out" | grep -q -- "$1" || { echo "Expected: $1"; exit 1; }; }
address='"address":{"name":"Shreya","phone":"9000000000","street":"12 Practice Road","city":"Bengaluru","pin":"560001"}'
card='"method":"card","details":{"number":"4111111111111111","expiry":"12/30","cvv":"123"}'
pay() { out=$(ask -d "$1" localhost:8000/api/payments); token=$(echo "$out" | sed -n 's/.*"token":"\([^"]*\)".*/\1/p'); paid="\"payment\":\"$token\",\"code\":\"123456\""; }
order() { out=$(ask -d "$1" localhost:8000/api/orders); }
curl -s localhost:8000 | grep 'Notebook: ₹65'; curl -s -H 'Accept: text/html' localhost:8000 | grep -q 'Practice shop'
echo "=== without a login"; out=$(ask localhost:8000/api/orders); want ' 401'; order '{"cart":{"pen":1}}'; want ' 401'; pay "{\"cart\":{\"pen\":1},$card}"; want ' 401'
echo "=== login"; out=$(ask -d '{"username":"shreya","password":"wrong"}' localhost:8000/api/login); want ' 401'; out=$(ask -d '{"username":"Shreya","password":"test"}' localhost:8000/api/login); want ' 200'
echo "=== refused payments"
pay '{"cart":{"pen":1},"method":"card","details":{"number":"4242424242424242","expiry":"12/30","cvv":"123"}}'; want ' 402'
pay '{"cart":{"pen":1},"method":"card","details":{"number":"4000000000000002","expiry":"12/30","cvv":"123"}}'; want 'bank refused'; want ' 402'
pay '{"cart":{"pen":1},"method":"upi","details":{"upi":"fail@practice"}}'; want ' 402'; pay '{"cart":{"pen":1},"method":"upi","details":"x"}'; want ' 402'; pay '{"cart":{"pen":1}}'; want ' 402'
pay "{\"cart\":{},$card}"; want ' 400'; pay "{\"cart\":{\"pen\":-1},$card}"; want ' 400'; pay "{\"cart\":{\"car\":1},$card}"; want ' 400'; pay 'x'; want ' 400'
echo "=== refused orders"
pay '{"cart":{"pen":1},"method":"upi","details":{"upi":"success@practice"}}'; want ' 201'
order "{\"cart\":{\"pen\":1},$address}"; want ' 402'; order "{\"cart\":{\"pen\":1},$address,\"payment\":\"$token\",\"code\":\"111111\"}"; want 'code is wrong'
order "{\"cart\":{\"notebook\":1},$address,$paid}"; want 'does not fit'; order "{\"cart\":{\"pen\":1},$paid}"; want ' 400'; order 'x'; want ' 400'
echo "=== an order, the server counts the total"
pay "{\"cart\":{\"notebook\":1,\"pen\":2},\"amount\":1,$card}"; want '"amount":105'
order "{\"cart\":{\"notebook\":1,\"pen\":2},\"total\":1,$address,$paid}"; want ' 201'; want '"total":105'; want '"number":1001'
want "\"placed_on\":\"$(TZ=Asia/Kolkata date +%F)\""; want "\"delivery_on\":\"$(TZ=Asia/Kolkata date -d '+2 days' +%F)\""
echo "=== the same payment twice makes only one order"
order "{\"cart\":{\"notebook\":1,\"pen\":2},$address,$paid}"; want '"number":1001'; out=$(ask localhost:8000/api/orders); [ "$(echo "$out" | grep -o '"number"' | wc -l)" = 1 ]
echo "=== the order is still there after a restart"
kill $shop; sleep 1; ./start.sh > /tmp/shop.log 2>&1 & shop=$!; sleep 4
out=$(ask localhost:8000/api/orders); want '"number":1001'
echo "=== no card number and no password in the database"
if grep -aq 4111111111111111 quickcart.db; then echo "The card number was saved!"; exit 1; fi
python3 -c "import sqlite3; h=sqlite3.connect('quickcart.db').execute('select password_hash from customers').fetchone()[0]; assert h!='test' and len(h)>50"
out=$(ask -d '{}' localhost:8000/api/logout); want ' 200'; out=$(ask localhost:8000/api/orders); want ' 401'
echo "=== a new customer"
sign() { out=$(ask -d "{\"name\":\"$1\",\"username\":\"$2\",\"password\":\"$3\"}" localhost:8000/api/signup); }
sign Asha 'a b' secret-1; want ' 400'; sign '' asha secret-1; want ' 400'; sign Asha asha abc; want ' 400'; sign Asha Shreya secret-1; want ' 409'
sign Asha asha secret-1; want ' 200'; want '"name":"Asha"'; sign Asha asha secret-1; want ' 409'
out=$(ask localhost:8000/api/orders); want '"orders":\[\]'      # she does not see the orders of Shreya
order "{\"cart\":{\"notebook\":1,\"pen\":2},$address,$paid}"; want 'does not fit'      # and she cannot use the payment of Shreya
if grep -aq secret-1 quickcart.db; then echo "The password was saved!"; exit 1; fi
python3 test-order.py | tee /dev/stderr | grep -q 'Number QC-1002'
kill $shop; echo "The shop works."
