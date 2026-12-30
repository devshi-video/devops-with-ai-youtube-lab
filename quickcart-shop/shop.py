"""The QuickCart shop. Start it with ./start.sh, and close it with Ctrl+C."""
import re
import shutil
import sqlite3
from pathlib import Path

from flask import Flask, jsonify, request

import database
import prices
from logs import DEBUG, log
from products import PRODUCTS

app = Flask(__name__)
PAGE = Path(__file__).with_name("shop.html").read_text(encoding="utf-8")
PRICE = {product["id"]: product["price"] for product in PRODUCTS}

# The only card that this practice shop accepts. It is not a real card.
CARD = {"number": "4111111111111111", "expiry": "12/30", "cvv": "123"}

def error(message, code):
    return jsonify(error=message), code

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

@app.post("/api/orders")
def place_order():
    who = customer()
    if not who: return error("Please log in first.", 401)
    data = request.get_json(silent=True) or {}
    try:
        cart = {str(item): int(quantity) for item, quantity in data["cart"].items()}
        items = [{"id": item, "quantity": quantity, "price": PRICE[item]} for item, quantity in cart.items()]
        if not items or not all(1 <= item["quantity"] <= 99 for item in items): raise ValueError
    except (KeyError, TypeError, ValueError, AttributeError): return error("The cart is empty or not correct.", 400)
    try:
        address = {field: str(data["address"][field]).strip()[:120] for field in ("name", "phone", "street", "city", "pin")}
        if not all(address.values()) or not re.fullmatch(r"\d{10}", address["phone"]) or not re.fullmatch(r"\d{6}", address["pin"]): raise ValueError
    except (KeyError, TypeError, ValueError): return error("The address is not complete.", 400)
    if data.get("card") != CARD: return error("Payment refused. This shop accepts only the practice card.", 402)
    total = sum(item["price"] * item["quantity"] for item in items) + prices.DELIVERY      # the server counts, not the browser
    try:
        order = database.save_order(who["username"], items, total, address, "Practice card ending in 1111")
    except sqlite3.Error as problem:
        full = shutil.disk_usage(Path(database.FILE).resolve().parent).free < 65536
        log(f"ERROR could not save order: {'No space left on device' if full else problem}")
        return error("Sorry, we could not save your order.", 500)
    log(f"INFO order {order['number']} saved, {total} rupees")
    return jsonify(order=order), 201

database.prepare()
log(f"INFO shop started, debug is {'on' if DEBUG else 'off'}")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
