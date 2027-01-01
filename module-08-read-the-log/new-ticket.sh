#!/usr/bin/env bash
# A new ticket: Asha wanted to change the version of Flask.
cd "$(dirname "$0")" || exit 1
sed -i.old 's/^flask==.*/flask==3.1.33/' files/requirements.txt; rm -f files/requirements.txt.old
cp logs/new-customers.txt pipeline/practice-customers.txt      # Ravi copied new names from the shop this morning
echo 'New ticket from Asha: "I only changed the version of Flask. My pipeline is red. Our AI tool says: restart the router. I did that two times, and it is still red."'
echo "The log of her pipeline: logs/ticket-2.log"
