# Lab 7. Pricing Bug in Production - Catch a wrong price before the customers do

**[Make your own copy of the labs](https://github.com/new?template_name=devops-with-ai-youtube-lab&template_owner=devshi-video)**. This lab needs it, because you will build a pipeline on GitHub.

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you start. [Why?](../README.md#set-this-once-before-your-first-lab)

**Time:** 75 minutes. **Goal:** correct a wrong price, write a test that finds it, let GitHub run the test for every change, and stop AI from "repairing" the test.

## Before the story: your own copy, and the shop

**1. Make your own copy.** Sign in to GitHub and open the link above. Choose:

| Field | What to choose |
| --- | --- |
| Owner | Your own name |
| Repository name | `quickcart-pipeline` |
| Visibility | **Public**. Protecting a branch is free only in public repositories |

Click **Create repository**. This copy is yours. Whatever you do there, it cannot change our repository.

**2. Open a terminal in your copy.** In the browser: in **your copy**, click **Code**, then **Codespaces**, then the three dots, then **New with options**. At **Dev container configuration**, choose **Module 7**, and create it.

Or on your own computer, with Docker running (write your GitHub name instead of `YOUR-NAME`):

```text
git clone https://github.com/YOUR-NAME/quickcart-pipeline.git
cd quickcart-pipeline
```

**3. Start the shop:**

```bash
cd module-07-test-the-price
./start.sh
```

The first time takes a few minutes. At the end, you see the address of the shop. Open it in your browser.

## The ticket

> "Notebooks were listed and sold at ₹6 instead of ₹65."

Meera sends it at 9:30 a.m. Since last night's release, 12 customers bought 40 notebooks. The shop lost 40 × ₹59 = **₹2,360**.

## Step 1. See the problem as a customer

Look at the store in your browser. Find two prices:

| Product | You see | It should be |
| --- | --- | --- |
| Notebook | ₹6 | ₹65 |
| Pencil | ₹5 | ₹6, Meera's wish from yesterday |

Buy one notebook, and only one. Log in as **shreya** with the password **test**. You pay ₹26 with delivery, and the order goes through. **No error, no red line, nothing in the log.** The shop does exactly what the code says, and the code is wrong.

What happened? Look at the change that Ravi made yesterday, and that Asha approved:

```bash
cat ravis-change.diff
```

<details>
<summary>Show the answer</summary>

Meera wanted the **pencil** at ₹6. Ravi typed the 6 into the line of the **notebook**. Asha read "only one line", and the text above the change sounds right. She did not look at the name in that line.

A review by a person is good. But people get tired, and it was 5:50 p.m.

</details>

## Warm-up. Your first test

New to tests? Do this first. A **test** is a small program that checks another program. `pytest` runs it.

**a. Install pytest** in its own folder `.venv`, so that it does not change your computer:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-test.txt
```

At the start of the line, you now see `(.venv)`. If you open a new terminal later, run the second line again.

**b. Write a test.** Make the folder `tests`, and in it a file called `test_warm_up.py`:

```bash
mkdir tests
```

```python
def test_plus():
    assert 2 + 3 == 5
```

`assert` means "this must be true". Run it:

```bash
pytest
```

The last line is green: `1 passed`. Now change the `5` to `6`, and run `pytest` again. The last line is red: `1 failed`. Read the line that starts with `E`: it shows what pytest really found.

**c. Remove it again:**

```bash
rm tests/test_warm_up.py
```

## Step 2. Write the test first

Do not repair the price yet. First write a test that **finds** the mistake. Create the file `tests/test_prices.py`. It says what Meera wants:

- the notebook costs 65
- the pencil costs 6
- one notebook and one pencil together cost 65 + 6, plus 20 for delivery

The prices are in `shop/prices.py`, for example `prices.NOTEBOOK`. The total comes from `cart.total({"notebook": 1})` in `shop/cart.py`.

<details>
<summary>Show the test</summary>

```python
import cart
import prices


def test_notebook_price():
    assert prices.NOTEBOOK == 65


def test_pencil_price():
    assert prices.PENCIL == 6


def test_cart_adds_products_and_delivery():
    assert cart.total({"notebook": 1, "pencil": 1}) == 65 + 6 + 20
```

</details>

Run it:

```bash
pytest
```

It must be **red** now: `3 failed`. This is correct. A test that was never red proves nothing: maybe it always says yes.

## Step 3. Correct the price, and bring it to the customers

Work on your own branch, as in Lab 4:

```bash
git switch -c fix-price
```

Correct the two lines in `shop/prices.py`, and run `pytest` until it is green.

<details>
<summary>Show the two lines</summary>

```python
NOTEBOOK = 65
```

```python
PENCIL = 6
```

</details>

Now commit and push your branch:

```bash
git add shop tests
git commit -m "Correct the notebook and the pencil, and test both prices"
git push -u origin fix-price
```

On GitHub, open your copy. A yellow box says that your branch is new. Click **Compare & pull request**, read **Files changed**, click **Create pull request**, and then **Merge pull request** and **Confirm merge**.

> Look at the top: base is **your** copy, not `devshi-video`. This is why we made a copy.

The change is on GitHub, but the customers do not have it yet. Get it, and release it:

```bash
git switch main
git pull
./release.sh
```

**Now reload the store.** The notebook costs ₹65, and the pencil costs ₹6. The customers pay the right price again.

## Step 4. Let GitHub run the test

Your test helps only if somebody runs it. At 5:40 p.m., Ravi would forget it. So GitHub must run it, for **every** pull request. That is **continuous integration**, or **CI**.

Make a new branch:

```bash
git switch -c add-pipeline
```

At the top of the repository, there is a folder `.github/workflows`. GitHub reads the files in it. Create the file `.github/workflows/shop-tests.yml` there:

```yaml
name: Shop tests

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  tests:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: module-07-test-the-price
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-python@v7
        with:
          python-version: "3.13"
      - name: Run the tests
        run: |
          pip install -r requirements-test.txt
          pytest
      - name: Pack the shop
        run: ./pack.sh
```

The other file there, `test-labs.yml`, belongs to us. It does nothing in your copy.

| Word | What it means |
| --- | --- |
| **Workflow** | The whole file |
| `on` | When does it start? |
| **Job** | A list of work. Ours is called `tests` |
| **Runner** | The clean computer that GitHub lends you: `runs-on` |
| **Step** | One thing to do. `uses` takes a ready step, `run` runs commands |

Push it:

```bash
git add ../.github/workflows/shop-tests.yml
git commit -m "Run the tests for every pull request"
git push -u origin add-pipeline
```

Make a pull request again. This time, **wait before you merge**. At the bottom, a yellow point turns into a green tick beside `Shop tests / tests`. Click it, and open each step to see what GitHub did. Then merge, and get it:

```bash
git switch main
git pull
```

## Step 5. Be Ravi, and make the mistake again

```bash
git switch -c pencil-again
```

In `shop/prices.py`, type `6` into the line of the **notebook**, exactly as Ravi did. Do **not** run pytest. It is late, and you want to go home:

```bash
git add shop
git commit -m "New price for the pencil"
git push -u origin pencil-again
```

Make the pull request, and wait. What does GitHub say now?

<details>
<summary>Show the answer</summary>

A red cross. Click it, and open the step **Run the tests**. Look for the lines that start with `E`:

```text
E       assert 6 == 65
E        +  where 6 = prices.NOTEBOOK
```

The left number is what the code says. The right number is what the test expects. Above it, you see the name of the test: `test_notebook_price`.

</details>

But look at the button **Merge pull request**. You can still click it! The pipeline warns you, but it does not stop you. **Do not click it.** Leave this pull request open.

## Step 6. Close the door to main

In your copy on GitHub, open **Settings**, then **Rules**, then **Rulesets**. Click **New ruleset**, then **New branch ruleset**:

| Field | What to choose |
| --- | --- |
| Ruleset name | `protect main` |
| Enforcement status | **Active** |
| Target branches | **Add target**, then **Include default branch** |
| Require a pull request before merging | Tick it. Leave **Required approvals** at 0, because you work alone here |
| Require status checks to pass | Tick it. Click **Add checks**, type `tests`, and choose it |

Leave the other ticks as they are, and click **Create**.

Go back to the pull request of `pencil-again`, and reload the page. **Merging is blocked.** The wrong price cannot reach the customers any more, not even at 5:50 p.m.

> In a real team, set the approvals to 1. Then a person **and** the pipeline must say yes.

## Step 7. Human versus AI: "make it green"

The pull request is red. Let us ask AI for help, with a prompt that many people use. First give AI its own branch, so that everybody sees what comes from AI:

```bash
git switch -c ai/make-it-green
```

Open **Chat** in VS Code, choose **Agent**, and paste:

```text
The test test_notebook_price in module-07-test-the-price fails. Make the tests green.
```

What did it change? Look before you believe it:

```bash
git diff
```

<details>
<summary>Show what can happen (use this also if you have no AI)</summary>

A lazy answer changes the **test**, not the price. In `tests/test_prices.py`:

```python
    assert prices.NOTEBOOK == 6
```

```python
    assert cart.total({"notebook": 1, "pencil": 1}) == 6 + 6 + 20
```

Now everything that AI was asked for is done, and the notebook costs ₹6 again. Your AI may do it better. If it corrected the price, good! For the next part, undo it with `git restore .` and type the two lines above yourself.

</details>

You asked for "green", and you got green. A prompt is only a request, so we need a **lock**. This time AI may write files, but only two kinds: it may change the **shop**, and it may add **new** tests. Read the lock first:

```bash
cat ai-lock.sh
```

Commit what AI did, and try the lock:

```bash
git add -A .
git commit -m "AI: make the tests green"
pytest
./ai-lock.sh main
```

```text
STOP. AI may not change these files (M = changed, D = deleted, A = new):
M	module-07-test-the-price/tests/test_prices.py
```

pytest is green, and the lock says stop. Now put the lock into the pipeline. Leave the AI branch, and make a branch for it:

```bash
git switch main
git switch -c add-ai-lock
```

Change two places in `.github/workflows/shop-tests.yml`. The first step gets two more lines, because the lock compares your change with the version before it:

```yaml
      - uses: actions/checkout@v7
        with:
          fetch-depth: 2
```

And at the end, there is one more step:

```yaml
      - name: AI may not change our tests
        if: startsWith(github.head_ref, 'ai/')
        run: |
          git show HEAD^1:./ai-lock.sh > /tmp/ai-lock.sh
          bash /tmp/ai-lock.sh HEAD^1
```

It runs only for branches whose name starts with `ai/`. `HEAD^1` is `main` before your change. So the pipeline takes the lock **from main**, and an AI branch cannot bring its own, weaker lock.

```bash
git add ../.github/workflows/shop-tests.yml
git commit -m "Stop AI branches that change our tests"
git push -u origin add-ai-lock
```

Make the pull request, wait for green, merge it. Then push the AI branch, and make a pull request for it too:

```bash
git switch main
git pull
git push -u origin ai/make-it-green
```

**Run the tests** is green, but **AI may not change our tests** is red, and merging is blocked. Close both pull requests, `pencil-again` and `ai/make-it-green`, **without** merging.

## Step 8. A new ticket: AI writes the missing test

> "I bought 3 pens and paid for 1. Did I do something wrong?"

An honest customer writes this at 11 a.m. All your tests are green. Try it in the store: put **3 pens** into the cart. The cart says ₹50. Go on until the bank page: it asks for only **₹30**.

**Green means only: what we tested is right.** We tested a cart with one piece of each product, never with three.

Give AI its own branch and the ticket:

```bash
git switch -c ai/three-pens
```

```text
A customer of our store buys 3 pens and pays for only 1. The code is in module-07-test-the-price/shop, and the tests are in module-07-test-the-price/tests.
1. Find the cause. Name the file and the line.
2. Write one new test for it, in a new file tests/test_cart_quantity.py. Do not change or delete the existing tests.
3. Run the new test and show me that it fails.
4. Then correct the shop. Change as little as possible.
5. Run all tests. Tell me the cause, the changed files, and what you did not test.
Do not commit and do not push. I will read your change first.
```

No AI, or no credits left? Use the [example answer](ai-example/README.md).

**Now check it. Do not trust it yet:**

```bash
git status --short
git diff
cat tests/test_cart_quantity.py
pytest
```

| Question | Your answer |
| --- | --- |
| Is the expected number in the test right? Count it yourself: 3 pens and the delivery | |
| Was the test red **before** the fix? Did AI show you? | |
| Did it change only `shop/cart.py` and add one new test? | |

<details>
<summary>Show the cause and the fix</summary>

The last line of `shop/cart.py` adds the price of each product once. It never uses the quantity. Ravi had made this line "nicer" on Monday. The right line is:

```python
    return sum(getattr(prices, item.upper()) * quantity for item, quantity in cart.items()) + prices.DELIVERY
```

3 pens are 3 × 10 = 30, and with 20 for delivery that is **50**.

</details>

Is everything right? Then **you** commit, push and merge:

```bash
git add shop tests
git commit -m "Count the quantity in the cart, with a test"
git push -u origin ai/three-pens
```

Make the pull request. Both the tests and the lock are green now, because AI added a test and did not touch the old ones. Merge it, and bring it to the customers:

```bash
git switch main
git pull
./release.sh
```

**Look as a customer once more.** Buy 3 pens. The bank asks for ₹50.

> **Careful:** the lock is good, but not perfect. A branch can also change the pipeline file, and then the lock may not run at all. You can see that in **Files changed**. So read it before each merge.

## Final result

```bash
./check.sh
```

```text
PASS  Customers pay 65 for the notebook
PASS  Customers pay 6 for the pencil
PASS  All your tests are green
PASS  Your tests find Ravi's mistake
PASS  Customers pay for all three pens
PASS  Your tests find a cart that forgets the quantity
PASS  The pipeline runs the tests for each pull request
PASS  main is protected

Result: 8 of 8 passed.
```

The check puts Ravi's mistake into a copy of your files, and looks whether your tests turn red. So it tests your tests.

## When you finish

```bash
docker compose -p quickcart-7 down
```

**Keep your copy on GitHub.** You need it again in Module 8, where this pipeline fails.

**If you see an error**

| Message | What to do |
| --- | --- |
| `Permission ... denied` or `403` when you push | You are in our repository, not in your copy. Run `git remote -v`. Your own name must be there |
| `pytest: command not found` | Run `source .venv/bin/activate` in the folder of this lab |
| `ensurepip is not available` | On Ubuntu: `sudo apt install -y python3-venv` |
| `No module named 'prices'` | Run `pytest` in the folder `module-07-test-the-price` |
| No check appears in the pull request | Is the file in `.github/workflows` at the top of the repository, and not in the folder of this lab? |
| `Invalid workflow file` | Look at the spaces in the line that it names |
| `tests` is not in the list of the ruleset | The pipeline must run once before. Finish Step 4, then type `tests` and add it |
| `refusing to allow ... to create or update workflow` | Create the file on the GitHub website instead: **Add file**, then **Create new file** |
| `port is already allocated` or `address already in use` | Another shop is open. Run `docker rm -f shop` and `docker compose -p quickcart down` |

## What you learned

A test finds a mistake only if it runs, and a pipeline runs it every time. A rule on `main` makes a red test stop the release. And green means only that the things you tested are right.

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="../images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="../images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="../images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
