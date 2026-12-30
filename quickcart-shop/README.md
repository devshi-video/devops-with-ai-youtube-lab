# The QuickCart shop

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fquickcart-shop%2Fdevcontainer.json)

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you click the button. [Why?](../README.md#set-this-once-before-your-first-lab)

This is the shop of the course. You run it, repair it, and at the end you deploy it yourself.

> **Practice only.** Nothing is sold, and the card is not real. Never type a real card, UPI ID, password or address.

## Start it

```bash
cd quickcart-shop
./start.sh
```

Open the address that it shows. Log in as `shreya` with the password `test`, or press **Create an account**. Then choose a product, fill in the practice address, pay by card or UPI, and approve the payment at the bank. Look at **My orders**. The delivery is expected 2 days after the order.

Press `Ctrl+C` to close the shop. To begin again without orders and new accounts, delete the file `quickcart.db`.

## What is in the folder

| File | What it does |
| --- | --- |
| `shop.html` | The page that the customer sees |
| `shop.py` | The server. It checks the login and the address, and it counts the total |
| `gateway.py` | PracticePay, a pretend payment company with card, UPI and a bank code |
| `product_page.py`, `cart.py`, `invoice.py` | What the shop sells, the total of a cart, and the lines of the bill |
| `prices.py` | All prices, in one place |
| `settings.py` | What can be different on each computer: port, database file and database password |
| `database.py` | Saves customers and orders in `quickcart.db` |
| `logs.py` | Writes down what the shop does, and what goes wrong |
| `test-order.py` | Places one test order from the terminal |
| `requirements.txt` | The library that the shop needs |

## Practice payments

| What you use | What happens |
| --- | --- |
| Card `4111 1111 1111 1111`, 12/30, 123 | The payment works |
| Card `4000 0000 0000 0002`, 12/30, 123 | The bank refuses it |
| UPI `success@practice` | The payment works |
| UPI `fail@practice` | The bank refuses it |
| Bank code | `123456` |

The shop saves only the last four digits of the card, and it never saves the password itself.
