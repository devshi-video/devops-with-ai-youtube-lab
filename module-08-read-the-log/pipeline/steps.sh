# The steps of the pipeline. Ravi wrote them in a hurry: if one step fails, the next ones still run.
export TAG=test SHOP_PORT=8008 COMPOSE_PROJECT_NAME=quickcart-8-test COMPOSE_PROGRESS=plain DB_PASSWORD=practice-only-123
compose() { docker compose --project-directory test-box "$@"; }
step() { echo; echo "===== $* ====="; }

step "Step 1 of 6: pack the shop"
./pack.sh test-box
compose down -v
docker image rm -f quickcart:test > /dev/null 2>&1      # an old image must not hide a build that failed
compose build --no-cache

step "Step 2 of 6: read the practice customers"
while read -r name; do echo "INFO practice customer: $name"; done < pipeline/practice-customers.txt

step "Step 3 of 6: start an empty database"
compose up -d --quiet-pull db
sleep 8
echo "+ DB_PASSWORD=$DB_PASSWORD docker compose logs db"
compose logs --no-color db

step "Step 4 of 6: check the price of each product, for 1 to 140 pieces"
[ -d .venv ] || python3 -m venv .venv
.venv/bin/pip install -r requirements-test.txt
.venv/bin/python -m pytest -v -p no:cacheprovider --color=no

step "Step 5 of 6: open the shop"
compose up -d shop
python3 pipeline/wait.py http://localhost:8008
compose exec -T db psql -q -U quickcart < shop/new-stock.sql

step "Step 6 of 6: buy a notebook, and look at the highlighter"
SHOP=http://localhost:8008 python3 ../quickcart-shop/test-order.py && curl -fsS http://localhost:8008/api/products/highlighter
result=$?
compose down -v
exit $result
