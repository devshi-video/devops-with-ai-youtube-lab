"""The QuickCart shop. It runs on port 8000 and keeps its files in /srv/quickcart."""
import json, threading, time
from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HOME = Path("/srv/quickcart")
PAGE = Path(__file__).with_name("shop.html").read_text(encoding="utf-8")
PRICES = {"notebook": 65, "pen": 10, "pencil": 5, "eraser": 8, "ruler": 15, "marker": 25}      # the same prices are in shop.html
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
    def answer(self, code, text, kind="plain"):
        body = (text + "\n").encode()
        self.send_response(code); self.send_header("Content-Type", f"text/{kind}; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def do_GET(self):
        if self.path.split("?")[0] != "/": return self.answer(404, "This page does not exist.")
        if "text/html" in self.headers.get("Accept", ""): return self.answer(200, PAGE, "html")      # a browser
        self.answer(200, "QuickCart is open. Notebook: ₹65")                                         # curl
    def body(self):
        """What the browser sent. A proxy, as in a codespace, may send it in pieces ("chunked")."""
        if "chunked" not in self.headers.get("Transfer-Encoding", "").lower(): return self.rfile.read(int(self.headers.get("Content-Length") or 0))
        data = b""
        while size := int(self.rfile.readline().split(b";")[0].strip() or b"0", 16): data += self.rfile.read(size); self.rfile.readline()
        return data
    def do_POST(self):
        body = self.body()
        try:
            cart = json.loads(body) if body else {"notebook": 1}                                     # curl sends no cart
            order = "".join(f"{now()},{item},{int(qty)},{PRICES[item] * int(qty)}\n" for item, qty in cart.items())
            if not order or min(map(int, cart.values())) < 1: raise ValueError
        except (ValueError, KeyError, TypeError, AttributeError): return self.answer(400, "This order is not complete.")
        try:
            with open(HOME / "data/orders.csv", "a") as f: f.write(order)
        except OSError as error:
            app_log(f"ERROR could not save order: {error.strerror}")
            return self.answer(500, "Sorry, we could not save your order.")
        self.answer(200, "Order saved. Thank you!")
    def log_message(self, *args): pass

threading.Thread(target=visitors, daemon=True).start()
app_log(f"INFO shop started, debug is {'on' if DEBUG else 'off'}")
ThreadingHTTPServer(("", 8000), Shop).serve_forever()
