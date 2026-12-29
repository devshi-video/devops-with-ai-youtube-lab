#!/usr/bin/env bash
# Runs the live store on port 8000, in the background.  Use: live.sh start <password> | live.sh stop
cd "$(dirname "$0")/.." || exit 1
pid=work/.live.pid
stop() { [ -f $pid ] && ps -o args= -p "$(cat $pid)" 2>/dev/null | grep -q 'shop.py' && kill "$(cat $pid)"; rm -f $pid; }
stop
[ "$1" = start ] || exit 0
cd work/server || exit 1
PORT=8000 DB_PASSWORD="$2" nohup python3 -B shop.py > ../.live.log 2>&1 < /dev/null &
echo $! > ../.live.pid
for _ in 1 2 3 4 5 6 7 8 9 10; do
  sleep .5
  kill -0 "$(cat ../.live.pid)" 2>/dev/null || { echo "The live store did not start. Is another shop using port 8000? Stop the shop of the other lab, and try again."; exit 1; }
  curl -fs -o /dev/null localhost:8000 && exit 0
done
echo "The live store does not answer. Read work/.live.log"; exit 1
