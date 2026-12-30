# The QuickCart shop

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fquickcart-shop%2Fdevcontainer.json)

This is the shop of the course. You run it, repair it, and at the end you deploy it yourself.

> **Practice only.** Nothing is sold, and the card is not real. Never type a real card, password or address.

## Start it

```bash
cd quickcart-shop
./start.sh
```

Open the address that it shows, and log in as `shreya` with the password `test`. Then choose a product, fill in the practice address and the practice card, and look at **My orders**. The delivery is expected 2 days after the order.

Press `Ctrl+C` to close the shop. To begin again without orders, delete the file `quickcart.db`.

## What is in the folder

| File | What it does |
| --- | --- |
| `shop.html` | The page that the customer sees |
| `shop.py` | The server. It checks the login, the address and the card, and it counts the total |
| `products.py`, `prices.py` | What the shop sells, and for how much |
| `database.py` | Saves customers and orders in `quickcart.db` |
| `logs.py` | Writes down what the shop does, and what goes wrong |
| `test-order.py` | Places one test order from the terminal |
| `requirements.txt` | The library that the shop needs |

The shop saves only the last four digits of the card, and it never saves the password itself.
