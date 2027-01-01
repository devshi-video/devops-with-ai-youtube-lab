"""The QuickCart shop, with PostgreSQL. Customers can look around without a login. They log in only to buy."""
import getpass
import logging
import os
import platform
import re
from pathlib import Path

import psycopg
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

@app.errorhandler(psycopg.Error)
def database_problem(problem):
    """The customer gets a short message. The reason goes into the log."""
    log(f"ERROR {request.path}: database at {database.ADDRESS}: {database.reason(problem)}")
    return error("Something went wrong.", 500)

@app.errorhandler(database.SoldOut)
def sold_out(problem):
    return error(str(problem), 409)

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
    """The list comes from product_page.py. It does not need the database."""
    return jsonify(products=product_page.PRODUCTS, delivery=prices.DELIVERY)

@app.get("/api/products/<product>")
def one_product(product):
    """One product with the pieces that are left. This number comes from the database."""
    found = next((p for p in product_page.PRODUCTS if p["id"] == product), None)
    if not found: return error("This product does not exist.", 404)
    return jsonify({**found, "left": database.pieces(product)})

@app.post("/api/signup")
def sign_up():
    data = request.get_json(silent=True) or {}
    username, name, password = str(data.get("username", "")).strip().lower(), str(data.get("name", "")).strip(), str(data.get("password", ""))
    if not re.fullmatch(r"[a-z0-9_]{3,20}", username): return error("The user name needs 3 to 20 letters or numbers, without spaces.", 400)
    if not 1 <= len(name) <= 60: return error("Please fill in your name.", 400)
    if not 6 <= len(password) <= 100: return error("The password needs at least 6 characters.", 400)
    if not database.sign_up(username, name, password): return error("This user name is already taken. Choose another one.", 409)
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
    try: basket = cart.read(data)
    except (KeyError, TypeError, ValueError, AttributeError): return error("The cart is empty or not correct.", 400)
    database.check_stock(basket)
    total = cart.total(basket)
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
    gift_note = str(data["address"].get("gift_note", "")).strip()[:120] or None
    try: payment = gateway.approve(data.get("payment"), data.get("code"), who["username"], total)
    except gateway.Refused as refused: return error(str(refused), 402)
    order = database.save_order(who["username"], invoice.lines(basket), total, address, payment["paid_with"], payment["id"], gift_note)
    log(f"INFO order {order['number']} saved, {total} rupees")
    return jsonify(order=order), 201

log(f"INFO shop started, debug is {'on' if DEBUG else 'off'}")

if __name__ == "__main__":
    logging.getLogger("werkzeug").setLevel(logging.ERROR)      # do not write a line for every visit
    cli.show_server_banner = lambda *_: None
    name, domain = os.environ.get("CODESPACE_NAME"), os.environ.get("GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN", "app.github.dev")
    print(f"QuickCart listens on {HOST}:{settings.PORT}")
    print("Visit it in your browser: ", f"https://{name}-{settings.PORT}.{domain}" if name else f"http://localhost:{settings.PORT}")
    print(f"The database should be at {database.ADDRESS}", flush=True)
    app.run(host=HOST, port=settings.PORT)
