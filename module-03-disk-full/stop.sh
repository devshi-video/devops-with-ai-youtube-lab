#!/usr/bin/env bash
# Removes the practice server.
docker rm -f quickcart-server >/dev/null 2>&1 && echo "The practice server is removed." || echo "No practice server is running."
