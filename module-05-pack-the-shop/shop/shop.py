"""The QuickCart shop, on port 8000. Press Ctrl+C to close it."""
import getpass
import json
import os
import platform
from pathlib import Path

from flask import Flask, request

import prices

password = os.environ["DB_PASSWORD"]          # a setting, not a part of the code (Module 4)
app = Flask(__name__)
PRICES = {name.lower(): price for name, price in vars(prices).items() if name.isupper()}
PAGE = Path(__file__).with_name("shop.html").read_text(encoding="utf-8")
PAGE = PAGE.replace("/*PRICES*/{}", json.dumps(PRICES)).replace("<!--ABOUT-->", f"Python {platform.python_version()}, user {getpass.getuser()}")

def text(message, code=200):
    return message + "\n", code, {"Content-Type": "text/plain; charset=utf-8"}

@app.get("/")
def home():
    if "text/html" in request.headers.get("Accept", ""): return PAGE                    # a browser
    return text(f"QuickCart is open. Notebook: ₹{prices.NOTEBOOK}, Pen: ₹{prices.PEN}")   # curl

@app.post("/order")
def order():
    cart = request.get_json(silent=True) or {"notebook": 1}
    try:
        lines = [f"{item} x {int(qty)} = {PRICES[item] * int(qty)} rupees" for item, qty in cart.items()]
        if min(int(qty) for qty in cart.values()) < 1: raise ValueError
    except (AttributeError, KeyError, TypeError, ValueError):
        return text("This order is not complete.", 400)
    with open("/tmp/orders.txt", "a") as f: f.write("\n".join(lines) + "\n")               # only inside the box. A real database comes in Module 6
    print("New order:", ", ".join(lines), flush=True)
    return text("Order saved. Thank you!")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)        # 0.0.0.0 means: also accept visitors from outside the box
