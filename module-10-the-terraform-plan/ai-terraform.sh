#!/usr/bin/env bash
# Terraform for AI. AI may look at the live servers, and it cannot change them. There are two locks:
# 1. This list: plan, validate, state list.
# 2. The door to Docker. AI gets a door that only answers questions. The door itself refuses every change.
cd "$(dirname "$0")/live" || exit 1
case "$*" in
  plan|validate) set -- "$1" -no-color ;;
  "state list") ;;
  "test the second lock") set -- apply -auto-approve -no-color ;;      # only for Step 9 of the lab
  *) echo "Not allowed: $*"; echo "AI may use only: plan, validate, state list"; exit 1 ;;
esac
case "$1" in plan|apply) set -- "$@" -lock=false ;; esac
docker network inspect quickcart-look >/dev/null 2>&1 || docker network create quickcart-look >/dev/null
if [ -z "$(docker ps -q --filter name=quickcart-look)" ]; then
  docker run -d --rm --quiet --name quickcart-look --network quickcart-look -e POST=0 -e CONTAINERS=1 -e IMAGES=1 -e NETWORKS=1 -e VOLUMES=1 -e INFO=1 \
    -v /var/run/docker.sock:/var/run/docker.sock:ro tecnativa/docker-socket-proxy:latest >/dev/null || exit 1
  sleep 3
fi
docker run --rm --quiet --network quickcart-look -e DOCKER_HOST=tcp://quickcart-look:2375 -v "$PWD:/work:ro" -w /work hashicorp/terraform:1.17.3 "$@" 2>&1
