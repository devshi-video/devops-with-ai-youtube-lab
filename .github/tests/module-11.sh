set -ex
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
say() { echo "=== $*"; }
root=$PWD; cd module-11-the-friday-release; README=$PWD/README.md
part() { awk -v h="## $1" 'index($0,h)==1{on=1;print;next} /^## /{on=0} on' "$README"; }
block() { part "$1" | awk -v k="$2" -v n="$3" '$0=="```"k{c++;on=1;next} /^```/{on=0} on&&c==n'; }      # the n-th block of a step, exactly as in the README
run() {
  block "$1" bash "$2" > /tmp/w; test -s /tmp/w; local result=0 line
  while read -r line <&3; do eval "$line" < /dev/null || { result=1; break; }; done 3< /tmp/w > /tmp/r 2>&1
  cat /tmp/r; return $result
}
buy() { python3 "$root/quickcart-shop/test-order.py"; }
ask() { docker compose -p quickcart-11 exec -T db psql -U quickcart -Atc "$1"; }
swap() { python3 - "$1" "$2" "$3" <<'P'
import sys
p, old, new = sys.argv[1:]; s = open(p).read(); assert s.count(old) == 1, old; open(p, "w").write(s.replace(old, new))
P
}
say start; time ./start.sh; no ./check.sh; buy; no grep -q gift_note server/database/01-tables.sql
say "Friday"; ./friday.sh | tee /tmp/o; grep 'PIPELINE GREEN' /tmp/o; no buy; run 'Step 1' 1 | grep ok; run Warm-up 1 | tee /tmp/o; [ "$(grep -c '^quickcart:' /tmp/o)" = 1 ]
say "Step 2: the old way back does not work"; run 'Step 2' 1; sleep 3; curl -fs localhost:8000/health; no buy
say "Step 3"; run 'Step 3' 1; swap server/compose.yaml '    image: quickcart:latest' "$(block 'Step 3' yaml 1)"; run 'Step 3' 2; run 'Step 3' 3; sleep 4; buy; [ "$(ask 'SELECT count(*) FROM orders')" = 2 ]
say "Step 4"; run 'Step 4' 1; grep -q gift_note /tmp/r; run 'Step 4' 2; grep -q delivery_on /tmp/r; no grep gift_note /tmp/r
say "Step 5"; no ./deploy.sh 1.4.0; no buy; python3 - "$(block 'Step 5' sh 1)" <<'P'
import sys
s = open("deploy.sh").read(); a = s.index("# TODO in Step 5"); open("deploy.sh", "w").write(s[:a] + sys.argv[1] + "\n")
P
tail -5 deploy.sh; ./deploy.sh 1.3.0; buy; time no ./deploy.sh 1.4.0; buy; grep VERSION=1.3.0 server/.env; no ./deploy.sh 9.9.9; buy
say "Step 6"; block 'Step 6' sql 1 > migrations/001-gift-note.sql; swap deploy.sh '# TODO in Step 6: change the database first' "$(block 'Step 6' sh 1)"; run 'Step 6' 1 | grep 'RELEASE OK: version 1.4.0'
python3 - <<'P'
import json, re, urllib.request
source = open("../quickcart-shop/test-order.py").read(); assert source.count('"pin": "560001"}') == 1
exec(source.replace('"pin": "560001"}', '"pin": "560001", "gift_note": "Happy birthday, Asha!"}'))      # the same order, with a gift note
P
[ "$(ask "SELECT count(*) FROM orders WHERE gift_note = 'Happy birthday, Asha!'")" = 1 ]; run 'Step 6' 2 | tee /tmp/o; [ "$(grep -c 'RELEASE OK' /tmp/o)" = 2 ]
say "Step 7"; swap pipeline.sh "$(block 'Step 7' text 1)" "$(block 'Step 7' sh 1)"; mv migrations/001-gift-note.sql box/; no ./pipeline.sh 1.4.0 | tee /tmp/o; mv box/001-gift-note.sql migrations/; grep 'PIPELINE RED' /tmp/o; grep 'column "gift_note" of relation "orders" does not exist' /tmp/o; run 'Step 7' 2 | grep 'PIPELINE GREEN'
say "Step 8 and 9"; diff -u box/1.3.0/database.py box/1.4.0/database.py || true; no python3 check-pipeline.py ai-release.yml | tee /tmp/o; for w in 'permanent AWS key' 'without a version' 'no "permissions"' 'no "environment"'; do grep "$w" /tmp/o; done; python3 check-pipeline.py files/release.yml
say "final result"; ./check.sh | tee /tmp/o; grep '7 of 7' /tmp/o; cp files/release.yml ../.github/workflows/release.yml; ./check.sh | tee /tmp/o; grep '8 of 8' /tmp/o; rm ../.github/workflows/release.yml; part 'Final result' | grep '^PASS' | while read -r line; do grep -F "$line" /tmp/o; done
say "the release pipeline, without the image store"; docker compose -p quickcart-11 down -v; pip install -q pyyaml; python3 - <<'P' > /tmp/release.sh
import yaml
jobs = yaml.safe_load(open("files/release.yml"))["jobs"]; assert jobs["live"]["environment"] == "live" and jobs["live"]["needs"] == "build" and jobs["live"]["permissions"]["packages"] == "read"
for job in jobs.values():
    for step in job["steps"]:
        if "run" in step: print(step["run"] if "TOKEN" not in step.get("env", {}) else "./build.sh 1.4.0")      # instead of the image store
P
cat /tmp/release.sh; GITHUB_REF_NAME=v1.4.0 bash -e /tmp/release.sh | tee /tmp/o; tail -1 /tmp/o | grep 'RELEASE OK: version 1.4.0 is live.'
say "do it again"; docker compose -p quickcart-11 down -v; cd ..; git restore module-11-the-friday-release; rm module-11-the-friday-release/migrations/001-gift-note.sql; [ -z "$(git status --short)" ]; cd module-11-the-friday-release; ./start.sh; no ./check.sh; buy; docker compose -p quickcart-11 down -v
