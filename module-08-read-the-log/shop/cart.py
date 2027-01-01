"""The cart: checks what the customer chose, and adds up the total. The prices come from prices.py."""
import prices
from product_page import PRODUCTS

KNOWN = {product["id"] for product in PRODUCTS}

def read(data):
    """Returns the cart, for example {"notebook": 2}. Stops with an error if something is wrong in it."""
    cart = {str(item): int(quantity) for item, quantity in data["cart"].items()}
    if not cart or not set(cart) <= KNOWN or not all(1 <= quantity <= 99 for quantity in cart.values()): raise ValueError
    return cart

def total(cart):
    """The server counts, not the browser."""
    return sum(getattr(prices, item.upper()) * quantity for item, quantity in cart.items()) + prices.DELIVERY
