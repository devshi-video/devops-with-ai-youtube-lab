# Solution: Lab 1

**Cause:** `prices.py` was never copied to the server. `product_page.py`, `cart.py` and `invoice.py` all read the price from it, so none of them can start.

**Fix,** from the `module-01-price-change` folder:

```bash
cp ravi-laptop/prices.py server/
./check.sh
```

**Final result:** `PASS  The shop works and the notebook costs ₹65.`

**How DevOps prevents it:** automation packs every file, so nobody has to remember a list.

**Start again:** `rm server/prices.py`
