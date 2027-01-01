set -ex
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
say() { echo "=== $*"; }
root=$PWD; cd module-10-the-terraform-plan; README=$PWD/README.md
part() { awk -v h="## $1" 'index($0,h)==1{on=1;print;next} /^## /{on=0} on' "$README"; }
block() { part "$1" | awk -v k="$2" -v n="$3" '$0=="```"k{c++;on=1;next} /^```/{on=0} on&&c==n'; }      # the n-th block of a step, exactly as in the README
plain() { sed 's/\x1b\[[0-9;]*m//g' "$1"; }      # without the colours of Terraform
run() {
  block "$1" bash "$2" > /tmp/w; test -s /tmp/w; local result=0 line
  while read -r line <&3; do
    if [[ $line == "terraform apply" ]]; then echo yes | terraform apply; elif [[ $line == *"<"* ]]; then eval "$line"; else eval "$line" < /dev/null; fi || { result=1; break; }
  done 3< /tmp/w > /tmp/r 2>&1
  plain /tmp/r; return $result
}
orders() { docker exec "quickcart-$1-database" psql -U quickcart -Atc 'SELECT count(*) FROM orders'; }
ready() { for _ in $(seq 30); do docker exec "quickcart-$1-database" psql -h localhost -U quickcart -c 'SELECT 1 FROM orders' > /dev/null 2>&1 && return; sleep 1; done; }
place() { python3 - "$1" "$2" "$3" <<'P'
import sys
p, mark, text = sys.argv[1:]; s = open(p).read(); assert s.count(mark) == 1, mark; open(p, "w").write(s.replace(mark, text))
P
}
say start; time ./start.sh; no ./check.sh; SHOP=http://localhost:8000 python3 "$root/quickcart-shop/test-order.py"; [ "$(orders live)" = 1 ]
say warm-up; run Warm-up 1; pwd; run Warm-up 2; run Warm-up 3 | grep docker_container.database; run Warm-up 4 | tee /tmp/o; grep 'No changes' /tmp/o
say "Step 1"; new=$(block 'Step 1' text 1 | grep -o '"quickcart-database"'); sed -i "s/\"server-1\"/$new/" main.tf; run 'Step 1' 1 | tee /tmp/o; grep -- '-/+ resource "docker_container" "database"' /tmp/o; grep '"server-1" -> "quickcart-database" # forces replacement' /tmp/o; grep 'Plan: 1 to add, 0 to change, 1 to destroy.' /tmp/o; no grep practice-only /tmp/o
say "Step 2: the practice copy"; run 'Step 2' 1; [ "$(orders practice)" = 1 ]; curl -fs localhost:8001/api/products/notebook; sed -i "s/\"server-1\"/$new/" ../practice/main.tf; run 'Step 2' 2; ready practice; [ "$(orders practice)" = 0 ]; [ "$(orders live)" = 1 ]; curl -fs localhost:8001/api/products/notebook
say "Step 3"; sed -i "s/$new/\"server-1\"/" main.tf; run 'Step 3' 1 | grep 'No changes'
say "Step 4"; run 'Step 4' 1 | tee /tmp/o; grep '1001.*Shreya\|1001.*shreya' /tmp/o
place main.tf '# The server of the database. All' "$(block 'Step 4' terraform 1)

# The server of the database. All"; place main.tf '    aliases = ["db"]
  }' "    aliases = [\"db\"]
  }

$(block 'Step 4' terraform 2)"; cat main.tf; run 'Step 4' 2 | tee /tmp/o; grep 'Plan: 2 to add, 0 to change, 1 to destroy' /tmp/o; run 'Step 4' 3; ready live; [ "$(orders live)" = 0 ]; run 'Step 4' 4; [ "$(orders live)" = 1 ]; python3 "$root/quickcart-shop/test-order.py"; [ "$(orders live)" = 2 ]
say "Step 5"; sed -i "s/\"server-1\"/$new/" main.tf; run 'Step 5' 1 | tee /tmp/o; grep 'Plan: 1 to add, 0 to change, 1 to destroy' /tmp/o; no grep '# docker_volume' /tmp/o; run 'Step 5' 2 | tee /tmp/o; grep '^quickcart-database' /tmp/o; ready live; [ "$(orders live)" = 2 ]; no run 'Step 5' 3; plain /tmp/r | grep 'Instance cannot be destroyed'
say "Step 6"; run 'Step 6' 1 | tee /tmp/o; grep '~ restart .*"no" -> "unless-stopped"' /tmp/o; grep '0 to add, 1 to change, 0 to destroy' /tmp/o; no ../check.sh; run 'Step 6' 2
say "Step 7"; run 'Step 7' 1; run 'Step 7' 2 | tee /tmp/o; grep '4 to add' /tmp/o; terraform plan -no-color | grep 'No changes'; (cd "$root" && git status --short); [ -z "$(cd "$root" && git status --short)" ]
say "Step 9: the ticket, and the lock"; run 'Step 9' 1; ../ai-terraform.sh state list | grep 'docker_volume.orders'; ../ai-terraform.sh validate; ../ai-terraform.sh plan | tee /tmp/o; grep 'docker_volume.orders will be destroyed' /tmp/o; no grep practice-only /tmp/o; run 'Step 9' 3 | tee /tmp/o; grep 'because docker_volume.orders is not in configuration' /tmp/o
for bad in apply destroy "state pull" console output "plan -destroy" "state rm docker_volume.orders"; do no ../ai-terraform.sh $bad; done; (set +e; ../ai-terraform.sh test the second lock) > /tmp/o || true; cat /tmp/o; grep '403 Forbidden' /tmp/o; [ "$(orders live)" = 2 ]; docker volume inspect quickcart-live-orders > /dev/null
(echo; block 'Step 9' terraform 1) >> main.tf; run 'Step 9' 5 | tee /tmp/o; grep 'docker_volume.orders has moved to docker_volume.order_disk' /tmp/o; grep '0 to add, 0 to change, 0 to destroy' /tmp/o; run 'Step 9' 6 | tee /tmp/o; grep '^docker_volume.order_disk' /tmp/o; [ "$(orders live)" = 2 ]
say "final result"; ../check.sh | tee /tmp/o; grep '8 of 8' /tmp/o; part 'Final result' | grep '^PASS' | while read -r line; do grep -F "$line" /tmp/o; done
say "finish, and do it again"; run 'When you finish' 1; pwd; ./start.sh; no ./check.sh; [ "$(orders live)" = 0 ]; docker rm -fv $(docker ps -aq --filter name=quickcart-live)
