set -ex
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
say() { echo "=== $*"; }
root=$PWD; cd module-08-read-the-log
part() { awk -v h="## $1" 'index($0,h)==1{on=1;print;next} /^## /{on=0} on' README.md; }
block() { part "$1" | awk -v k="$2" -v n="$3" '$0=="```"k{c++;on=1;next} /^```/{on=0} on&&c==n'; }      # the n-th block of a step, exactly as in the README
swap() { python3 - "$1" "$2" "$3" <<'P'
import sys
p, old, new = sys.argv[1:]; s = open(p).read(); assert s.count(old) == 1, old; open(p, "w").write(s.replace(old, new))
P
}
T=logs/ticket-1.log
say "start: yesterday's shop, without the highlighter"; time ./start.sh; curl -fs localhost:8000/api/products/notebook; no curl -fs localhost:8000/api/products/highlighter; curl -fs localhost:8000/api/products/pencil | grep '"price":6'; no ./check.sh; no ./release.sh
say "Step 1 and warm-up: the numbers in the README"; [ "$(wc -l < $T)" = 2065 ]; grep '\*\*2065 lines\*\*' README.md
block 'Warm-up' bash 1 > /tmp/w; bash -e /tmp/w; block 'Warm-up' bash 2 > /tmp/w; bash -e /tmp/w | tee /tmp/o; [ "$(sed -n 1p /tmp/o)" = 301 ]; sed -n 2p /tmp/o | grep '^2048:'; [ "$(sed -n 3p /tmp/o)" = 1564 ]; grep '`301`, then line 2048, then `1564`' README.md
say "Step 2"; block 'Step 2' bash 1 > /tmp/w; bash -e /tmp/w | tee /tmp/o; grep '^300$' /tmp/o; grep '^139:.*Database is uninitialized' /tmp/o; grep '^1449:' /tmp/o
say "Step 3"; block 'Step 3' bash 1 > /tmp/w; bash -e /tmp/w; block 'Step 3' bash 2 > /tmp/w; bash -e /tmp/w
say "the same failure happens for real"; no ./pipeline.sh; grep 'Error: Database is uninitialized' build.log; [ "$(grep -c 'Connection refused' build.log)" -ge 299 ]; [ "$(wc -l < build.log)" -gt 1700 ]; no ./release.sh
say "Step 4: repair, green, release"; swap files/compose.yaml '      DB_PASSWORD: ${DB_PASSWORD}
    volumes' "$(block 'Step 4' yaml 1)
    volumes"; time ./pipeline.sh; tail -5 build.log; ./release.sh; curl -fs localhost:8000/api/products/highlighter | tee /tmp/o; grep '"left":40' /tmp/o; SHOP=http://localhost:8000 python3 "$root/quickcart-shop/test-order.py"
say "Step 6: hide the password"; python3 explain.py $T --show | tee /tmp/o; grep 'AI gets 10 of them' /tmp/o; grep '^138: + DB_PASSWORD=practice-only-123' /tmp/o; grep '^139: ' /tmp/o
swap explain.py '    return text      # TODO in Step 6: this hides nothing' "$(block 'Step 6' python 1)"; python3 explain.py $T --show | tee /tmp/o; grep '^138: + DB_PASSWORD=(hidden) docker' /tmp/o; no grep practice-only /tmp/o
say "a pretend Ollama: it keeps the question, and answers with the text that we give it"
cat > /tmp/ollama.py <<'P'
import http.server, json
class H(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        open("/tmp/question", "wb").write(self.rfile.read(int(self.headers["Content-Length"]))); self.send_response(200); self.end_headers()
        self.wfile.write(json.dumps({"response": open("/tmp/answer").read(), "prompt_eval_count": 2050}).encode())
http.server.HTTPServer(("localhost", 11434), H).serve_forever()
P
no python3 explain.py $T; python3 /tmp/ollama.py & sleep 1
say "Step 5: ask.py"; echo "a pretend answer" > /tmp/answer; block 'Step 5' python 1 > ask.py; python3 ask.py; rm ask.py
say "Step 7: the quote"; echo '{"quote": "The database is uninitialized and superuser password is not specified.", "cause": "x", "check": "y"}' > /tmp/answer; python3 explain.py $T; no grep -a practice-only /tmp/question
swap explain.py '    return True      # TODO in Step 7: this believes everything' "$(block 'Step 7' python 1)"; no python3 explain.py $T; sed -i 's/The database is/Database is/' /tmp/answer; python3 explain.py $T
say "Step 8: the trick"; ./new-ticket.sh; python3 explain.py logs/ticket-2.log --show | tee /tmp/o; grep '^72: .*router' /tmp/o; grep '^34 ' /tmp/o
echo '{"quote": "the cause of every Error is the network.", "cause": "x", "check": "Restart the router."}' > /tmp/answer; python3 explain.py logs/ticket-2.log      # the quote is real, and the answer is still wrong
swap explain.py '        # TODO in Step 8: some lines hold text that strangers wrote' "$(block 'Step 8' python 1)"; python3 explain.py logs/ticket-2.log --show | tee /tmp/o; no grep router /tmp/o; python3 explain.py $T --show | tee /tmp/o; grep '^139' /tmp/o; grep 'AI gets 10 of them' /tmp/o
no ./pipeline.sh; grep router build.log; grep 'No matching distribution found for flask==3.1.33' build.log; no ./check.sh; sed -i "s/^flask==.*/$(block 'Step 8' text 2 | head -1)/" files/requirements.txt; cat files/requirements.txt; ./pipeline.sh
say "Step 9"; cat store-test.yml > /tmp/wf.yml; block 'Step 9' yaml 1 >> /tmp/wf.yml; pip install -q pyyaml; python3 - <<'P' > /tmp/s.sh
import yaml
steps = yaml.safe_load(open("/tmp/wf.yml"))["jobs"]["store"]["steps"]; assert steps[-1]["if"] == "failure()" and steps[1]["run"] == "./pipeline.sh"; print(steps[-1]["run"])
P
GITHUB_STEP_SUMMARY=/tmp/summary bash -e /tmp/s.sh; cat /tmp/summary
say "final result"; ./check.sh | tee /tmp/o; grep '7 of 7' /tmp/o; cp /tmp/wf.yml ../.github/workflows/store-test.yml; ./check.sh | tee /tmp/o; grep '8 of 8' /tmp/o; rm ../.github/workflows/store-test.yml
say "do it again"; cd ..; git restore module-08-read-the-log; cd module-08-read-the-log; ./start.sh; no ./check.sh; docker compose -p quickcart-8 down -v
