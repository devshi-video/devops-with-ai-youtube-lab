set -ex
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
tests=$PWD/.github/tests
cd module-04-leaked-password
export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.com
echo "=== warm-up from the README"
sed -n '/^## Warm-up/,/^## Step/p' README.md | sed -n '/^```bash/,/^```/p' | sed '/^```/d' | grep -v /workspaces > /tmp/warm.sh; cat /tmp/warm.sh; bash -ex /tmp/warm.sh
[ "$(cat ~/git-practice/prices.txt)" = "$(printf 'Notebook 65\nPen 10')" ]
./start.sh; [ ! -f .venv/bin/activate ] || . .venv/bin/activate
order() { SHOP=http://localhost:$1 python3 "$tests/../../quickcart-shop/test-order.py" && echo " 200"; }
database() { curl -s -w ' %{http_code}' -d "$1" localhost:8000/database; }
curl -fs -H 'Accept: text/html' localhost:8000 | grep -q 'user '
order 8000 | grep -q ' 200'; database wrong | grep -q ' 403'
database '' | grep -q 'box is empty'
curl -s -H 'Transfer-Encoding: chunked' -d shop-pass-2026 localhost:8000/database | grep -q '4 customers'
database shop-pass-2026 | tee /tmp/d; grep -q '4 customers' /tmp/d; grep 'Shreya, 9000000000, 12 Practice Road' /tmp/d      # the order of the student is visible too
no python3 stranger.py
no ./check.sh
cd work/my-laptop
git log --oneline
git log -p -- settings.py
python3 ../../tools/change-password.py | tee /tmp/new
echo "DB_PASSWORD=$(grep '^shop-' /tmp/new)" > .env
python3 ../../stranger.py
database shop-pass-2026 | grep -q " 403"; database "$(grep "^shop-" /tmp/new)" | grep -q "4 customers"; order 8000 | grep -q " 200"
no python3 shop.py --check
no git merge origin/asha-fix
sed -i -e '/^<<<<<<<\|^=======\|^>>>>>>>/d' -e '/PASSWORD = ""/d' settings.py; cat settings.py
git add settings.py; git commit -m "Read the password from the environment"; git push
export $(cat .env); python3 shop.py --check
python3 shop.py & sleep 3; curl -fs -H 'Accept: text/html' localhost:8001 | grep -q 'my laptop'; order 8001 | grep -q ' 200'; kill %1; wait || true
printf '.env\n__pycache__/\n' > .gitignore; git status --short
git add .gitignore; git commit -m "Ignore .env"; git push
cd ..; git clone github.git clean; cd clean
echo 'shop-pass-2026==>REMOVED' > ../old-passwords.txt
git filter-repo --replace-text ../old-passwords.txt
git remote add origin ../github.git; git push --force --all
cd ../my-laptop; git fetch; git reset --hard origin/main
cd ../..; python3 stranger.py; ./check.sh
echo "=== AI gets its own copy"
./start.sh; ./ai-copy.sh; c=work/ai-copy
git --no-pager -C $c log -p -- settings.py | grep 'shop-pass-2026'; git --no-pager -C $c log --format='%an %ad %s' | cat; git -C $c branch
no git -C $c push; ls -a $c; no test -e $c/.env
python3 tools/change-password.py; database shop-pass-2026 | grep -q " 403"
echo "=== AI reads the change before the push"
cd work/my-laptop; git switch -c night-fix; echo 'PASSWORD = "my-test-secret-1"' >> settings.py; git add .
(cd ../../..; git --no-pager -C module-04-leaked-password/work/my-laptop diff --staged | grep '+PASSWORD = "my-test-secret-1"')
git restore --staged --worktree settings.py; git switch main; [ -z "$(git status --porcelain --untracked-files=no)" ]; cd ../..
order 8000 | grep -q " 200"; ./stop.sh; sleep 1; no curl -fs localhost:8000
