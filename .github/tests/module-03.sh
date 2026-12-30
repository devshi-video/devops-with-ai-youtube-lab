set -e
export QUICKCART_BUILD=1       # test the files of this commit, not the ready image
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
cd module-03-disk-full
on() { echo "+ $*"; docker exec -u asha -w /home/asha quickcart-server bash -lc "$*"; }
./start.sh --no-shell
echo "=== the shop in a browser"
page=$(curl -fs -H 'Accept: text/html' localhost:8000); echo "$page" | grep -q 'Practice shop'
order() { python3 ../quickcart-shop/test-order.py 2>&1 || true; }
order | tee /tmp/o; grep -q 'could not save your order. (Error 500)' /tmp/o
on 'df -h /srv/quickcart; ls -l /srv/quickcart; cd /srv/quickcart; du -sh * | sort -h; du -sh logs/*; tail -n 5 logs/app.log; grep ERROR logs/app.log'
on 'curl -s localhost:8000; test-order; ps aux | grep shop.py; sudo lsof /srv/quickcart/logs/debug.log; ss -ltn; sudo ss -ltnp'
echo "=== warm-up from the README"
sed -n '/^## Warm-up/,/^## Step/p' README.md | sed -n '/^```bash/,/^```/p' | sed '/^```/d' > /tmp/warm.sh; cat /tmp/warm.sh; docker exec -i -u asha -w /home/asha quickcart-server bash -ex < /tmp/warm.sh
on '[ "$(ls practice)" = note.txt ]'
no on './check.sh'
echo "=== AI can look"
ai() { echo "+ ai: $*"; docker exec -u ai-reader -w /srv/quickcart quickcart-server "$@"; }
ai grep ERROR logs/app.log; ai df -h . | grep 100%; ai ls -l logs; ai cat settings.conf; ai sudo -n open-files | tee /tmp/open; grep -q debug.log /tmp/open
echo "=== AI cannot change"
no ai rm -f logs/debug.log; no ai truncate -s 0 logs/debug.log; no ai sed -i s/on/off/ settings.conf; no ai pkill -f shop.py
no ai sudo -n truncate -s 0 logs/debug.log; no ai sudo -n service quickcart restart; no ai sudo -n open-files -h; no ai sudo -n lsof; no ai cat /home/asha/check.sh; no ai cat /opt/quickcart/fill-disk.sh
ai ls -l logs/debug.log; curl -fs localhost:8000
echo "=== without sudo"; no on 'truncate -s 0 /srv/quickcart/logs/debug.log'
echo "=== the wrong way: rm"
on 'sudo rm /srv/quickcart/logs/debug.log; df -h /srv/quickcart; sudo lsof +L1'
on '[ $(df --output=pcent /srv/quickcart | tail -1 | tr -dc 0-9) -gt 90 ]'
on 'sudo service quickcart restart; df -h /srv/quickcart'
echo "=== start again, the right way"
./start.sh --no-shell
on 'sudo truncate -s 0 /srv/quickcart/logs/debug.log; df -h /srv/quickcart; ls -lh /srv/quickcart/logs; sleep 5; ls -lh /srv/quickcart/logs'
order | tee /tmp/o; grep -q 'Order placed! Number QC-1121' /tmp/o
on 'tail -n 1 /srv/quickcart/logs/app.log | grep "order 1121 saved"'
no on './check.sh'
on 'sudo sed -i s/DEBUG=on/DEBUG=off/ /srv/quickcart/settings.conf; cat /srv/quickcart/settings.conf; sudo service quickcart restart; sudo service quickcart status; df -h /srv/quickcart; du -sh /srv/quickcart/logs'
on './check.sh'
echo "=== health script from the README"
sed -n '/^#!\/bin\/bash/,/^```/p' README.md | sed '/^```/d' > /tmp/health.sh; cat /tmp/health.sh
docker cp /tmp/health.sh quickcart-server:/home/asha/health.sh
on 'sudo chown asha health.sh; chmod +x health.sh; ./health.sh; sudo service quickcart stop; ./health.sh || echo "health.sh found the problem"'
./stop.sh
