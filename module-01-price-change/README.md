# Lab 1. Understanding DevOps and AI's Role - One missed file breaks the shop

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-01%2Fdevcontainer.json)

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you click the button. [Why?](../README.md#set-this-once-before-your-first-lab)

**Time:** 10 minutes. **Goal:** see why "it works on my laptop" is not enough.

## The ticket

> "The shop is down! It worked on Ravi's laptop."

There are two folders. `ravi-laptop` is Ravi's machine. `server` is the real shop.

## Step 1. Open the shop on Ravi's laptop

```bash
cd module-01-price-change/ravi-laptop
python3 open_shop.py
```

Open port 8000: in a codespace, use the **Ports** tab; on your laptop, go to <http://localhost:8000>. You should see **Notebook: ₹65**. Press `Ctrl+C` to close the shop.

## Step 2. Open the shop on the server

```bash
cd ../server
python3 open_shop.py
```

It fails. Read the **last line** of the error.

## Step 3. Find the cause

Compare the two folders:

```bash
cd ..
ls ravi-laptop server
```

Which file is missing? Why do the other files need it?

(You may also see a folder called `__pycache__`. Python makes it by itself. Ignore it.)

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
PASS  The shop works and the notebook costs ₹65.
```

To see the shop working on the server, run `cd server`, then `python3 open_shop.py`, and open port 8000 again. Press `Ctrl+C` to close it, then run `cd ..` to go back.

**If you see an error**

| Message | What to do |
| --- | --- |
| `No such file or directory` | You are in the wrong folder. Run `pwd`. It should end with `module-01-price-change` |
| `FAIL` again | Run `ls server` and check that `prices.py` is there |
| `Address already in use` | The shop is still open in another terminal. Press `Ctrl+C` there |

## Step 5. Ask AI

Ask any AI assistant twice:

1. `My shop is down. Why?`
2. `My Python shop fails on the server with "ModuleNotFoundError: No module named 'prices'". It works on my laptop. What should I check first?`

Which answer helps more? Did it ask you to **install** a package called prices? That would be wrong, because `prices.py` is our own file.

<details>
<summary>Show what a good AI answer looks like</summary>

The second prompt should get a better answer, because it includes the exact error. A good answer asks you to check whether `prices.py` is on the server. If AI tells you to run `pip install prices`, it is wrong: that would look for somebody else's package on the internet.

</details>

## Do the lab again

This removes the file, so the shop breaks again:

```bash
rm server/prices.py
```

## What you learned

"It works on my laptop" only proves that the laptop has every file. DevOps automation copies all the files every time, so nobody has to remember a list.

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="../images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="../images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="../images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
