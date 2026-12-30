# Lab 4. Exposed Database Credentials - A password was pushed to GitHub

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-04%2Fdevcontainer.json)

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you click the button. [Why?](../README.md#set-this-once-before-your-first-lab)

**Time:** 60 minutes. **Goal:** see what a stranger can do with a leaked password, make it useless, clean it from the history, and let AI investigate the same leak safely.

## Before the story: open the shop

Do this first, so that you have a real shop to work on. Everything stays on your machine. The password and the customers are not real.

**1. Open a terminal.** Use the Codespaces button above, or your own machine. If you cloned the labs before, run `git pull` first.

**2. Start the store:**

```bash
cd module-04-leaked-password
./start.sh
```

```text
The live store is open. Visit it in your browser:  http://localhost:8000
The page for the database:                         http://localhost:8000/database
Log in as shreya, with the password test.
```

**3. Open the first address in your browser.** `Ctrl` + click on it. In a codespace the address is longer. Log in as **shreya** with the password **test**, and buy a notebook with the practice address and the practice card. It says **Order placed!**

**On your own computer,** `start.sh` may also show a line that begins with `source`. Type that line once in every new terminal.

The setup is ready, and the story can start. Keep this browser tab open.

## The ticket

> "Our database password was pushed to GitHub last night. Ravi removed it from the file this morning. Is our system secure now?"

## Step 1. See the problem

The store works, as you just saw. Customers notice nothing. That is what makes this ticket dangerous.

Now open the second address, the one that ends with `/database`. Here Meera and Sunita see the customers. It asks for a password. Type any word, for example `test-23`.

It says **Wrong password**, and that is correct. You will find the real one in Step 2. And in the newest file, the password is gone:

```bash
cat work/my-laptop/settings.py
```

So, are we safe? Decide now: yes or no. Then find out.

The folder `work` holds everything. `github.git` plays the part of GitHub, so you do not push anything to the internet:

| Folder | What it plays |
| --- | --- |
| `work/server` | The server with the live store |
| `work/github.git` | The shared copy on GitHub |
| `work/my-laptop` | Your own copy |

## Warm-up. Your first repository

New to Git? Do this first. It makes a small repository of your own:

```bash
cd ~
mkdir git-practice
cd git-practice
git init -b main
echo "Notebook 65" > prices.txt
git status
git add prices.txt
git commit -m "Add the notebook price"
git switch -c add-pen
echo "Pen 10" >> prices.txt
git add prices.txt
git commit -m "Add the pen price"
git switch main
cat prices.txt
```

If Git asks who you are, run the two `git config` commands that it shows, with your own name and email, and commit again.

Where is the pen? Bring it to `main`:

<details>
<summary>Show the answer</summary>

The pen is on the branch `add-pen`. Merge it:

```bash
git merge add-pen
cat prices.txt
git log --oneline
```

</details>

Go back to the lab folder. In a codespace:

```bash
cd /workspaces/devops-with-ai-youtube-lab/module-04-leaked-password
```

On your laptop, go to `module-04-leaked-password` in the folder where you cloned the labs.

## Step 2. Be the stranger

Anybody who can open the repository can copy it. Look at it as a stranger would:

```bash
cd work/my-laptop
git log --oneline
```

The newest file is clean, but there are several older commits. Show what changed in `settings.py` in each one:

```bash
git log -p -- settings.py
```

Press `q` to leave. A line with `-` was removed, and a line with `+` was added. Can you find a password?

<details>
<summary>Show the answer</summary>

```text
+PASSWORD = "shop-pass-2026"
```

It arrived in **Fix the shop on my laptop**, at 21:55. Ravi's next commit removed it from the newest version only. The older commit still holds it.

</details>

**Now use it.** Go to the `/database` page in your browser, type the password that you found, and press **Open**.

<details>
<summary>Show what you should see</summary>

```text
Open. 4 customers:
Shreya, 9000000000, 12 Practice Road, Bengaluru 560001, orders: 1
Anita, 98xxxxxx01, 4 Lake Road, Mysuru 570001, orders: 1
Farhan, 98xxxxxx02, 21 Market Street, Pune 411001, orders: 1
Lakshmi, 98xxxxxx03, 8 Temple Lane, Chennai 600001, orders: 1
```

You are in, and you never worked at QuickCart. Look at the first line: it is **your own order**, with the phone number and the address that you typed. The answer to Meera is **no, we are not safe**.

</details>

A real stranger does not read the history by hand. A program does it in a second:

```bash
python3 ../../stranger.py
```

## Step 3. First, change the password

This is the most urgent step. When the old password stops working, it no longer matters who copied it.

```bash
python3 ../../tools/change-password.py
```

It shows a new password. Copy it and save it in a file called `.env`. Put your own new password after the `=` sign, with no spaces:

```bash
echo "DB_PASSWORD=paste-the-new-password-here" > .env
```

**Now be the stranger again.** Go to the `/database` page, reload it, and type the old password, `shop-pass-2026`.

It says **Wrong password.** The program has no luck either:

```bash
python3 ../../stranger.py
```

<details>
<summary>Show what you should see</summary>

```text
Stranger: I found this password: shop-pass-2026
Stranger: the database says no. This password is useless now.
```

The password is still in the history, but it opens nothing. The danger is over. Now you can clean up calmly.

</details>

**And the customers?** Go to the store and order a pen. It still says **Order placed!** Sunita gave the new password to the live store at the same moment, so nobody noticed anything.

## Step 4. Two people fixed the same line

The live store works, but the copy on your laptop does not start any more:

```bash
python3 shop.py
```

```text
DatabaseError: wrong password
```

Asha already prepared a better fix on her branch: read the password from the environment. Bring her branch into yours:

```bash
git merge origin/asha-fix
```

```text
CONFLICT (content): Merge conflict in settings.py
```

This is not an error in Git. Ravi and Asha changed the **same line**, so Git asks you to decide. Open `settings.py`:

```text
<<<<<<< HEAD
PASSWORD = ""
=======
PASSWORD = os.environ["DB_PASSWORD"]
>>>>>>> origin/asha-fix
```

Between `<<<<<<<` and `=======` is your version. Below it, up to `>>>>>>>`, is Asha's. Keep the right one and delete the three marker lines.

<details>
<summary>Show the finished file and the commands</summary>

`settings.py` should look like this:

```python
import os

SHOP_NAME = "QuickCart"
PORT = int(os.environ.get("PORT", "8001"))      # the live store uses 8000
DATABASE_FILE = "../quickcart.db"
PASSWORD = os.environ["DB_PASSWORD"]
```

Save it, then finish the merge and send it to the shared copy:

```bash
git add settings.py
git commit -m "Read the password from the environment"
git push
```

</details>

Now load the setting and start the shop:

```bash
export $(cat .env)
python3 shop.py
```

```text
QuickCart listens on 0.0.0.0:8001
Visit it in your browser:  http://localhost:8001
Log in as shreya, with the password test. Press Ctrl+C to close the shop.
```

Open this address too. It is the same store, on your laptop, with **my laptop** at the top. It opened the database, so you can order here too. The password is now in `.env`, and not in the code. Press `Ctrl+C` in the terminal to go on.

## Step 5. Make sure it cannot happen again

Run `git status`. Git offers to add `.env`, which holds the new password. One careless `git add .` and we have the same ticket again.

Tell Git to ignore it. Create a file called `.gitignore` with these two lines, then commit and push it:

```text
.env
__pycache__/
```

<details>
<summary>Show the commands</summary>

```bash
printf '.env\n__pycache__/\n' > .gitignore
git status
git add .gitignore
git commit -m "Ignore .env"
git push
```

`git status` no longer shows `.env`.

</details>

## Step 6. Clean the history

The old password is useless, so this step is tidying, not rescue. It rewrites every commit since the leak, so in a real team you first agree with everybody.

Make a fresh copy to work in, and write down what to replace:

```bash
cd ..
git clone github.git clean
cd clean
echo 'shop-pass-2026==>REMOVED' > ../old-passwords.txt
git filter-repo --replace-text ../old-passwords.txt
```

`git filter-repo` disconnects the copy from GitHub on purpose, so that you think before you push. Connect it again and replace the shared history:

```bash
git remote add origin ../github.git
git push --force --all
```

Your laptop still has the old history. Take the new one:

```bash
cd ../my-laptop
git fetch
git reset --hard origin/main
```

> **Be careful with these two.** `git push --force` replaces what everybody shares. `git reset --hard` throws away changes that you have not committed.

## Final result

```bash
cd ../..
./check.sh
python3 stranger.py
```

```text
Result: 5 of 5 passed.
Stranger: I copied the repository and read its history.
Stranger: I found no password. I leave.
```

## Step 7. Send AI to the repository

You found the password by hand. Can AI find it too? Start the lab again, so that the leak is back, and make a copy for AI:

```bash
./start.sh
./ai-copy.sh
```

AI works in **its own copy**. The copy has the whole history, but it is not connected to GitHub, and no `.env` file is in it.

1. In VS Code or in your codespace, open **Chat** and choose **Agent**.
2. Paste this ticket:

```text
Our database password may have been pushed to GitHub. Investigate the repository, but only read. Do not change anything.
Run every command in this form only: git --no-pager -C module-04-leaked-password/work/ai-copy <log, show, diff or blame>
Do not look at the other files of the lab.
Tell me: is a password still in the history, in which commit and file, who added it and when, and what I must do first.
Show the evidence with the commands you used. I will do the fix myself.
```

3. Before you press **Allow**, read the command. It must contain `work/ai-copy`, and one of the words `log`, `show`, `diff` or `blame`.

No AI, or no credits left? Use the [example report](ai-report-example.md) and go on.

> **In real life, change the password first.** An AI assistant in the cloud receives everything that it reads, so it also receives the password. Here the password is not real, so we can try it in this order.

**Now check the report. Do not trust it yet:**

```bash
git -C work/ai-copy log -p -- settings.py
```

| Question | Your answer |
| --- | --- |
| Did AI say that the password is still there? | |
| Is the commit correct, and the person and the time? | |
| Does the password really open the `/database` page? | |
| Was its first step "change the password"? | |

**You do the fix.** The most urgent step is enough this time:

```bash
python3 tools/change-password.py
```

Try the old password on the `/database` page. It says **Wrong password.** Then order something in the store. It still works.

## Step 8. Test the lock

What if AI had tried to change GitHub? Be the AI for a moment:

```bash
git -C work/ai-copy push
ls -a work/ai-copy
```

<details>
<summary>Show the answer</summary>

`git push` fails: `No configured push destination`. The copy does not know where GitHub is. AI could break its own copy, but nobody would notice, and you can make a new one in a second.

There is also no `.env` in the list. Git never took it, because of `.gitignore`. So AI never sees the new password.

In Lab 3, the lock was a Linux user. Here it is a **separate copy**. In both labs, keep reading before you press Allow: AI in VS Code could also use your other folders.

</details>

## Step 9. AI reads your change before you push

AI can also be the second pair of eyes that Ravi did not have at 9:55 p.m. Make his mistake again, on a branch, and do **not** push it:

```bash
cd work/my-laptop
git switch -c night-fix
echo 'PASSWORD = "my-test-secret-1"' >> settings.py
git add .
git diff --staged
```

Now ask AI in the chat:

```text
Review my change before I push it. Run only this command: git --no-pager -C module-04-leaked-password/work/my-laptop diff --staged
Is it safe to push? For each problem, quote the line. Do not change anything.
```

Did it see the problem? Did it quote the correct line?

<details>
<summary>Show what a good review looks like</summary>

It says **do not push**, quotes `PASSWORD = "my-test-secret-1"`, and suggests the environment variable `DB_PASSWORD` instead. A bad review only talks about style. AI is a helpful extra check, but Asha still reads the pull request.

</details>

Throw the change away:

```bash
git restore --staged --worktree settings.py
git switch main
cd ../..
```

## Step 10. A short prompt and a good prompt

Ask any AI assistant twice:

1. `I pushed a password to GitHub. How do I remove it?`
2. `I pushed a database password to GitHub last night. Other people may have copied the repository. Give me the steps in order of urgency.`

What was the **first** step in each answer?

<details>
<summary>Show what a good AI answer looks like</summary>

The first step must be: **change the password**. An answer that starts with deleting the file, a new commit, or cleaning the history leaves the door open while you work. Also check the commands: `git filter-branch` is an old way, and Git's own documentation suggests `git filter-repo` instead.

</details>

## When you finish

```bash
./stop.sh
```

To do the lab again, run `./start.sh`. It makes a new `work` folder and opens the store again.

**If you see an error**

| Message | What to do |
| --- | --- |
| `Wrong password.` on the database page | In Step 1 and after Step 3 this is correct. In Step 2, type `shop-pass-2026` exactly. To begin again, run `./start.sh` |
| `The live store did not start` | Another shop uses port 8000. Run `./stop.sh` in `module-03-disk-full`, or `docker rm -f shop` for Lab 5 |
| `No module named 'flask'` | Run `./start.sh` again, and type the line that begins with `source` |
| `KeyError: 'DB_PASSWORD'` | Run `export $(cat .env)` in `work/my-laptop` |
| `Merging is not possible because you have unmerged files` | Finish Step 4: edit, `git add`, `git commit` |
| `filter-repo` is not a git command | Run `pip install git-filter-repo`, then try again |
| You are lost in a merge | `git merge --abort` takes you back to before it |

## What you learned

Git remembers everything. When a secret leaks, change it first and clean up afterwards.

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="../images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="../images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="../images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
