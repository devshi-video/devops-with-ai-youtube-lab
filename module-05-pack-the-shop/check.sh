#!/usr/bin/env bash
# Checks the image quickcart:2. It starts one container for a moment and removes it again.
cd "$(dirname "$0")" || exit 1
image=quickcart:2; name=quickcart-check
docker info >/dev/null 2>&1 || { echo "Docker is not running. Start it and try again."; exit 1; }
docker image inspect $image >/dev/null 2>&1 || { echo "There is no image called $image yet. Build it in Step 6."; exit 1; }
docker rm -f $name >/dev/null 2>&1
passed=0; total=0
check() { total=$((total + 1)); if "${@:3}" >/dev/null 2>&1; then echo "PASS  $1"; passed=$((passed + 1)); else echo "FAIL  $1"; echo "      -> $2"; fi; }
inside() { docker run --rm --entrypoint "" $image "$@"; }
shop_opens() {
  docker run -d --name $name -e DB_PASSWORD=check $image || return 1
  for _ in $(seq 20); do docker exec $name python -c 'import urllib.request as u; assert "Notebook: ₹65" in u.urlopen("http://localhost:8000").read().decode()' && return 0; sleep 1; done; return 1
}
not_root() { [ "$(inside id -u)" -ne 0 ]; }
no_env_file() { ! inside sh -c 'find / -name ".env" -not -path "/proc/*" 2>/dev/null | grep .'; }
no_password() { ! docker image inspect $image --format '{{json .Config.Env}}' | grep -q PASSWORD && ! docker history --no-trunc $image | grep -q practice-only; }
exact_versions() { grep -Eq '^[Ff]lask==[0-9]' shop/requirements.txt && grep -Eq '^FROM python:3\.[0-9]+' shop/Dockerfile; }
small() { [ "$(docker image inspect $image --format '{{.Size}}')" -lt 400000000 ]; }
check "The shop opens from the box and shows ₹65" "Run it and read: docker logs shop" shop_opens
check "It does not run as root" "Add a normal user and USER in the Dockerfile" not_root
check "No .env file inside the image" "Add .env to shop/.dockerignore and build again" no_env_file
check "No password saved in the image settings" "Remove ENV DB_PASSWORD from the Dockerfile" no_password
check "Exact versions are written down" "Use python:3.13-slim and flask==3.1.3" exact_versions
check "The image is small" "Use the slim base image" small
docker rm -f $name >/dev/null 2>&1
echo; echo "Result: $passed of $total passed."
[ "$passed" -eq "$total" ]
