#!/usr/bin/env bash
# Looks at the practice cloud and the bill. It changes nothing.
cd "$(dirname "$0")" || exit 1
curl -fs -o /dev/null localhost:8001 || { echo "The practice cloud is not open. Run ./start.sh first."; exit 1; }
passed=0; total=0
check() { total=$((total + 1)); if "${@:3}" >/dev/null 2>&1; then echo "PASS  $1"; passed=$((passed + 1)); else echo "FAIL  $1"; echo "      -> $2"; fi; }
cloud() { docker compose -p quickcart-9 exec -T cli aws "$@" --output text; }
needed() { [ "$(curl -s localhost:8001 | grep -c '^OK ')" = 3 ]; }
bill() { [ "$(curl -s localhost:8001 | awk '/^Total/{print $NF}')" = 40.42 ]; }
shop_open() { curl -fs localhost:8000/api/products/notebook; }
doors() { rules=$(cloud ec2 describe-security-group-rules --query 'SecurityGroupRules[?!IsEgress].[CidrIpv4,FromPort]') || return 1; grep -q '^0.0.0.0/0.*443$' <<< "$rules" && ! grep '^0.0.0.0/0' <<< "$rules" | grep -qv '443$'; }
asha() { ! cloud ec2 describe-security-group-rules --query 'SecurityGroupRules[?!IsEgress && FromPort==`5432`].CidrIpv4' | tr '\t' '\n' | grep -v '^None$' | grep -q -v '/32$'; }
private() { [ "$(curl -s -o /dev/null -w '%{http_code}' localhost:8001/public/quickcart-invoices/invoice-1001.txt)" = 403 ] && cloud s3 ls s3://quickcart-invoices | grep -q invoice-1001; }
alert() { cloud budgets describe-notifications-for-budget --account-id 123456789012 --budget-name quickcart-month | grep -q 80; }
check "The server, its disk and the backup are still there" "You deleted something that QuickCart needs. Run ./start.sh and do it again" needed
check "Customers can use the shop" "Run ./start.sh" shop_open
check "The bill is back to 40.42" "Something without a name is still there: ./show.sh servers, disks, addresses, nat (Step 3)" bill
check "Only door 443 is open for everybody" "Close the others: ./show.sh doors (Step 4)" doors
check "No stranger can read the invoices, and they still exist" "Block public access (Step 5)" private
check "An alert comes before the bill is high" "Make the budget with its alert (Step 6)" alert
check "The database is not open for the whole internet" "Allow one address only, with /32 (Step 8)" asha
echo; echo "Result: $passed of $total passed."
[ "$passed" -eq "$total" ]
