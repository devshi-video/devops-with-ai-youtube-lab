"""The QuickCart shop. Start it with ./start.sh, and close it with Ctrl+C."""
import re
import shutil
import sqlite3
from pathlib import Path

from flask import Flask, jsonify, request

import database
import gateway
import prices
from logs import DEBUG, log
from products import PRODUCTS

app = Flask(__name__)
PAGE = Path(__file__).with_name("shop.html").read_text(encoding="utf-8")
PRICE = {product["id"]: product["price"] for product in PRODUCTS}

def error(message, code):
    return jsonify(error=message), code

def not_saved(what, problem):
    """The database could not write. Say it to the customer, and write the reason into the log."""
    full = shutil.disk_usage(Path(database.FILE).resolve().parent).free < 65536
    log(f"ERROR could not save {what}: {'No space left on device' if full else problem}")
    return error(f"Sorry, we could not save your {what}.", 500)

def read_cart(data):
    """Returns the items and the total. The server counts, not the browser."""
    items = [{"id": str(item), "quantity": int(quantity), "price": PRICE[item]} for item, quantity in data["cart"].items()]
    if not items or not all(1 <= item["quantity"] <= 99 for item in items): raise ValueError
    return items, sum(item["price"] * item["quantity"] for item in items) + prices.DELIVERY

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
    return jsonify(products=PRODUCTS, delivery=prices.DELIVERY)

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
    try: _, total = read_cart(data)
    except (KeyError, TypeError, ValueError, AttributeError): return error("The cart is empty or not correct.", 400)
    details = data.get("details") if isinstance(data.get("details"), dict) else {}
    try: return jsonify(payment=gateway.start(who["username"], total, data.get("method"), details)), 201
    except gateway.Refused as refused: return error(str(refused), 402)

@app.post("/api/orders")
def place_order():
    who = customer()
    if not who: return error("Please log in first.", 401)
    data = request.get_json(silent=True) or {}
    try: items, total = read_cart(data)
    except (KeyError, TypeError, ValueError, AttributeError): return error("The cart is empty or not correct.", 400)
    try:
        address = {field: str(data["address"][field]).strip()[:120] for field in ("name", "phone", "street", "city", "pin")}
        if not all(address.values()) or not re.fullmatch(r"\d{10}", address["phone"]) or not re.fullmatch(r"\d{6}", address["pin"]): raise ValueError
    except (KeyError, TypeError, ValueError): return error("The address is not complete.", 400)
    try: payment = gateway.approve(data.get("payment"), data.get("code"), who["username"], total)
    except gateway.Refused as refused: return error(str(refused), 402)
    try: order = database.save_order(who["username"], items, total, address, payment["paid_with"], payment["id"])
    except sqlite3.Error as problem: return not_saved("order", problem)
    log(f"INFO order {order['number']} saved, {total} rupees")
    return jsonify(order=order), 201

database.prepare()
log(f"INFO shop started, debug is {'on' if DEBUG else 'off'}")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
