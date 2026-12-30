"""Customers and orders. They are kept in one file, quickcart.db, with SQLite, which comes with Python."""
import json
import os
import secrets
import sqlite3
from contextlib import closing
from datetime import datetime, timedelta, timezone

from itsdangerous import BadData, URLSafeTimedSerializer
from werkzeug.security import check_password_hash, generate_password_hash

HOME = os.environ.get("QUICKCART_HOME")
FILE = os.environ.get("DATABASE_FILE", f"{HOME}/data/quickcart.db" if HOME else "quickcart.db")
INDIA = timezone(timedelta(hours=5, minutes=30))
DELIVERY_DAYS = 2
LOGIN_SECONDS = 7 * 24 * 3600

TABLES = """
CREATE TABLE IF NOT EXISTS customers (username TEXT PRIMARY KEY, name TEXT NOT NULL, password_hash TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS secrets   (name TEXT PRIMARY KEY, value TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS orders    (number INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT NOT NULL, items TEXT NOT NULL, total INTEGER NOT NULL,
                                      address TEXT NOT NULL, paid_with TEXT NOT NULL, placed_on TEXT NOT NULL, delivery_on TEXT NOT NULL,
                                      payment TEXT UNIQUE);
"""

def connect():
    db = sqlite3.connect(FILE, timeout=10)
    db.row_factory = sqlite3.Row
    return closing(db)

def prepare():
    """Make the tables and the practice customer, if they are not there yet."""
    with connect() as db, db:
        if db.execute("SELECT 1 FROM sqlite_master WHERE name = 'orders'").fetchone(): return
        db.executescript(TABLES)
        db.execute("INSERT INTO customers VALUES (?, ?, ?)", ("shreya", "Shreya", generate_password_hash("test")))
        db.execute("INSERT INTO secrets VALUES ('login', ?)", (secrets.token_hex(32),))
        db.execute("INSERT INTO sqlite_sequence VALUES ('orders', 1000)")       # the first order is number 1001

def signer(purpose="login"):
    """Signs a login or a payment, so that nobody can invent one. Nothing is written to the disk."""
    with connect() as db: return URLSafeTimedSerializer(db.execute("SELECT value FROM secrets WHERE name = 'login'").fetchone()["value"], salt=purpose)

def sign_up(username, name, password):
    """Returns False if the user name is already taken. Only the hash of the password is saved."""
    with connect() as db, db:
        if db.execute("SELECT 1 FROM customers WHERE username = ?", (username,)).fetchone(): return False
        db.execute("INSERT INTO customers VALUES (?, ?, ?)", (username, name, generate_password_hash(password)))
    return True

def log_in(username, password):
    """Returns a login token, or None if the name or the password is wrong."""
    with connect() as db: customer = db.execute("SELECT * FROM customers WHERE username = ?", (username,)).fetchone()
    if not customer or not check_password_hash(customer["password_hash"], password): return None
    return signer().dumps(username)

def who_is(token):
    try: username = signer().loads(token, max_age=LOGIN_SECONDS)
    except BadData: return None
    with connect() as db:
        row = db.execute("SELECT username, name FROM customers WHERE username = ?", (username,)).fetchone()
        return dict(row) if row else None

def save_order(username, items, total, address, paid_with, payment=None):
    """One payment makes one order. If the same payment comes twice, the customer gets the first order again."""
    today = datetime.now(INDIA).date()
    delivery = today + timedelta(days=DELIVERY_DAYS)
    with connect() as db, db:
        old = db.execute("SELECT number FROM orders WHERE payment = ?", (payment,)).fetchone()
        number = old["number"] if old else db.execute("INSERT INTO orders (username, items, total, address, paid_with, placed_on, delivery_on, payment) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
                            (username, json.dumps(items), total, json.dumps(address), paid_with, today.isoformat(), delivery.isoformat(), payment)).lastrowid
    return next(order for order in orders_of(username) if order["number"] == number)

def orders_of(username):
    """The newest order comes first."""
    with connect() as db:
        rows = db.execute("SELECT * FROM orders WHERE username = ? ORDER BY number DESC", (username,)).fetchall()
    return [{**dict(row), "items": json.loads(row["items"]), "address": json.loads(row["address"])} for row in rows]
