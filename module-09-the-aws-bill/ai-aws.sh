#!/usr/bin/env bash
# The aws command for AI. It uses the key of the user "ai-reader". This user may only look: see cloud/ai-reader.json
# The lock is not in this file. The cloud itself says no.
docker compose -p quickcart-9 exec -T ai-cli aws "$@" 2>&1
