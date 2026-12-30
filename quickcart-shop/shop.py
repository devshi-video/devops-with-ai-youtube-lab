"""The QuickCart shop. Start it with python3 shop.py, and close it with Ctrl+C."""
import getpass
import logging
import os
import platform
import re
import shutil
import sqlite3
import sys
from pathlib import Path

from flask import Flask, cli, jsonify, request

import cart
import database
import gateway
import invoice
import prices
import product_page
import settings
from logs import DEBUG, log

HOST = "0.0.0.0"      # accept visitors from everywhere. 127.0.0.1 means: only from this machine

app = Flask(__name__)
PAGE = Path(__file__).with_name("shop.html").read_text(encoding="utf-8")
PAGE = PAGE.replace("<!--ABOUT-->", f" Python {platform.python_version()}, user {getpass.getuser()}.")
if settings.PORT != 8000: PAGE = PAGE.replace("Quick<i>Cart</i>", "Quick<i>Cart</i> (my laptop)")

def error(message, code):
    return jsonify(error=message), code

def not_saved(what, problem):
    """The database could not write. Say it to the customer, and write the reason into the log."""
    full = shutil.disk_usage(Path(database.FILE).resolve().parent).free < 65536
    log(f"ERROR could not save {what}: {'No space left on device' if full else problem}")
    return error(f"Sorry, we could not save your {what}.", 500)

def customer():
    return database.who_is(request.cookies.get("login", ""))

@app.get("/")
def home():
    if "text/html" in request.headers.get("Accept", ""): return PAGE, 200, {"Cache-Control": "no-store"}     # a browser
    return f"QuickCart is open. Notebook: ₹{prices.NOTEBOOK}\n", 200, {"Content-Type": "text/plain; charset=utf-8"}   # curl

@app.get("/health")
def health():
    return jsonify(status="ok")

@app.get("/api/products")
def products():
    return jsonify(products=product_page.PRODUCTS, delivery=prices.DELIVERY)

@app.post("/api/signup")
def sign_up():
    data = request.get_json(silent=True) or {}
    username, name, password = str(data.get("username", "")).strip().lower(), str(data.get("name", "")).strip(), str(data.get("password", ""))
    if not re.fullmatch(r"[a-z0-9_]{3,20}", username): return error("The user name needs 3 to 20 letters or numbers, without spaces.", 400)
    if not 1 <= len(name) <= 60: return error("Please fill in your name.", 400)
    if not 6 <= len(password) <= 100: return error("The password needs at least 6 characters.", 400)
    try:
        if not database.sign_up(username, name, password): return error("This user name is already taken. Choose another one.", 409)
    except sqlite3.Error as problem: return not_saved("account", problem)
    log(f"INFO new customer {username}")
    return login()

@app.post("/api/login")
def login():
    data = request.get_json(silent=True) or {}
    token = database.log_in(str(data.get("username", "")).strip().lower(), str(data.get("password", "")))
    if not token: return error("The user name or the password is wrong.", 401)
    answer = jsonify(customer=database.who_is(token))
    answer.set_cookie("login", token, httponly=True, samesite="Lax", max_age=database.LOGIN_SECONDS)
    return answer

@app.post("/api/logout")
def logout():
    answer = jsonify(done=True)
    answer.delete_cookie("login")
    return answer

@app.get("/api/me")
def me():
    return jsonify(customer=customer())

@app.get("/api/orders")
def my_orders():
    who = customer()
    if not who: return error("Please log in first.", 401)
    return jsonify(orders=database.orders_of(who["username"]))

@app.post("/api/payments")
def start_payment():
    who = customer()
    if not who: return error("Please log in first.", 401)
    data = request.get_json(silent=True) or {}
    try: total = cart.total(cart.read(data))
    except (KeyError, TypeError, ValueError, AttributeError): return error("The cart is empty or not correct.", 400)
    details = data.get("details") if isinstance(data.get("details"), dict) else {}
    try: return jsonify(payment=gateway.start(who["username"], total, data.get("method"), details)), 201
    except gateway.Refused as refused: return error(str(refused), 402)

