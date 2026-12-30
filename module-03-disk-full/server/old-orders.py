"""Fills the database with 120 orders from yesterday. With "sum", it prints a fingerprint of them."""
import hashlib, sqlite3, sys
sys.path.insert(0, "/opt/quickcart")
FILE = "/srv/quickcart/data/quickcart.db"
if sys.argv[1:] != ["sum"]:
    import os
    os.environ["DATABASE_FILE"] = FILE
    import database
    database.prepare()
    with database.connect() as db, db:
        db.execute("UPDATE secrets SET value = 'practice-server' WHERE name = 'login'")      # so that a login stays valid on the next practice server
        for n in range(120):
            db.execute("INSERT INTO orders (username, items, total, address, paid_with, placed_on, delivery_on) VALUES (?, ?, 85, ?, 'Practice card ending in 1111', '2026-12-28', '2026-12-30')",
                       (("anita", "farhan", "lakshmi")[n % 3], '[{"id": "notebook", "quantity": 1, "price": 65}]', '{"name": "Practice", "phone": "9000000000", "street": "Practice Road", "city": "Bengaluru", "pin": "560001"}'))
rows = sqlite3.connect(f"file:{FILE}?mode=ro", uri=True).execute("SELECT * FROM orders WHERE number <= 1120 ORDER BY number").fetchall()
print(hashlib.sha256(repr(rows).encode()).hexdigest())
