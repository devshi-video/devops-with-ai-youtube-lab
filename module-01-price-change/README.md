# Lab 1. One missed file breaks the shop

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-01%2Fdevcontainer.json)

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

## Step 4. Fix it and check

Fix the server with **one** command, then run:

```bash
./check.sh
```

## Step 5. Ask AI

Ask any AI assistant twice:

1. `My shop is down. Why?`
2. `My Python shop fails on the server with "ModuleNotFoundError: No module named 'prices'". It works on my laptop. What should I check first?`

Which answer helps more? Did it ask you to **install** a package called prices? That would be wrong, because `prices.py` is our own file.

## Final result

```text
PASS  The shop works and the notebook costs ₹65.
```

Stuck? See [SOLUTION.md](SOLUTION.md).
