# Lab 1. Understanding DevOps and AI's Role - One missed file breaks the shop

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-01%2Fdevcontainer.json)

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you click the button. [Why?](../README.md#set-this-once-before-your-first-lab)

**Time:** 15 minutes. **Goal:** see why "it works on my laptop" is not enough.

## Before the story: get ready

```bash
cd module-01-price-change
./start.sh
```

It makes two folders. `ravi-laptop` is Ravi's computer. `server` is the computer that runs the real shop. It is the same shop as the demo in Module 0, but now with a real server program behind it.

## The ticket

> "The shop is down! It worked on Ravi's laptop."

## Step 1. Open the shop on Ravi's laptop

```bash
cd ravi-laptop
python3 shop.py
```

```text
QuickCart listens on 0.0.0.0:8000
Visit it in your browser:  http://localhost:8000
Log in as shreya, with the password test. Press Ctrl+C to close the shop.
```

Open the address (`Ctrl` + click), and log in as **shreya** with the password **test**. The notebook costs **₹65**. In Module 0, it was ₹60. Ravi's change works.

Go back to the terminal and press `Ctrl+C` to close the shop.

## Step 2. Open the shop on the server

```bash
cd ../server
python3 shop.py
```

It fails. Read the **last line** of the error. Then reload the page in your browser: the shop does not open. This is what the customers see.

## Step 3. Find the cause

Compare the two folders:

```bash
cd ..
ls ravi-laptop server
```

Which file is missing? Why do the other files need it?

(You may also see `__pycache__` and `quickcart.db`. The shop makes them by itself. Ignore them.)

<details>
<summary>Show the answer</summary>

`prices.py` is missing on the server. The files `product_page.py`, `cart.py` and `invoice.py` all read the price from it, so the shop cannot start without it.

</details>

## Step 4. Fix it and check

Copy the missing file from Ravi's laptop to the server. Try to write the command yourself first. The copy command looks like this:

```text
cp <file to copy> <folder to copy it into>
```

<details>
<summary>Show the command</summary>

```bash
cp ravi-laptop/prices.py server/
```

`cp` means copy. This copies `prices.py` from the `ravi-laptop` folder into the `server` folder.

</details>

Now check your fix:

```bash
./check.sh
```

You should see:

```text
PASS  The shop works, and the notebook costs ₹65 on the page, in the cart and on the invoice.
```

## Step 5. Look as a customer

A check by a program is good. Now look yourself, as Shreya:

```bash
cd server
python3 shop.py
```

Reload the page, and log in as **shreya** again. Buy one notebook: add it to the cart, fill in the practice address, pay with **one that works**, and approve with `123456`. Then open **My orders**.

| Where | File | You should see |
| --- | --- | --- |
| Store | `product_page.py` | Notebook ₹65 |
| Cart | `cart.py` | Total ₹85, with ₹20 for delivery |
| My orders, invoice | `invoice.py` | Notebook × 1, ₹65 |

Three files show the price, and all three read it from `prices.py`. Press `Ctrl+C` to close the shop, then run `cd ..` to go back.

**If you see an error**

| Message | What to do |
| --- | --- |
| `No such file or directory` | You are in the wrong folder. Run `pwd`. It should end with `module-01-price-change` |
| `FAIL` again | Run `ls server` and check that `prices.py` is there |
| `No module named 'flask'` | Run `./start.sh` again, and type the line that it shows at the end |
| `Address already in use` | The shop is still open in another terminal. Press `Ctrl+C` there |

## Step 6. Ask AI

Ask any AI assistant twice:

1. `My shop is down. Why?`
2. `My Python shop fails on the server with "ModuleNotFoundError: No module named 'prices'". It works on my laptop. What should I check first?`

Which answer helps more? Did it ask you to **install** a package called prices? That would be wrong, because `prices.py` is our own file.

<details>
<summary>Show what a good AI answer looks like</summary>

The second prompt should get a better answer, because it includes the exact error. A good answer asks you to check whether `prices.py` is on the server. If AI tells you to run `pip install prices`, it is wrong: that would look for somebody else's package on the internet.

</details>

## Do the lab again

```bash
./start.sh
```

## What you learned

"It works on my laptop" only proves that the laptop has every file. DevOps automation copies all the files every time, so nobody has to remember a list.

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="../images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="../images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="../images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
