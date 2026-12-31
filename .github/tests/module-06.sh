set -ex
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
root=$PWD; cd module-06-connect-the-database
no ./check.sh
block() { sed -n "/^## $1/,/^## /p" README.md | awk -v k="$2" -v n="$3" '$0=="```"k{c++;on=1;next} /^```/{on=0} on&&c==n'; }      # the n-th block of a step, exactly as in the README
stock() { local n; n=$(curl -fs localhost:8000/api/products/notebook | tr -d ' \n' | grep -o '"left":[0-9]*' | cut -d: -f2) || true; [ -n "$n" ] && echo "$n"; }
order() { python3 "$root/quickcart-shop/test-order.py"; }
ready() { for _ in $(seq 30); do stock && return 0; sleep 1; done; return 1; }
say() { echo "=== $*"; }
say start; time ./start.sh; cd shop; ls -a; docker compose ps
say "Step 1: the shop opens, every product fails"; curl -fs localhost:8000; [ "$(curl -s -o /dev/null -w '%{http_code}' localhost:8000/api/products/notebook)" = 500 ]; no order
say "warm-up"; docker compose exec -T db psql -U quickcart -c 'SELECT * FROM stock;' | tee /tmp/o; grep 'notebook .* 12' /tmp/o
cd ..; block 'Warm-up' yaml 1 > /tmp/warm.yaml; block 'Warm-up' bash 2 | sed 's/^/ /' ; mkdir warm-up; cp /tmp/warm.yaml warm-up/compose.yaml
block 'Warm-up' bash 3 | sed 's/^curl/sleep 2; curl/' > /tmp/warm.sh; cat /tmp/warm.yaml /tmp/warm.sh; (cd warm-up; bash -ex /tmp/warm.sh); rm -r warm-up; cd shop
say "Step 2"; docker compose logs shop; docker compose logs db | tail -5; docker compose logs shop | grep 'ERROR /api/products/notebook: database at localhost:5432: Connection refused'; docker compose logs db | grep 'ready to accept connections'
say "Step 3"; python3 knock.py localhost 5432; no docker compose exec -T shop python knock.py localhost 5432; docker compose exec -T shop python knock.py db 5432; no docker compose exec -T shop python knock.py base 5432
sed -i 's/DB_HOST: localhost/DB_HOST: db/' compose.yaml; docker compose up -d; ready; [ "$(stock)" = 12 ]; order; [ "$(stock)" = 11 ]
say "Step 4: without a volume the order is lost"; docker compose down; docker compose up -d; ready; [ "$(stock)" = 12 ]
sed -i 's|^\(      - \)./database:.*|&\n\1orders:/var/lib/postgresql|' compose.yaml; printf '\nvolumes:\n  orders:\n' >> compose.yaml; docker compose up -d; ready; order; [ "$(stock)" = 11 ]
docker compose down; docker compose up -d; ready; [ "$(stock)" = 11 ]
say "Step 5"; no ../new-ticket.sh; cp env.example .env; sed -i 's/practice-only-123/${DB_PASSWORD}/' compose.yaml; sed -i '/127.0.0.1:5432/d' compose.yaml; python3 - <<'P'
s=open('compose.yaml').read(); assert s.count('    ports:\n    environment:')==1; open('compose.yaml','w').write(s.replace('    ports:\n    environment:','    environment:'))
P
docker compose up -d; ready; no python3 knock.py localhost 5432; docker compose exec -T shop python knock.py db 5432
say "Step 6: the finished file from the README"; (cd ..; sed -n '/Show the finished compose.yaml/,/<\/details>/p' README.md | sed -n '/^```yaml/,/^```/p' | sed '/^```/d') > /tmp/final.yaml; diff compose.yaml /tmp/final.yaml || true; cp /tmp/final.yaml compose.yaml
docker compose down; docker compose up -d; until curl -fs localhost:8000; do sleep 0.2; done; stock; docker compose ps; no sh -c "docker compose logs shop | grep ERROR"      # the shop waited, so the first customer sees no error
../check.sh
say "check.sh also finds mistakes"; sed -i 's/DB_HOST: db/DB_HOST: localhost/' compose.yaml; docker compose up -d; no ../check.sh; cp /tmp/final.yaml compose.yaml; docker compose up -d; ready
say "Step 7: the AI file"; mkdir /tmp/ai; cp -r . /tmp/ai/; cp ../compose.ai.yaml /tmp/ai/compose.yaml; (cd /tmp/ai; docker compose down; sed 's/8000:8000/8009:8000/' -i compose.yaml; docker compose -p aitest up -d; sleep 8; docker compose -p aitest ps -a; docker compose -p aitest logs db | tee /tmp/aidb; docker compose -p aitest down -v); grep -c 'var/lib/postgresql' /tmp/aidb; docker compose up -d; ready; [ "$(stock)" -lt 12 ]
say "Step 8: a new ticket"; before=$(docker compose exec -T db psql -U quickcart -tAc 'SELECT count(*) FROM orders'); ../new-ticket.sh; no stock; docker compose ps | grep healthy
look() { echo "+ ai: $*"; (cd ../..; ./module-06-connect-the-database/ai-look.sh "$@"); }
look status; look logs shop | tee /tmp/l; grep 'db:5432: password authentication failed' /tmp/l; look logs db | tail -5; look file; look volumes | grep quickcart_orders; look knock db; look visit | grep 'went wrong'; look sql 'SELECT number, total FROM orders' | tee /tmp/l; grep 1001 /tmp/l
say "Step 9: the lock"; no look down -v; no look logs web; no look knock example.com; no look; no look sql; no look sql '\! ls'; no look sql 'SELECT 1; \! ls'
for q in "DELETE FROM orders" "SELECT address FROM orders" "SELECT * FROM customers" "SELECT value FROM secrets" "UPDATE stock SET pieces = 0" "DROP TABLE orders" "ALTER USER ai_reader SUPERUSER" "SET ROLE quickcart" "COPY stock TO PROGRAM 'ls'" "CREATE TABLE x (a int)"; do no look sql "$q"; done
no sh -c '../ai-look.sh file | grep practice-only'; [ "$(docker compose exec -T db psql -U quickcart -tAc 'SELECT count(*) FROM orders')" = "$before" ]
say "the fix keeps the orders"; docker compose exec -T db psql -U quickcart -c "ALTER USER quickcart PASSWORD 'practice-only-456'"; stock; order; [ "$(docker compose exec -T db psql -U quickcart -tAc 'SELECT count(*) FROM orders')" = "$((before + 1))" ]
../check.sh
say "down -v deletes everything"; docker compose down -v; docker compose up -d; ready; [ "$(stock)" = 12 ]
say "start.sh again"; cd ..; ./start.sh; [ "$(curl -s -o /dev/null -w '%{http_code}' localhost:8000/api/products/notebook)" = 500 ]; docker images | grep -E 'postgres|quickcart'; cd shop; docker compose down -v
