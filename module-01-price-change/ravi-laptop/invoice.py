import prices

def bill(count):
    return f"Bill: {count} notebooks = ₹{count * prices.NOTEBOOK}"
