# Used by the labs: makes sure that Python has flask, which the shop needs. In a codespace it is already there.
# On your own computer it goes into the folder .venv of the lab, so nothing else on your computer changes.
if [ -f .venv/bin/activate ]; then . .venv/bin/activate; fi
if ! python3 -c "import flask" 2>/dev/null; then
  echo "Installing what the shop needs. This happens only once."
  python3 -m venv .venv && . .venv/bin/activate && pip install -q flask==3.1.3 "$@" || { echo "This did not work. On Ubuntu, run: sudo apt install -y python3-venv"; exit 1; }
fi
own_computer_note() { [ -z "$VIRTUAL_ENV" ] || printf '\nOn your own computer, type this once in every new terminal:\n  source %s/.venv/bin/activate\n' "$PWD"; }
