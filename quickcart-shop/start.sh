#!/usr/bin/env bash
# Starts the QuickCart shop on port 8000. Press Ctrl+C to close it.
cd "$(dirname "$0")" || exit 1
[ -f .venv/bin/activate ] && . .venv/bin/activate
if ! python3 -c 'import flask' 2>/dev/null; then
  echo "Installing what the shop needs. This happens only once."
  python3 -m venv .venv && . .venv/bin/activate && pip install -q -r requirements.txt || exit 1
fi
exec python3 -B shop.py
