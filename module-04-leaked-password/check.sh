#!/usr/bin/env bash
# Checks your work. It changes nothing.
cd "$(dirname "$0")" || exit 1
[ -f .venv/bin/activate ] && . .venv/bin/activate
[ -d work/my-laptop ] || { echo "Run ./start.sh first."; exit 1; }
hub=work/github.git; mine=work/my-laptop; old=shop-pass-2026
passed=0; total=0
check() { total=$((total + 1)); if "${@:3}" >/dev/null 2>&1; then echo "PASS  $1"; passed=$((passed + 1)); else echo "FAIL  $1"; echo "      -> $2"; fi; }
old_blocked() { (cd work/server && ! python3 -B -c 'import sys, database; database.all_customers(sys.argv[1])' "$old"); }
shop_works() { (cd $mine && set -a && . ./.env && set +a && python3 -B shop.py --check); }
no_password_in_code() { git -C $hub show main:settings.py | grep -q '^PASSWORD = os.environ' && ! git -C $hub show main:settings.py | grep -q '<<<<'; }
env_ignored() { git -C $hub show main:.gitignore | grep -qx '.env' && [ -f $mine/.env ] && ! git -C $hub log --all --name-only --format= | grep -qx '.env'; }
history_clean() { ! git -C $hub log --all -p | grep -q "$old"; }
check "The old password no longer opens the database" "Step 3: change the password first" old_blocked
check "The shop works with the new password" "Step 3 and 4: put it in work/my-laptop/.env and finish the merge" shop_works
check "settings.py on GitHub reads the password from the environment" "Step 4: finish the merge, commit and push" no_password_in_code
check ".env is ignored and was never saved in Git" "Step 5: add .env to .gitignore, commit and push" env_ignored
check "The old password is gone from the history on GitHub" "Step 6: clean the history and push with --force" history_clean
echo; echo "Result: $passed of $total passed."
[ "$passed" -eq "$total" ]
