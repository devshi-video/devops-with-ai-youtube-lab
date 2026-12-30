#!/usr/bin/env python3
"""Places one test order as Shreya, like a customer in the browser. Teams use such a test to see if checkout works."""
import json
import os
import sys
import urllib.error
import urllib.request

SHOP = os.environ.get("SHOP", "http://localhost:8000")

def post(path, data, cookie=""):
    request = urllib.request.Request(SHOP + path, json.dumps(data).encode(), {"Content-Type": "application/json", "Cookie": cookie})
    return urllib.request.urlopen(request, timeout=20)

try:
    cookie = post("/api/login", {"username": "shreya", "password": "test"}).headers["Set-Cookie"].split(";")[0]
    cart = {"notebook": 1}
    payment = json.load(post("/api/payments", {"cart": cart, "method": "card", "details": {"number": "4111111111111111", "expiry": "12/30", "cvv": "123"}}, cookie))["payment"]
    order = json.load(post("/api/orders", {
        "cart": cart, "payment": payment["token"], "code": "123456",
        "address": {"name": "Shreya", "phone": "9000000000", "street": "12 Practice Road", "city": "Bengaluru", "pin": "560001"}}, cookie))["order"]
    print(f"Order placed! Number QC-{order['number']}, delivery on {order['delivery_on']}")
except urllib.error.HTTPError as problem:
    sys.exit(f"{json.load(problem)['error']} (Error {problem.code})")
except OSError:
    sys.exit("The shop does not answer.")