@app.post("/api/orders")
def place_order():
    who = customer()
    if not who: return error("Please log in first.", 401)
    data = request.get_json(silent=True) or {}
    try: basket = cart.read(data)
    except (KeyError, TypeError, ValueError, AttributeError): return error("The cart is empty or not correct.", 400)
    total = cart.total(basket)
    try:
        address = {field: str(data["address"][field]).strip()[:120] for field in ("name", "phone", "street", "city", "pin")}
        if not all(address.values()) or not re.fullmatch(r"\d{10}", address["phone"]) or not re.fullmatch(r"\d{6}", address["pin"]): raise ValueError
    except (KeyError, TypeError, ValueError): return error("The address is not complete.", 400)
    try: payment = gateway.approve(data.get("payment"), data.get("code"), who["username"], total)
    except gateway.Refused as refused: return error(str(refused), 402)
    try: order = database.save_order(who["username"], invoice.lines(basket), total, address, payment["paid_with"], payment["id"])
    except sqlite3.Error as problem: return not_saved("order", problem)
    log(f"INFO order {order['number']} saved, {total} rupees")
    return jsonify(order=order), 201

DATABASE_PAGE = """<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>QuickCart database</title>
<style>body{font:18px/1.5 system-ui,sans-serif;color:#1c2733;max-width:720px;margin:40px auto;padding:0 20px}h1{color:#0b4f6c;font-size:26px}
input,button{font:inherit;padding:9px 14px;border-radius:8px;border:1px solid #8795a1}button{background:#0b4f6c;color:#fff;font-weight:600;border:0;cursor:pointer}
#result{white-space:pre-line;margin-top:20px;padding:14px;border-radius:8px;border:2px solid}#result:empty{display:none}#result.bad{background:#fdecea;border-color:#c62828}#result.open{background:#fff8e8;border-color:#d9822b}</style>
<h1>QuickCart database</h1><p>Only for Meera and Sunita.</p>
<form><label>Password <input id="password" autocomplete="off"></label> <button>Open</button></form><div id="result" role="alert"></div>
<script>document.querySelector("form").addEventListener("submit", async event => {
  event.preventDefault(); const box = document.getElementById("result");
  const answer = await fetch("database", { method: "POST", body: document.getElementById("password").value.trim() });
  box.className = answer.ok ? "open" : "bad"; box.textContent = await answer.text();
});</script></html>"""

@app.route("/database", methods=["GET", "POST"])
def database_page():
    """Meera and Sunita can look at the customers here. It exists only if the database has a password."""
    if not database.has_password(): return error("This page does not exist.", 404)
    if request.method == "GET": return DATABASE_PAGE
    plain = {"Content-Type": "text/plain; charset=utf-8"}
    password = request.get_data(as_text=True)
    if not password.strip(): return "The box is empty. Type a password first.\n", 400, plain
    try: customers = database.all_customers(password)
    except database.WrongPassword: return "Wrong password.\n", 403, plain
    return f"Open. {len(customers)} customers:\n" + "\n".join(customers) + "\n", 200, plain

try: database.prepare()
except database.WrongPassword: sys.exit("DatabaseError: wrong password")
if "--check" in sys.argv: sys.exit(print("The shop can open its database."))
log(f"INFO shop started, debug is {'on' if DEBUG else 'off'}")

if __name__ == "__main__":
    logging.getLogger("werkzeug").setLevel(logging.ERROR)      # do not write a line for every visit
    cli.show_server_banner = lambda *_: None
    name, domain = os.environ.get("CODESPACE_NAME"), os.environ.get("GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN", "app.github.dev")
    print(f"QuickCart listens on {HOST}:{settings.PORT}")
    print("Visit it in your browser: ", f"https://{name}-{settings.PORT}.{domain}" if name else f"http://localhost:{settings.PORT}")
    print("Log in as shreya, with the password test. Press Ctrl+C to close the shop.", flush=True)
    app.run(host=HOST, port=settings.PORT)
