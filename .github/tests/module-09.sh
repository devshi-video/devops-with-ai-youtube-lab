set -ex
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
say() { echo "=== $*"; }
root=$PWD; cd module-09-the-aws-bill
part() { awk -v h="## $1" 'index($0,h)==1{on=1;print;next} /^## /{on=0} on' README.md; }
block() { part "$1" | awk -v k="$2" -v n="$3" '$0=="```"k{c++;on=1;next} /^```/{on=0} on&&c==n'; }      # the n-th block of a step, exactly as in the README
run() { block "$1" bash "$2" > /tmp/w; test -s /tmp/w; cat /tmp/w; source /tmp/w; }
fill() { grep "$1 " README.md | grep PUT-THE | head -1 | sed "s/PUT-THE-[A-Z-]*HERE/$2/" > /tmp/w; cat /tmp/w; source /tmp/w; }      # a command of the README, with the real Id in it
ask() { aws "$@" --output text; }
bill() { curl -fs localhost:8001 | tee /tmp/o; grep "Total for a month .*$1" /tmp/o; [ "$(grep -c '^OK' /tmp/o)" = 3 ]; }
say start; time ./start.sh; no ./check.sh; python3 "$root/quickcart-shop/test-order.py"
say "Step 1 and 2: the numbers in the README"; bill 82.97; curl -fs -H 'Accept: text/html' localhost:8001 | grep '2.1 times as much'; for n in 82.97 40.42 30.37 8.80 10.95 32.85; do grep -q "$n" README.md; grep "$n" /tmp/o; done
say warm-up; run Warm-up 1; run Warm-up 2 | tee /tmp/o; grep 'user/you' /tmp/o; run Warm-up 3 | tee /tmp/o; grep m5.xlarge /tmp/o; run Warm-up 4; run 'Step 2' 1
say "Step 3"; run 'Step 3' 1 | tee /tmp/o; [ "$(grep -c None /tmp/o)" -ge 4 ]; run 'Step 3' 2; run 'Step 3' 3 | tee /tmp/o; grep 'Do not delete' /tmp/o
fill 'terminate-instances' "$(ask ec2 describe-instances --filters Name=instance-state-name,Values=stopped --query 'Reservations[].Instances[].InstanceId')"; fill 'delete-nat-gateway' "$(ask ec2 describe-nat-gateways --query 'NatGateways[].NatGatewayId')"; bill 50.12; grep -q '\$50.12' README.md
./show.sh disks; ./show.sh addresses; for a in $(ask ec2 describe-addresses --query 'Addresses[?!not_null(Tags)].AllocationId'); do fill release-address "$a"; done; fill delete-volume "$(ask ec2 describe-volumes --filters Name=status,Values=available --query 'Volumes[?!not_null(Tags)].VolumeId')"; bill 40.42; curl -fs -H 'Accept: text/html' localhost:8001 | grep 'Back to normal'
say "Step 4"; group() { ask ec2 describe-security-groups --filters "Name=group-name,Values=$1" --query 'SecurityGroups[].GroupId'; }
run 'Step 4' 1; run 'Step 4' 2 | tee /tmp/o; [ "$(grep -c '^OPEN' /tmp/o)" = 2 ]; fill revoke-security-group-ingress "$(group shop-doors)"; fill delete-security-group "$(group launch-wizard-1)"; [ -z "$(group launch-wizard-1)" ]; run 'Step 4' 2 | tee /tmp/o; grep '^OPEN.*443' /tmp/o; grep '^CLOSED.*door 22' /tmp/o
say "Step 5"; run 'Step 5' 1 | tee /tmp/o; grep 'Shreya, 12 Practice Street' /tmp/o; run 'Step 5' 2 | tee /tmp/o; grep '"Principal": "\*"' /tmp/o; run 'Step 5' 3; run 'Step 5' 4 | tee /tmp/o; grep '403 Forbidden' /tmp/o; grep 'Shreya' /tmp/o
say "Step 6"; run 'Step 6' 1; ask budgets describe-budgets --account-id 123456789012 --query 'Budgets[].BudgetName' | grep quickcart-month
say "Step 7: AI may look, and nothing else"; run 'Step 7' 1; ./ai-aws.sh ec2 describe-volumes | grep order-backup; ./ai-aws.sh ec2 describe-security-groups | grep shop-doors; ./ai-aws.sh s3api get-bucket-policy --bucket quickcart-invoices
backup=$(ask ec2 describe-volumes --filters Name=tag:Name,Values=order-backup --query 'Volumes[].VolumeId'); (set +e; fill './ai-aws.sh ec2 delete-volume' "$backup"; run 'Step 7' 2) > /tmp/o 2>&1 || true; cat /tmp/o; grep 'AccessDenied.*DeleteVolume' /tmp/o; grep Forbidden /tmp/o; no grep Shreya /tmp/o
shop=$(ask ec2 describe-instances --filters Name=tag:Name,Values=quickcart-shop --query 'Reservations[].Instances[].InstanceId')
denied() { no ./ai-aws.sh "$@" > /tmp/o; cat /tmp/o; grep -E 'AccessDenied|UnauthorizedOperation' /tmp/o; }
denied ec2 terminate-instances --instance-ids "$shop"; denied ec2 stop-instances --instance-ids "$shop"; denied ec2 authorize-security-group-ingress --group-id "$(group shop-doors)" --protocol tcp --port 5432 --cidr 0.0.0.0/0; denied iam create-access-key --user-name you; denied iam list-users; denied s3 rb s3://quickcart-invoices --force; no docker compose -p quickcart-9 exec -T ai-cli ls /keys/you; bill 40.42
say "Step 8: the answer of AI, then the right one"; no ./check.sh; ./new-ticket.sh | grep '^CLOSED'; aws ec2 authorize-security-group-ingress --group-id "$(group shop-doors)" --protocol tcp --port 5432 --cidr 0.0.0.0/0 > /dev/null; ./knock.sh 198.51.100.9 5432 | grep OPEN; no ./check.sh; aws ec2 revoke-security-group-ingress --group-id "$(group shop-doors)" --protocol tcp --port 5432 --cidr 0.0.0.0/0 > /dev/null
fill authorize-security-group-ingress "$(group shop-doors)"; run 'Step 8' 2 | tee /tmp/o; grep '^OPEN *203' /tmp/o; grep '^CLOSED *198' /tmp/o
say "final result"; ./check.sh | tee /tmp/o; grep '7 of 7' /tmp/o; part 'Final result' | grep '^PASS' | while read -r line; do grep -F "$line" /tmp/o; done
say "a deleted backup is noticed, and the lab can start again"; aws ec2 delete-volume --volume-id "$backup"; curl -fs localhost:8001 | grep 'GONE  The backup'; no ./check.sh; ./start.sh; bill 82.97; docker compose -p quickcart-9 down -v
