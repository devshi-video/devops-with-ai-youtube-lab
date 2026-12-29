"""The QuickCart shop. It runs on port 8000 and keeps its files in /srv/quickcart."""
import threading, time
from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HOME = Path("/srv/quickcart")
settings = dict(line.split("=", 1) for line in (HOME / "settings.conf").read_text().splitlines() if "=" in line)
DEBUG = settings.get("DEBUG", "off").strip() == "on"
debug_log = open(HOME / "logs/debug.log", "a") if DEBUG else None     # stays open while the shop runs

def now(): return datetime.now().strftime("%Y-%m-%d %H:%M:%S")

def app_log(text):
    try:
        with open(HOME / "logs/app.log", "a") as f: f.write(f"{now()} {text}\n")
    except OSError: pass                                              # the disk is full, so even this can fail

def debug(text):
    if not debug_log: return
    try:
        debug_log.write(text); debug_log.flush()
    except OSError: pass

def visitors():
    """Pretend customers. With DEBUG on, every visit writes far too much."""
    while True:
        for n in range(40): debug(f"{now()} DEBUG page=/notebook step={n} " + "x" * 400 + "\n")
        time.sleep(1)

class Shop(BaseHTTPRequestHandler):
    def answer(self, code, text):
        body = (text + "\n").encode()
        self.send_response(code); self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def do_GET(self): self.answer(200, "QuickCart is open. Notebook: ₹65")
    def do_POST(self):
        try:
            with open(HOME / "data/orders.csv", "a") as f: f.write(f"{now()},notebook,1,65\n")
        except OSError as error:
            app_log(f"ERROR could not save order: {error.strerror}")
            return self.answer(500, "Sorry, we could not save your order.")
        self.answer(200, "Order saved. Thank you!")
    def log_message(self, *args): pass

threading.Thread(target=visitors, daemon=True).start()
app_log(f"INFO shop started, debug is {'on' if DEBUG else 'off'}")
ThreadingHTTPServer(("", 8000), Shop).serve_forever()
