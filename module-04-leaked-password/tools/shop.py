"""The QuickCart shop. It keeps customers and orders in the database, and needs the database password to start."""
import json, os, sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

import database
import settings

PORT = int(os.environ.get("PORT", 8001))          # the live store uses 8000, the copy on your laptop uses 8001
PAGE = Path(__file__).with_name("shop.html").read_text(encoding="utf-8")
if PORT != 8000: PAGE = PAGE.replace("<b>QuickCart</b>", "<b>QuickCart (my laptop)</b>")
DATABASE_PAGE = """<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>QuickCart database</title>
<style>body{font:18px/1.5 system-ui,sans-serif;color:#1c2733;max-width:560px;margin:40px auto;padding:0 20px}h1{color:#0b4f6c;font-size:26px}
input,button{font:inherit;padding:9px 14px;border-radius:8px;border:1px solid #8795a1}button{background:#0b4f6c;color:#fff;font-weight:600;border:0;cursor:pointer}
#result{white-space:pre-line;margin-top:20px;padding:14px;border-radius:8px;border:2px solid}#result:empty{display:none}#result.bad{background:#fdecea;border-color:#c62828}#result.open{background:#fff8e8;border-color:#d9822b}</style>
<h1>QuickCart database</h1><p>Only for Meera and Sunita.</p>
<form><label>Password <input id="password" autocomplete="off"></label> <button>Open</button></form><div id="result" role="alert"></div>
<script>document.querySelector("form").addEventListener("submit", async event => {
  event.preventDefault(); const box = document.getElementById("result");
  const answer = await fetch("database", { method: "POST", body: document.getElementById("password").value.trim() });
  box.className = answer.ok ? "open" : "bad"; box.textContent = await answer.text();
});</script></html>"""

class Shop(BaseHTTPRequestHandler):
    def answer(self, code, text, kind="plain"):
        body = (text + "\n").encode()
        self.send_response(code); self.send_header("Content-Type", f"text/{kind}; charset=utf-8"); self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def do_GET(self):
        path = self.path.split("?")[0]
        if path == "/database": return self.answer(200, DATABASE_PAGE, "html")
        if path != "/": return self.answer(404, "This page does not exist.")
        if "text/html" in self.headers.get("Accept", ""): return self.answer(200, PAGE, "html")      # a browser
        self.answer(200, "QuickCart is open. Notebook: ₹65")                                         # curl
    def body(self):
        """What the browser sent. A proxy, as in a codespace, may send it in pieces ("chunked")."""
        if "chunked" not in self.headers.get("Transfer-Encoding", "").lower(): return self.rfile.read(int(self.headers.get("Content-Length") or 0))
        data = b""
        while size := int(self.rfile.readline().split(b";")[0].strip() or b"0", 16): data += self.rfile.read(size); self.rfile.readline()
        return data
    def do_POST(self):
        body = self.body().decode(errors="replace")
        if self.path == "/database":
            if not body.strip(): return self.answer(400, "The box is empty. Type a password first.")
            try: customers = database.connect(body)
            except SystemExit: return self.answer(403, "Wrong password.")
            return self.answer(200, f"Open. {len(customers)} customers:\n" + "\n".join(customers))
        if self.path != "/order": return self.answer(404, "This page does not exist.")
        try:
            cart = {str(item): int(qty) for item, qty in (json.loads(body) if body else {"notebook": 1}).items()}
            if not cart or min(cart.values()) < 1: raise ValueError
        except (ValueError, TypeError, AttributeError): return self.answer(400, "This order is not complete.")
        try: database.save_order(settings.PASSWORD, cart)
        except SystemExit: return self.answer(500, "Sorry, we could not save your order.")
        self.answer(200, "Order saved. Thank you!")
    def log_message(self, *args): pass

customers = database.connect(settings.PASSWORD)   # stops here if the password is wrong
print(f"QuickCart is open. Customers in the database: {len(customers)}")
if "--check" in sys.argv: sys.exit(0)
name, domain = os.environ.get("CODESPACE_NAME"), os.environ.get("GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN", "app.github.dev")
print("Visit it in your browser: ", f"https://{name}-{PORT}.{domain}" if name else f"http://localhost:{PORT}")
print("Press Ctrl+C to close it.", flush=True)
try: ThreadingHTTPServer(("", PORT), Shop).serve_forever()
except KeyboardInterrupt: print("\nThe shop is closed.")
