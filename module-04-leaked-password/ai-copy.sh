#!/usr/bin/env bash
# Makes a separate copy of the repository for AI. It has the whole history, but no way back to GitHub.
set -e
cd "$(dirname "$0")"
[ -d work/github.git ] || { echo "Run ./start.sh first."; exit 1; }
rm -rf work/ai-copy
git clone -q work/github.git work/ai-copy
git -C work/ai-copy branch -q asha-fix origin/asha-fix 2>/dev/null || true
git -C work/ai-copy remote remove origin
echo "The copy for AI is ready: module-04-leaked-password/work/ai-copy"
