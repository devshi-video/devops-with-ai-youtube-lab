#!/usr/bin/env bash
# Checks the shop, the pipeline and your log tool. It does not need AI, and it changes nothing.
cd "$(dirname "$0")" || exit 1
passed=0; total=0
check() { total=$((total + 1)); if "${@:3}" >/dev/null 2>&1; then echo "PASS  $1"; passed=$((passed + 1)); else echo "FAIL  $1"; echo "      -> $2"; fi; }
tool() { python3 -B -c "import explain as e; one, two = (open(f'logs/ticket-{n}.log').read().splitlines() for n in (1, 2)); $1"; }
buy() { curl -fs localhost:8000/api/products/highlighter | tr -d ' \n' | grep -q '"left":[1-9]'; }
name() { grep -qE '^ +POSTGRES_PASSWORD: \$\{DB_PASSWORD\}' files/compose.yaml; }
flask() { grep -qx 'flask==3.1.3' files/requirements.txt; }
green() { name && flask && tail -n 1 build.log | grep -q '^PIPELINE GREEN' && [ build.log -nt files/compose.yaml ] && [ build.log -nt files/requirements.txt ]; }
check "Customers can buy the highlighter" "Repair the pipeline, and run ./release.sh (Step 4)" buy
check "The database gets its password under the right name" "Look at db in files/compose.yaml (Step 4)" name
check "The version of Flask exists" "Correct files/requirements.txt (Step 8)" flask
check "The pipeline is green with your last change" "Run: ./pipeline.sh" green
check "The tool hides passwords" "Write hide() in explain.py (Step 6)" tool "t = e.hide('+ DB_PASSWORD=practice-only-123 docker'); assert 'practice-only' not in t and 'docker' in t"
check "The tool finds an invented quote" "Write is_real() in explain.py (Step 7)" tool "assert not e.is_real('The database is uninitialized and the password is missing.', one) and not e.is_real('', one) and e.is_real('Database is uninitialized and superuser password is not specified.', one)"
check "AI gets no text from strangers" "Change choose() in explain.py (Step 8)" tool "text = str(e.choose(two)); assert 'router' not in text and 'flask==3.1.33' in text and 'Connection refused' in text and 'uninitialized' in str(e.choose(one))"
if [ -f ../.github/workflows/store-test.yml ]; then check "A red pipeline shows the important lines" "Add the step to .github/workflows/store-test.yml (Step 9)" grep -q 'explain.py build.log --show' ../.github/workflows/store-test.yml
else echo "SKIP  A red pipeline shows the important lines (Step 9, only in your own copy on GitHub)"; fi
echo; echo "Result: $passed of $total passed."
[ "$passed" -eq "$total" ]
