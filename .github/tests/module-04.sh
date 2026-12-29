set -ex
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
cd module-04-leaked-password
export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.com
echo "=== warm-up from the README"
sed -n '/^## Warm-up/,/^## Step/p' README.md | sed -n '/^```bash/,/^```/p' | sed '/^```/d' | grep -v /workspaces > /tmp/warm.sh; cat /tmp/warm.sh; bash -ex /tmp/warm.sh
[ "$(cat ~/git-practice/prices.txt)" = "$(printf 'Notebook 65\nPen 10')" ]
./start.sh
no python3 stranger.py
no ./check.sh
cd work/my-laptop
git log --oneline
git log -p -- settings.py
python3 ../../tools/database.py change-password | tee /tmp/new
echo "DB_PASSWORD=$(grep '^shop-' /tmp/new)" > .env
python3 ../../stranger.py
no git merge origin/asha-fix
sed -i -e '/^<<<<<<<\|^=======\|^>>>>>>>/d' -e '/PASSWORD = ""/d' settings.py; cat settings.py
git add settings.py; git commit -m "Read the password from the environment"; git push
export $(cat .env); python3 shop.py
printf '.env\n__pycache__/\n' > .gitignore; git status --short
git add .gitignore; git commit -m "Ignore .env"; git push
cd ..; git clone github.git clean; cd clean
echo 'shop-pass-2026==>REMOVED' > ../old-passwords.txt
git filter-repo --replace-text ../old-passwords.txt
git remote add origin ../github.git; git push --force --all
cd ../my-laptop; git fetch; git reset --hard origin/main
cd ../..; python3 stranger.py; ./check.sh
