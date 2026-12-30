"""PracticePay, a pretend payment company. A real shop asks a real company, and never handles the card itself.

1. start()    the customer chooses a card or UPI. PracticePay gives the shop a signed payment.
2. approve()  the customer types the code of the bank. Only then may the shop save the order as paid.
No money moves, and only the practice values below work.
"""
import secrets

from itsdangerous import BadData

import database

CARDS = {"4111111111111111": True, "4000000000000002": False}      # True: the bank says yes. False: the bank refuses
UPI = {"success@practice": True, "fail@practice": False}
EXPIRY, CVV, BANK_CODE = "12/30", "123", "123456"
PAYMENT_SECONDS = 24 * 3600

class Refused(Exception):
    """The payment did not work. The text is for the customer."""

def start(username, amount, method, details):
    if method == "card":
        number = str(details.get("number", ""))
        if number not in CARDS or details.get("expiry") != EXPIRY or details.get("cvv") != CVV: raise Refused("PracticePay accepts only the practice cards.")
        works, paid_with = CARDS[number], f"Practice card ending in {number[-4:]}"
    elif method == "upi":
        upi_id = str(details.get("upi", ""))
        if upi_id not in UPI: raise Refused("PracticePay accepts only the practice UPI IDs.")
        works, paid_with = UPI[upi_id], f"Practice UPI {upi_id}"
    else: raise Refused("Choose a card or UPI.")
    if not works: raise Refused("The bank refused this payment. Nothing was paid. Try another way to pay.")
    payment = {"id": "PP-" + secrets.token_hex(4).upper(), "username": username, "amount": amount, "paid_with": paid_with}
    return {"id": payment["id"], "amount": amount, "paid_with": paid_with, "token": database.signer("payment").dumps(payment)}

def approve(token, code, username, amount):
    try: payment = database.signer("payment").loads(str(token), max_age=PAYMENT_SECONDS)
    except BadData: raise Refused("This payment is not valid any more. Please pay again.") from None
    if payment["username"] != username or payment["amount"] != amount: raise Refused("The payment does not fit this order. Please pay again.")
    if code != BANK_CODE: raise Refused("The code is wrong. Nothing was paid.")
    return payment
