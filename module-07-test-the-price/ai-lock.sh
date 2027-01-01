#!/usr/bin/env bash
# The lock for branches that AI worked on. AI may do only two things:
#   1. change files of the shop         shop/NAME.py
#   2. add NEW tests                    tests/test_NAME.py
# Everything else stops the pipeline: changing or deleting our tests, the pipeline, or this lock.
# Use it in the folder module-07-test-the-price: ./ai-lock.sh main
here=$(git rev-parse --show-prefix)
start=$(git merge-base "${1:-main}" HEAD) || exit 1
not_allowed=$(git diff --name-status --no-renames "$start" HEAD | grep -vE "^M	${here}shop/[a-z_]+\.py$|^A	${here}tests/test_[a-z_]+\.py$")
[ -z "$not_allowed" ] && { echo "OK. AI changed only the shop, or added new tests."; exit 0; }
echo "STOP. AI may not change these files (M = changed, D = deleted, A = new):"; echo "$not_allowed"
exit 1
