#!/usr/bin/env bash
# Makes a new practice area in the folder "work". It stays on this machine and never touches the real GitHub.
set -e
cd "$(dirname "$0")"
. ../tools/get-flask.sh git-filter-repo
command -v git-filter-repo >/dev/null || pip install -q git-filter-repo || { echo "Please run: pip install git-filter-repo"; exit 1; }
tools/live.sh stop
rm -rf work; mkdir work; cd work
OLD='shop-pass-2026'
export GIT_CONFIG_GLOBAL="$PWD/.setup-gitconfig"
git config --global init.defaultBranch main
as() { export GIT_AUTHOR_NAME="$1" GIT_AUTHOR_EMAIL="$2@quickcart.example" GIT_COMMITTER_NAME="$1" GIT_COMMITTER_EMAIL="$2@quickcart.example"; }
at() { export GIT_AUTHOR_DATE="2026-12-$1T$2:00+0530" GIT_COMMITTER_DATE="2026-12-$1T$2:00+0530"; }
save() { git add . ; git commit -q -m "$1"; }

git init -q --bare github.git
git clone -q github.git setup 2>/dev/null; cd setup
settings() { printf 'import os\n\nSHOP_NAME = "QuickCart"\nPORT = int(os.environ.get("PORT", "8001"))      # the live store uses 8000\nDATABASE_FILE = "../quickcart.db"\nPASSWORD = %s\n' "$1" > settings.py; }
as Ravi ravi; at 26 11:00
cp ../../../quickcart-shop/*.py ../../../quickcart-shop/shop.html .; rm test-order.py
settings 'os.environ.get("DB_PASSWORD", "")'; save "Add the shop"
mkdir ../server; cp ./*.py shop.html ../server/          # Sunita put this version on the server. It gets the password from outside
at 28 16:20; printf '# QuickCart\n\nRun `python3 shop.py`.\n' > README.md; save "Add a README"
at 29 21:55; settings "\"$OLD\""; save "Fix the shop on my laptop"
git branch asha-fix
at 30 08:10; settings '""'; save "Remove the password"
git checkout -q asha-fix; as Asha asha; at 30 08:15
settings 'os.environ["DB_PASSWORD"]'; save "Read the password from the environment"
git push -q origin main asha-fix; cd ..; rm -rf setup
git clone -q github.git my-laptop
unset GIT_CONFIG_GLOBAL; rm -f .setup-gitconfig
git -C my-laptop config user.name >/dev/null || { git -C my-laptop config user.name "Asha"; git -C my-laptop config user.email "asha@quickcart.example"; }
git -C my-laptop config pull.rebase false
(cd server; DB_PASSWORD="$OLD" python3 -B ../../tools/old-customers.py)
unset GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL GIT_AUTHOR_DATE GIT_COMMITTER_DATE
../tools/live.sh start "$OLD"
url="http://localhost:8000"
[ -n "$CODESPACE_NAME" ] && url="https://$CODESPACE_NAME-8000.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
echo
echo "The live store is open. Visit it in your browser:  $url"
echo "The page for the database:                         $url/database"
echo "Log in as shreya, with the password test."
cd ..; own_computer_note
