"""Customers, logins and orders. They are kept in one file, quickcart.db, with SQLite, which comes with Python."""
import json
import os
import secrets
import sqlite3
from contextlib import closing
from datetime import datetime, timedelta, timezone

from werkzeug.security import check_password_hash, generate_password_hash

FILE = os.environ.get("DATABASE_FILE", "quickcart.db")
INDIA = timezone(timedelta(hours=5, minutes=30))
DELIVERY_DAYS = 2

TABLES = """
CREATE TABLE IF NOT EXISTS customers (username TEXT PRIMARY KEY, name TEXT NOT NULL, password_hash TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS logins    (token TEXT PRIMARY KEY, username TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS orders    (number INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT NOT NULL, items TEXT NOT NULL, total INTEGER NOT NULL,
                                      address TEXT NOT NULL, paid_with TEXT NOT NULL, placed_on TEXT NOT NULL, delivery_on TEXT NOT NULL);
"""

def connect():
    db = sqlite3.connect(FILE, timeout=10)
    db.row_factory = sqlite3.Row
    return closing(db)

def prepare():
    """Make the tables and the practice customer, if they are not there yet."""
    with connect() as db, db:
        db.executescript(TABLES)
        db.execute("INSERT OR IGNORE INTO customers VALUES (?, ?, ?)", ("shreya", "Shreya", generate_password_hash("test")))
        if not db.execute("SELECT 1 FROM sqlite_sequence WHERE name = 'orders'").fetchone():
            db.execute("INSERT INTO sqlite_sequence VALUES ('orders', 1000)")       # the first order is number 1001

def log_in(username, password):
    """Returns a login token, or None if the name or the password is wrong."""
    with connect() as db, db:
        customer = db.execute("SELECT * FROM customers WHERE username = ?", (username,)).fetchone()
        if not customer or not check_password_hash(customer["password_hash"], password): return None
        token = secrets.token_urlsafe(32)
        db.execute("INSERT INTO logins VALUES (?, ?)", (token, username))
        return token

def log_out(token):
    with connect() as db, db: db.execute("DELETE FROM logins WHERE token = ?", (token,))

def who_is(token):
    with connect() as db:
        row = db.execute("SELECT username, name FROM customers JOIN logins USING (username) WHERE token = ?", (token,)).fetchone()
        return dict(row) if row else None

def save_order(username, items, total, address, paid_with):
    today = datetime.now(INDIA).date()
    delivery = today + timedelta(days=DELIVERY_DAYS)
    with connect() as db, db:
        number = db.execute("INSERT INTO orders (username, items, total, address, paid_with, placed_on, delivery_on) VALUES (?, ?, ?, ?, ?, ?, ?)",
                            (username, json.dumps(items), total, json.dumps(address), paid_with, today.isoformat(), delivery.isoformat())).lastrowid
    return next(order for order in orders_of(username) if order["number"] == number)

def orders_of(username):
    """The newest order comes first."""
    with connect() as db:
        rows = db.execute("SELECT * FROM orders WHERE username = ? ORDER BY number DESC", (username,)).fetchall()
    return [{**dict(row), "items": json.loads(row["items"]), "address": json.loads(row["address"])} for row in rows]
