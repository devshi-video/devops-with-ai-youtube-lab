"""The invoice: one line for each product, as the customer sees it in My orders. The prices come from prices.py."""
import prices

def lines(cart):
    return [{"id": item, "quantity": quantity, "price": getattr(prices, item.upper())} for item, quantity in cart.items()]
