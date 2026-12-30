"""The diary of the shop. On a server it goes into files, and on your own computer it appears in the terminal.

The server has a folder for the shop, for example QUICKCART_HOME=/srv/quickcart, with settings.conf, data and logs.
"""
import os
import threading
import time
from datetime import datetime
from pathlib import Path

HOME = Path(os.environ["QUICKCART_HOME"]) if os.environ.get("QUICKCART_HOME") else None
settings = dict(line.split("=", 1) for line in (HOME / "settings.conf").read_text().splitlines() if "=" in line) if HOME else {}
DEBUG = settings.get("DEBUG", "off").strip() == "on"
debug_file = open(HOME / "logs/debug.log", "a") if HOME and DEBUG else None      # stays open while the shop runs

def now(): return datetime.now().strftime("%Y-%m-%d %H:%M:%S")

def log(text):
    if not HOME: return print(now(), text, flush=True)
    try:
        with open(HOME / "logs/app.log", "a") as f: f.write(f"{now()} {text}\n")
    except OSError: pass                 # when the disk is full, even this can fail

def visitors():
    """Pretend visitors. With DEBUG on, every visit writes far too much."""
    while True:
        try:
            for step in range(40): debug_file.write(f"{now()} DEBUG page=/notebook step={step} " + "x" * 400 + "\n")
            debug_file.flush()
        except OSError: pass
        time.sleep(1)

if debug_file: threading.Thread(target=visitors, daemon=True).start()
