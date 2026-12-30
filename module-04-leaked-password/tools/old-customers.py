"""Makes the database of the live store, with three customers who ordered before. All of them are invented."""
import json, os, sys
sys.path.insert(0, os.getcwd())
import database

database.prepare()
OLD = [("anita", "Anita", "98xxxxxx01", "4 Lake Road", "Mysuru", "570001"), ("farhan", "Farhan", "98xxxxxx02", "21 Market Street", "Pune", "411001"), ("lakshmi", "Lakshmi", "98xxxxxx03", "8 Temple Lane", "Chennai", "600001")]
with database.connect() as db, db:
    for username, name, *rest in OLD: db.execute("INSERT INTO customers VALUES (?, ?, 'no login')", (username, name))
for username, name, phone, street, city, pin in OLD:
    database.save_order(username, [{"id": "notebook", "quantity": 1, "price": 65}], 85, dict(name=name, phone=phone, street=street, city=city, pin=pin), "Practice card ending in 1111")
