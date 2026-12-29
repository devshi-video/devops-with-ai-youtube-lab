#!/usr/bin/env bash
# Closes the live store.
"$(dirname "$0")/tools/live.sh" stop && echo "The live store is closed."
