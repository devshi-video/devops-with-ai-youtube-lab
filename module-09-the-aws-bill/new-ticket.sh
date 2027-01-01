#!/usr/bin/env bash
# A new ticket: Asha works from home.
cd "$(dirname "$0")" || exit 1
echo 'New ticket from Asha: "I work from home today, and I cannot reach the database. Can you open it for me?"'
echo "The address of Asha's home today: 203.0.113.7"
./knock.sh 203.0.113.7 5432
