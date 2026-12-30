#!/usr/bin/env bash
# Starts a new practice server with a small, full disk, and opens it for you.
set -e
cd "$(dirname "$0")"
ready=ghcr.io/devshi-video/quickcart-server:module-03
echo "Preparing the practice server."
if [ -z "$QUICKCART_BUILD" ] && docker pull -q "$ready" >/dev/null 2>&1; then
  docker tag "$ready" quickcart-server
else                                       # no ready image, so build it here
  echo "Building it on your machine. This takes a minute or two."
  docker build -q -t quickcart-server -f server/Dockerfile .. >/dev/null
fi
docker rm -f quickcart-server >/dev/null 2>&1 || true
docker run -d --init --name quickcart-server --hostname quickcart-server --cap-add SYS_PTRACE \
  --tmpfs /srv/quickcart:size=60m,mode=755 -p 8000:8000 quickcart-server >/dev/null
docker exec quickcart-server /opt/quickcart/fill-disk.sh
docker exec quickcart-server service quickcart start >/dev/null
for n in 1 2 3 4 5 6 7 8 9 10; do curl -fs -o /dev/null localhost:8000 && break; sleep 1; done
url="http://localhost:8000"
[ -n "$CODESPACE_NAME" ] && url="https://$CODESPACE_NAME-8000.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
echo
echo "The shop is open. Visit it in your browser:  $url"
echo "Log in as shreya, with the password test."
echo
[ "$1" = "--no-shell" ] && exit 0
echo "Ready. You are now on the server as asha. Type exit to leave."
docker exec -it -u asha -w /home/asha quickcart-server bash -l || true
