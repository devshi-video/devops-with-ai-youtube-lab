#!/usr/bin/env bash
# The only commands that AI may use in Lab 5. Every one of them looks, and none of them changes anything.
case "$1" in
  list)   docker ps -a --filter name='^/shop$' ;;
  logs)   docker logs --tail 40 shop 2>&1 ;;
  state)  docker inspect -f 'Status: {{.State.Status}}, exit code: {{.State.ExitCode}}, image: {{.Config.Image}}, ports: {{json .NetworkSettings.Ports}}' shop ;;
  images) docker images quickcart ;;
  files)  docker exec shop ls -l /app ;;
  read)   case "$2" in
            shop.py|settings.py|prices.py|requirements.txt|Dockerfile) docker exec shop cat "/app/$2" ;;
            *) echo "Not allowed. You may read: shop.py, settings.py, prices.py, requirements.txt, Dockerfile"; exit 1 ;;
          esac ;;
  visit)  curl -sS -m 5 http://localhost:8000 ;;
  *)      echo "Not allowed. You may use: list, logs, state, images, files, read <file>, visit"; exit 1 ;;
esac
