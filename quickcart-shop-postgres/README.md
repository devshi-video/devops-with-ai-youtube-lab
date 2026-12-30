# The QuickCart shop, with PostgreSQL

From Module 6 on, the shop keeps its customers, stock and orders in **PostgreSQL**. Modules 1 to 5 use the simple shop in [`quickcart-shop`](../quickcart-shop/README.md), and nothing changes there.

This folder holds **only the files that are different**. The other files (`cart.py`, `gateway.py`, `invoice.py`, `logs.py`, `prices.py`, `product_page.py`) come from `quickcart-shop`. The `start.sh` of a lab puts them together.

| File | What is different |
| --- | --- |
| `shop.html` | Everybody can see the store. The login comes only when the customer wants to buy. Each product shows how many pieces are left |
| `shop.py` | One more address, `/api/products/notebook`, which asks the database how many are left |
| `database.py` | Talks to PostgreSQL instead of a file |
| `settings.py` | `DB_HOST`, `DB_PORT` and `DB_PASSWORD` |
| `requirements.txt` | One more library: `psycopg`, which speaks with PostgreSQL |
| `database/01-tables.sql` | Makes the tables, when the database is new and empty |
| `database/02-ai-reader.sql` | A user for AI that can only read |

> **Practice only.** Nothing is sold, and the card is not real. Never type a real card, UPI ID, password or address.
