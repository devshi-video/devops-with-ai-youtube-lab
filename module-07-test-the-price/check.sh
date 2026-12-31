#!/usr/bin/env bash
# Checks the shop, your tests and your pipeline. It changes nothing.
cd "$(dirname "$0")" || exit 1
[ -d .venv ] && . .venv/bin/activate
python3 -m pytest --version >/dev/null 2>&1 || { echo "pytest is missing. Do the warm-up first."; exit 1; }
passed=0; total=0
check() { total=$((total + 1)); if "${@:3}" >/dev/null 2>&1; then echo "PASS  $1"; passed=$((passed + 1)); else echo "FAIL  $1"; echo "      -> $2"; fi; }
price() { curl -fs localhost:8000/api/products/"$1" | tr -d ' \n' | grep -q "\"price\":$2[,}]"; }
green() { python3 -m pytest -q -p no:cacheprovider; }
finds() {      # puts a mistake into a copy. Your tests must turn red there
  green || return 1
  copy=$(mktemp -d); cp -r shop tests pytest.ini "$copy"; sed -i.old "$2" "$copy/shop/$1"
  cmp -s "$copy/shop/$1" "shop/$1" && { rm -rf "$copy"; return 1; }
  (cd "$copy" && green); result=$?; rm -rf "$copy"; [ "$result" -eq 1 ]
}
three_pens() { [ "$(docker compose -p quickcart-7 exec -T shop python -c 'import cart; print(cart.total({"pen": 3}))')" = 50 ]; }
pipeline() { grep -q 'pull_request' ../.github/workflows/shop-tests.yml && grep -q 'pytest' ../.github/workflows/shop-tests.yml; }
check "Customers pay 65 for the notebook" "Correct shop/prices.py, and run ./release.sh (Step 3)" price notebook 65
check "Customers pay 6 for the pencil" "This was Meera's wish. Correct shop/prices.py, and run ./release.sh (Step 3)" price pencil 6
check "All your tests are green" "Run: pytest" green
check "Your tests find Ravi's mistake" "Test the price of the notebook (Step 2)" finds prices.py 's/^NOTEBOOK = .*/NOTEBOOK = 6/'
check "Customers pay for all three pens" "Correct shop/cart.py, and run ./release.sh (Step 8)" three_pens
check "Your tests find a cart that forgets the quantity" "Test a cart with 3 pens (Step 8)" finds cart.py 's/^    return sum(.*/    return sum(getattr(prices, item.upper()) for item in cart) + prices.DELIVERY/'
check "The pipeline runs the tests for each pull request" "Write .github/workflows/shop-tests.yml (Step 4)" pipeline
repo=$(git remote get-url origin 2>/dev/null | sed -E 's#^.*github\.com[:/]##; s#\.git$##')
rules=""; [ -n "$repo" ] && rules=$(curl -fsS -m 10 "https://api.github.com/repos/$repo/rules/branches/main" 2>/dev/null)
if [ -z "$rules" ] || [ "$repo" = devshi-video/devops-with-ai-youtube-lab ]; then echo "SKIP  main is protected (this works only in your own public copy on GitHub)"
else check "main is protected" "Make the ruleset (Step 6)" grep -q 'required_status_checks' <<< "$rules"; fi
echo; echo "Result: $passed of $total passed."
[ "$passed" -eq "$total" ]
