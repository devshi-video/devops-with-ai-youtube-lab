"""Customers, stock and orders. They are kept in PostgreSQL, a database program that runs on its own.

The shop opens a connection for each question. So the shop can start even if the database is not there yet.
"""
from datetime import datetime, timedelta, timezone

import psycopg
from itsdangerous import BadData, URLSafeTimedSerializer
from psycopg.rows import dict_row
from psycopg.types.json import Jsonb
from werkzeug.security import check_password_hash, generate_password_hash

import settings

INDIA = timezone(timedelta(hours=5, minutes=30))
DELIVERY_DAYS = 2
LOGIN_SECONDS = 7 * 24 * 3600
ADDRESS = f"{settings.DB_HOST}:{settings.DB_PORT}"

class SoldOut(Exception):
    """Not enough pieces are left. The text is for the customer."""

def connect():
    """Logs in to the database. Leaving the "with" block saves everything, or nothing if there was an error."""
    return psycopg.connect(host=settings.DB_HOST, port=settings.DB_PORT, dbname=settings.DB_NAME, user=settings.DB_USER,
                           password=settings.DB_PASSWORD, connect_timeout=3, row_factory=dict_row)

def reason(problem):
    """One short line for the log."""
    text = " ".join(str(problem).split())
    for words in ("Connection refused", "password authentication failed", "no password supplied", "timeout expired", "the database system is starting up"):
        if words in text: return words
    if "resolve" in text or "Name or service not known" in text: return f"nobody here is called {settings.DB_HOST}"
    return text[:200]

def pieces(product):
    """How many pieces are left."""
    with connect() as db: return db.execute("SELECT pieces FROM stock WHERE product = %s", (product,)).fetchone()["pieces"]

def check_stock(cart):
    for product, quantity in cart.items():
        left = pieces(product)
        if left < quantity: raise SoldOut(f"Sorry, only {left} left of: {product.replace('_', ' ')}. Please change your cart.")

def signer(purpose="login"):
    """Signs a login or a payment, so that nobody can invent one."""
    with connect() as db: return URLSafeTimedSerializer(db.execute("SELECT value FROM secrets WHERE name = 'login'").fetchone()["value"], salt=purpose)

def sign_up(username, name, password):
    """Returns False if the user name is already taken. Only the hash of the password is saved."""
    with connect() as db:
        return db.execute("INSERT INTO customers VALUES (%s, %s, %s) ON CONFLICT DO NOTHING", (username, name, generate_password_hash(password))).rowcount == 1

def log_in(username, password):
    """Returns a login token, or None if the name or the password is wrong."""
    with connect() as db: customer = db.execute("SELECT * FROM customers WHERE username = %s", (username,)).fetchone()
    if not customer or not check_password_hash(customer["password_hash"], password): return None
    return signer().dumps(username)

def who_is(token):
    if not token: return None
    try: username = signer().loads(token, max_age=LOGIN_SECONDS)
    except BadData: return None
    with connect() as db: return db.execute("SELECT username, name FROM customers WHERE username = %s", (username,)).fetchone()

def save_order(username, items, total, address, paid_with, payment, gift_note=None):
    """Saves the order and takes the pieces out of the stock: both, or nothing.
    One payment makes one order. If the same payment comes twice, the customer gets the first order again."""
    today = datetime.now(INDIA).date()
    with connect() as db:
        old = db.execute("SELECT number FROM orders WHERE payment = %s", (payment,)).fetchone()
        if not old:
            for item in sorted(items, key=lambda item: item["id"]):
                taken = db.execute("UPDATE stock SET pieces = pieces - %s WHERE product = %s AND pieces >= %s", (item["quantity"], item["id"], item["quantity"]))
                if taken.rowcount != 1: raise SoldOut(f"Sorry, somebody was faster. Not enough left of: {item['id'].replace('_', ' ')}.")
            old = db.execute("INSERT INTO orders (username, items, total, address, paid_with, placed_on, delivery_on, payment, gift_note) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s) RETURNING number",
                             (username, Jsonb(items), total, Jsonb(address), paid_with, today, today + timedelta(days=DELIVERY_DAYS), payment, gift_note)).fetchone()
    return next(order for order in orders_of(username) if order["number"] == old["number"])

def orders_of(username):
    """The newest order comes first."""
    with connect() as db: rows = db.execute("SELECT * FROM orders WHERE username = %s ORDER BY number DESC", (username,)).fetchall()
    return [{**row, "placed_on": row["placed_on"].isoformat(), "delivery_on": row["delivery_on"].isoformat()} for row in rows]
