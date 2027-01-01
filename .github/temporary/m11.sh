cd module-11-the-friday-release; say() { echo; echo "@@@ $*"; }; buy() { python3 ../quickcart-shop/test-order.py; }
./start.sh; buy; docker images quickcart; say friday; time ./friday.sh; buy; curl -s localhost:8000/health; docker images; (cd server; docker compose ps; docker compose logs shop --no-log-prefix | tail -4)
say back with latest; (cd server; docker compose up -d shop; docker compose restart shop); sleep 3; buy
say build old; time ./build.sh 1.3.0; sed -i 's/quickcart:latest/quickcart:${VERSION}/' server/compose.yaml; echo "VERSION=1.3.0" >> server/.env; (cd server; docker compose up -d shop); sleep 3; buy
say deploy broken; ./build.sh 1.4.0; time ./deploy.sh 1.4.0; echo "exit $?"; buy
python3 - <<'P'
s=open('deploy.sh').read()
s=s.replace("# TODO in Step 5: the check is red. What now?",'echo "The check is red. Going back to version $old."\nstart "$old"\nexit 1')
open('deploy.sh','w').write(s)
P
(cd server; sed -i 's/VERSION=.*/VERSION=1.3.0/' .env; docker compose up -d shop); sleep 2; time ./deploy.sh 1.4.0; echo "exit $?"; buy; ./deploy.sh 9.9.9; echo "exit $?"; cat server/.env
say pipeline with old db; sed -i 's/^database=$new /database=$live/' pipeline.sh; ./pipeline.sh 1.4.0; echo "exit $?"
echo 'ALTER TABLE orders ADD COLUMN IF NOT EXISTS gift_note TEXT;' > migrations/001-gift-note.sql; ./pipeline.sh 1.4.0; echo "exit $?"
python3 - <<'P'
s=open('deploy.sh').read()
s=s.replace("# TODO in Step 6: change the database first",'for file in ../migrations/*.sql; do\n  docker compose exec -T db psql -q -v ON_ERROR_STOP=1 -U quickcart < "$file" || exit 1\ndone')
open('deploy.sh','w').write(s)
P
say right; ./deploy.sh 1.4.0; echo "exit $?"; ./deploy.sh 1.3.0; ./deploy.sh 1.4.0; docker compose -p quickcart-11 exec -T db psql -U quickcart -c 'select number, gift_note from orders'
python3 check-pipeline.py files/release.yml; diff -r box/1.3.0 box/1.4.0 | tee /tmp/diff | wc; diff -u box/1.3.0/database.py box/1.4.0/database.py > /tmp/d1; diff -u box/1.3.0/shop.py box/1.4.0/shop.py >> /tmp/d1; cat /tmp/d1
