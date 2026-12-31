# An example of an AI answer for Lab 7

Use this if you have no AI credits left, or if AI is not available. Your own AI uses other words, and it may make mistakes.

```text
Problem:  A customer buys 3 pens and pays for 1.
Cause:    shop/cart.py, the last line. It adds the price of each product once, and never uses the quantity.
Test:     I added tests/test_cart_quantity.py. It buys 3 pens and expects 3 * 10 + 20 = 50. Before the fix, it failed with 30.
Fix:      sum(getattr(prices, item.upper()) * quantity for item, quantity in cart.items()) + prices.DELIVERY
Changed:  shop/cart.py. New: tests/test_cart_quantity.py. I did not change any other test.
```

To use it: copy the test, and type the fix into the last line of `shop/cart.py` yourself.

```bash
cp ai-example/test_cart_quantity.py tests/
```

Then check it like a real one. Is the calculation in the test right? Look into `shop/prices.py`, and count.
