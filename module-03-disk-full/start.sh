#!/usr/bin/env bash
# Starts a new practice server with a small, full disk, and opens it for you.
set -e
cd "$(dirname "$0")"
echo "Preparing the practice server. The first time takes a minute or two."
docker build -q -t quickcart-server server >/dev/null
docker rm -f quickcart-server >/dev/null 2>&1 || true
docker run -d --init --name quickcart-server --hostname quickcart-server --cap-add SYS_PTRACE \
  --tmpfs /srv/quickcart:size=60m,mode=755 -p 8000:8000 quickcart-server >/dev/null
docker exec quickcart-server /opt/quickcart/fill-disk.sh
docker exec quickcart-server service quickcart start >/dev/null
[ "$1" = "--no-shell" ] && exit 0
echo "Ready. You are now on the server as asha. Type exit to leave."
docker exec -it -u asha -w /home/asha quickcart-server bash -l || true
