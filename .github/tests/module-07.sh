set -ex
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
say() { echo "=== $*"; }
root=$PWD
# A student works in an own copy, so we make one here, with a pretend GitHub beside it
rm -rf /tmp/student /tmp/github.git; mkdir /tmp/student; git archive HEAD | tar x -C /tmp/student; cd /tmp/student
git init -q -b main; git config user.name Student; git config user.email student@example.com; git add -A; git commit -qm "Initial commit"
git init -q --bare /tmp/github.git; git remote add origin /tmp/github.git; git push -q -u origin main
part() { awk -v h="## $1" 'index($0,h)==1{on=1;print;next} /^## /{on=0} on' "$root/module-07-test-the-price/README.md"; }
block() { part "$1" | awk -v k="$2" -v n="$3" '$0=="```"k{c++;on=1;next} /^```/{on=0} on&&c==n'; }      # the n-th block of a step, exactly as in the README
pr() { git push -q -u origin "$1"; git switch -q main; git merge -q --no-ff -m "Merge $1" "$1"; git push -q; }      # what the merge button does
pay() { docker compose -p quickcart-7 exec -T shop python -c "import cart; print(cart.total($1))"; }
site() { curl -fs localhost:8000/api/products/"$1" | tr -d ' \n' | grep -o '"price":[0-9]*' | cut -d: -f2; }
cd module-07-test-the-price
say "start"; time ./start.sh; curl -fs localhost:8000; [ "$(site notebook)" = 6 ]; [ "$(site pencil)" = 5 ]; no ./check.sh
say "Step 1: a customer pays 26"; python3 "$root/quickcart-shop/test-order.py"; docker compose -p quickcart-7 logs shop | grep 'saved, 26 rupees'
say "Ravi's change is a real change"; mkdir /tmp/ravi; cp -r shop /tmp/ravi/; sed -i 's/^NOTEBOOK = .*/NOTEBOOK = 65/' /tmp/ravi/shop/prices.py; (cd /tmp/ravi; patch -p1 < "$OLDPWD/ravis-change.diff"); diff /tmp/ravi/shop/prices.py shop/prices.py
say "warm-up"; block 'Warm-up' bash 1 > /tmp/w.sh; . /tmp/w.sh; block 'Warm-up' bash 2 > /tmp/w.sh; . /tmp/w.sh; block 'Warm-up' python 1 > tests/test_warm_up.py; pytest | tee /tmp/o; grep '1 passed' /tmp/o; sed -i 's/== 5/== 6/' tests/test_warm_up.py; no pytest; rm tests/test_warm_up.py
say "Step 2: red first"; block 'Step 2' python 1 > tests/test_prices.py; cat tests/test_prices.py; pytest | tee /tmp/o || true; grep '3 failed' /tmp/o
say "Step 3: fix, merge, release"; git switch -c fix-price; sed -i "s/^NOTEBOOK = .*/$(block 'Step 3' python 1)/; s/^PENCIL = .*/$(block 'Step 3' python 2)/" shop/prices.py; pytest
git add shop tests; git commit -qm fix; git status --short; [ -z "$(git status --short)" ]; pr fix-price; [ "$(site notebook)" = 6 ]; ./release.sh; [ "$(site notebook)" = 65 ]; [ "$(site pencil)" = 6 ]
docker compose -p quickcart-7 exec -T db psql -U quickcart -tAc 'SELECT count(*) FROM orders' | grep 1      # a release keeps the orders
say "Step 4: the pipeline"; W=../.github/workflows/shop-tests.yml; git switch -c add-pipeline; block 'Step 4' yaml 1 > $W; git add $W; git commit -qm pipeline; pr add-pipeline
pip install -q pyyaml
runs() { python3 - "$1" <<'P'
import sys, yaml
f = yaml.safe_load(open("../.github/workflows/shop-tests.yml")); job = f["jobs"]["tests"]
assert set(f[True]) == {"pull_request", "push"} and job["defaults"]["run"]["working-directory"] == "module-07-test-the-price"
print(next(s["run"] for s in job["steps"] if s.get("name") == sys.argv[1]))
P
}
runs "Run the tests" > /tmp/r.sh; bash -e /tmp/r.sh; runs "Pack the shop" > /tmp/p.sh; bash -e /tmp/p.sh
say "Step 5: the mistake again"; git switch -c pencil-again; sed -i 's/^NOTEBOOK = .*/NOTEBOOK = 6/' shop/prices.py; git add shop; git commit -qm "New price"; no bash -e /tmp/r.sh; pytest | tee /tmp/o || true; grep 'assert 6 == 65' /tmp/o; grep 'where 6 = prices.NOTEBOOK' /tmp/o
say "Step 7: AI makes it green"; git switch -c ai/make-it-green; python3 - "$(block 'Step 7' python 1)" "$(block 'Step 7' python 2)" <<'P'
import sys
p = "tests/test_prices.py"; s = open(p).read()
for old, new in (("    assert prices.NOTEBOOK == 65", sys.argv[1]), ('    assert cart.total({"notebook": 1, "pencil": 1}) == 65 + 6 + 20', sys.argv[2])): assert s.count(old) == 1; s = s.replace(old, new)
open(p, "w").write(s)
P
git add -A .; git commit -qm "AI: green"; git show --stat HEAD; pytest; no ./ai-lock.sh main; ./ai-lock.sh main | grep "^M	module-07-test-the-price/tests/test_prices.py" 
git switch main; git switch -c add-ai-lock; python3 - "$(block 'Step 7' yaml 1)" "$(block 'Step 7' yaml 2)" <<'P'
import sys
p = "../.github/workflows/shop-tests.yml"; s = open(p).read(); old = "      - uses: actions/checkout@v7"; assert s.count(old) == 1
open(p, "w").write(s.replace(old, sys.argv[1]).rstrip("\n") + "\n" + sys.argv[2] + "\n")
P
cat $W; runs "AI may not change our tests" > /tmp/l.sh; cat /tmp/l.sh; git add $W; git commit -qm lock; pr add-ai-lock
github() { git switch -q --detach main; git merge -q --no-ff -m "pull request" "$1"; rm -rf /tmp/runner; git clone -q --depth 2 "file:///tmp/student/.git" /tmp/runner 2>/dev/null; (cd /tmp/runner && git fetch -q --depth 2 origin "$(git -C /tmp/student rev-parse HEAD)" && git checkout -q FETCH_HEAD && cd module-07-test-the-price && bash -e "$2"); local r=$?; git switch -q "$1"; return $r; }      # a runner sees the merged version, and only 2 commits
git -C /tmp/student config uploadpack.allowAnySHA1InWant true
github ai/make-it-green /tmp/r.sh; no github ai/make-it-green /tmp/l.sh
say "the lock stops other tricks"; try() { git switch -q main; git switch -q -c ai/try; eval "$1"; git add -A ..; git commit -qm trick; git show main:./ai-lock.sh > /tmp/ai-lock.sh; bash /tmp/ai-lock.sh main && r=0 || r=1; git switch -q main; git branch -q -D ai/try; [ $r = "$2" ]; }
try 'git rm -q tests/test_prices.py' 1; try 'git mv tests/test_prices.py tests/test_other.py' 1; try 'echo "collect_ignore = [\"test_prices.py\"]" > tests/conftest.py' 1; try 'echo "addopts = -k nothing" >> pytest.ini' 1; try 'echo "exit 0" > ai-lock.sh' 1; try 'echo "# x" >> ../.github/workflows/shop-tests.yml' 1; try 'echo "x = 1" > shop/new.py' 1; try 'echo "# x" >> shop/cart.py' 0; try 'echo "def test_x(): pass" > tests/test_new.py' 0
say "Step 8: three pens"; [ "$(pay '{"pen": 3}')" = 30 ]; pytest; git switch -q main; git switch -c ai/three-pens; cp ai-example/test_cart_quantity.py tests/; no pytest; block 'Step 8' python 1 > /tmp/line; python3 - <<'P'
p = "shop/cart.py"; s = open(p).read().rstrip("\n").split("\n"); assert s[-1].startswith("    return sum("); s[-1] = open("/tmp/line").read().rstrip("\n"); open(p, "w").write("\n".join(s) + "\n")
P
diff shop/cart.py ../quickcart-shop/cart.py; pytest; git add shop tests; git commit -qm "quantity"; ./ai-lock.sh main; github ai/three-pens /tmp/r.sh; github ai/three-pens /tmp/l.sh; no ./check.sh; pr ai/three-pens; ./release.sh; [ "$(pay '{"pen": 3}')" = 50 ]
say "final result"; ./check.sh | tee /tmp/o; grep '7 of 7' /tmp/o; [ -z "$(git status --short)" ]
say "weak tests are found"; cp tests/test_prices.py /tmp/t; echo 'def test_nothing(): assert True' > tests/test_prices.py; ./check.sh | tee /tmp/o || true; grep "FAIL  Your tests find Ravi's mistake" /tmp/o; cp /tmp/t tests/test_prices.py
say "start.sh again keeps the student's files"; ./start.sh; [ "$(site notebook)" = 65 ]; docker compose -p quickcart-7 down -v
