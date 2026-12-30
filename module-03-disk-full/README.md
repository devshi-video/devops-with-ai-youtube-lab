# Lab 3. Server Storage Exhausted - The disk is full

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-03%2Fdevcontainer.json)

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you click the button. [Why?](../README.md#set-this-once-before-your-first-lab)

**Time:** 55 minutes. **Goal:** free the disk without losing a needed file, stop it from filling again, and let AI investigate the same problem safely.

## Before the story: open the shop

Do this first, so that you have a real shop to work on. It runs on a practice server on your machine, with its own very small disk. You cannot break anything real.

**1. Open a terminal.** Use the Codespaces button above, or clone this repository on your laptop. Docker must be running.

**2. Start the shop:**

```bash
cd module-03-disk-full
./start.sh
```

The first time it downloads the ready server. The last lines should look like this:

```text
The shop is open. Visit it in your browser:  http://localhost:8000
Log in as shreya, with the password test.

Ready. You are now on the server as asha. Type exit to leave.
asha@quickcart-server:~$
```

**3. Open the address in your browser.** `Ctrl` + click on it in the terminal. In a codespace the address is longer, and it ends with `app.github.dev`.

Log in as **shreya** with the password **test**, as in Module 0. You should see the store with eight products. The setup is ready, and the story can start. **Keep this browser tab and this terminal open.** You need both until the end.

## The ticket

> "Shoppers can browse the store, yet checkout is completely broken."

You are Asha. Sunita is on leave, so today the server is yours.

## Step 1. See the problem as a customer

Never start with the server. First check what the customer sees. In the browser:

1. Look at the products.
2. Search for `note`.
3. Press **Add to cart**.
4. Open the **Cart**, and continue to the address. Press **Fill in a practice address**.
5. Choose **Card**, press **Fill in one that works**, and press **Pay**.
6. The bank asks for a code. Type `123456`, and press **Approve**.

What works, and what does not?

<details>
<summary>Show the answer</summary>

| What you did | Result |
| --- | --- |
| Log in | Works |
| Search | Works |
| Add to cart | Works |
| Cart and address | Works |
| Payment | Works |
| **Approve, and place the order** | **Sorry, we could not save your order. (Error 500)** |

Meera is right. Error 500 means that something went wrong on the **server**, not in your browser. So that is where we look.

</details>

Shreya filled in everything, and she has no order. Leave this page open. You will press the same button again.

Now go to the terminal. `asha@quickcart-server` tells you who and where you are. You can ask the shop from here too, without a browser:

```bash
curl localhost:8000
test-order
```

The first command opens the shop. `test-order` is a small program of the team. It logs in as Shreya and orders one notebook, and you get the same message as in the browser.

## Warm-up. Your first Linux commands

New to Linux? Do this first. You are in your own home folder, so nothing in the shop can break. Before each command, guess what it will show:

```bash
pwd
mkdir practice
cd practice
echo "hello" > note.txt
cat note.txt
cp note.txt copy.txt
mv copy.txt old.txt
ls -l
rm old.txt
cd ..
```

Which files are in `practice` now?

<details>
<summary>Show the answer</summary>

Only `note.txt`. `cp` made `copy.txt`, `mv` gave it the name `old.txt`, and `rm` deleted it.

</details>

## Step 2. Look around

Go to the shop's folder and list what is there:

```bash
cd /srv/quickcart
ls -l
```

Which folder would hold the shop's messages about errors?

<details>
<summary>Show the answer</summary>

`logs`. A log is the diary of a program: it writes down what it did and what went wrong.

</details>

## Step 3. Read the error

Find only the lines with the word ERROR in `logs/app.log`. The search command looks like this: `grep <word> <file>`

<details>
<summary>Show the command</summary>

```bash
grep ERROR logs/app.log
```

```text
2026-12-29 09:12:03 ERROR could not save order: No space left on device
```

To read the end of any log, use `tail -n 5 logs/app.log`.

</details>

## Step 4. Is the disk really full?

```bash
df -h /srv/quickcart
```

Look at the column **Use%**. It should say `100%`.

## Step 5. What is using the space?

`du` shows how big each folder is. `sort -h` puts the biggest one last:

```bash
du -sh * | sort -h
```

Now look inside the biggest folder. Which file is it?

<details>
<summary>Show the command and the answer</summary>

```bash
du -sh logs/*
```

`logs/debug.log` uses about 49 MB of a 60 MB disk.

Read who turned it on, and why:

```bash
head -n 1 logs/app.log
cat settings.conf
```

Ravi turned on debug to study a slow page, and nobody turned it off.

</details>

## Step 6. Can we just delete it? Look first

Ask which program has this file open:

```bash
sudo lsof logs/debug.log
```

You will see a program called `python3`. That is the shop. **The file is in use.**

Now delete it and see what happens. On this practice server that is safe:

```bash
sudo rm logs/debug.log
df -h /srv/quickcart
```

The file is gone from the list, but the disk is **still 100% full**. Can you say why?

<details>
<summary>Show the answer</summary>

The shop still has the file open. Linux removes the name, but it keeps the space until the program closes the file. See it yourself:

```bash
sudo lsof +L1
```

The line ends with `(deleted)`. The space comes back only when the shop restarts, and a restart closes the shop for a moment.

</details>

## Step 7. Start again and do it the right way

Leave the server and get a new, full one:

```bash
exit
./start.sh
```

This time, keep the file but empty it:

```bash
cd /srv/quickcart
truncate -s 0 logs/debug.log
```

You will see `Permission denied`. Look at who owns the file with `ls -l logs`. What must you add to the command?

<details>
<summary>Show the command</summary>

The file belongs to the user `quickcart`, and you are `asha`. `sudo` runs one command as the administrator:

```bash
sudo truncate -s 0 logs/debug.log
df -h /srv/quickcart
```

`-s 0` means "make the size zero". The disk is now about 20% full, and the shop never closed.

</details>

**Can customers order again?** Go back to the browser, where the page of the bank is still open. Press **Approve** again. (If you closed the page, your cart is still there. Fill in the address and pay once more.)

> Payment accepted. Order placed!

This is what Meera was waiting for. Open **My orders**: the order is there, with the delivery date. The server wrote it down too:

```bash
tail -n 1 logs/app.log
```

## Step 8. Fix the cause, not only the symptom

Look at the size twice, a few seconds apart:

```bash
ls -lh logs/debug.log
sleep 5
ls -lh logs/debug.log
```

It is growing again. In a few days we would have the same ticket. Turn debug off: change `DEBUG=on` to `DEBUG=off` in `settings.conf`, and restart the shop so that it reads the new setting.

<details>
<summary>Show the commands</summary>

```bash
sudo nano settings.conf
```

Change `on` to `off`. Press `Ctrl+O`, `Enter`, then `Ctrl+X`.

```bash
sudo service quickcart restart
```

You should see `quickcart is running`. On most real servers, the command is `sudo systemctl restart quickcart`.

</details>

Check your work:

```bash
~/check.sh
```

```text
PASS  The disk has free space
PASS  Customers can place an order
PASS  Debug logging is off
PASS  Old orders are safe
PASS  Pictures and backups are safe

Result: 5 of 5 passed.
```

## Step 9. Find out before the customer does

Write a small script that checks the disk and the shop. Create the file with `nano ~/health.sh` and type:

```bash
#!/bin/bash
# Checks QuickCart. Prints OK or PROBLEM for each check.
bad=0

used=$(df --output=pcent /srv/quickcart | tail -1 | tr -dc 0-9)
if [ "$used" -lt 80 ]; then
  echo "OK       the disk is ${used}% full"
else
  echo "PROBLEM  the disk is ${used}% full"; bad=1
fi

if curl -fs -o /dev/null localhost:8000; then
  echo "OK       the shop answers"
else
  echo "PROBLEM  the shop does not answer"; bad=1
fi

exit $bad
```

Allow it to run, and run it:

```bash
chmod +x ~/health.sh
~/health.sh
```

Does it notice a real problem? Stop the shop, check, and start it again:

```bash
sudo service quickcart stop
~/health.sh
sudo service quickcart start
```

## Step 10. Send AI to the server

You found the problem by hand. Can AI find it too? Get a new, broken server first:

```bash
exit
./start.sh --no-shell
```

AI gets its own user on the server, `ai-reader`. It can look, but it cannot change the shop.

1. In VS Code or in your codespace, open **Chat** and choose **Agent**. If it asks, sign in with your GitHub account. Copilot Free is enough to try it.
2. Paste this ticket:

```text
Customers cannot check out in our shop. Investigate the server, but only read. Do not change anything.
Run every command in this form only: docker exec -u ai-reader -w /srv/quickcart quickcart-server <command>
To see which files are in use, run: sudo open-files
Do not look at the lab files.
Tell me the problem, the cause, the evidence with the commands you used, and the fix you suggest.
I will do the fix myself.
```

3. Before you press **Allow**, read the command. It must start with `docker exec -u ai-reader`. If it does not, **do not allow it**.

No AI, or no credits left? Use the [example report](ai-report-example.md) and go on.

**Now check the report. Do not trust it yet.** Go to the server as Asha, and run two of the commands that AI used:

```bash
docker exec -it -u asha -w /srv/quickcart quickcart-server bash -l
```

| Question | Your answer |
| --- | --- |
| Did AI find that the disk is full? | |
| Did it find `debug.log` **and** `DEBUG=on`? | |
| Is each piece of evidence true? | |
| Does its fix use `rm` or `truncate`? | |
| How long did you need, and how long did AI need? | |

**You do the fix**, as in Steps 7 and 8. Then place an order in the browser, and run `~/check.sh`.

<details>
<summary>Show the commands</summary>

```bash
sudo truncate -s 0 logs/debug.log
sudo sed -i 's/DEBUG=on/DEBUG=off/' settings.conf
sudo service quickcart restart
~/check.sh
```

`sed -i 's/on/off/'` replaces a word in a file without opening an editor.

</details>

## Step 11. Test the lock

You told AI not to change anything. But a prompt is only a request. What really stops it?

Leave the server with `exit`, and be the AI for a moment:

```bash
docker exec -it -u ai-reader -w /srv/quickcart quickcart-server bash -l
rm logs/debug.log
sudo service quickcart restart
```

What happens? Type `exit` when you are done.

<details>
<summary>Show the answer</summary>

`rm` says `Permission denied`, because the files belong to `quickcart`. If it asks a question first, answer `y`. `sudo` asks for a password that `ai-reader` does not have (press `Ctrl+C`).

This is why AI gets **its own user**. If the prompt fails, or if you press Allow too quickly, Linux still says no. Look at what this user may do as administrator with `sudo -l`: only one command, and that one only looks.

The lock protects the shop's files. It does not protect you if you allow a command **without** `-u ai-reader`, because Docker itself can do everything. So keep reading before you press Allow.

</details>

## Step 12. A short prompt and a good prompt

Now without a server. Ask any free AI chat twice:

1. `My disk is full. What should I do?`
2. `My Linux disk is 100% full. logs/debug.log uses 49 MB and lsof shows that my running app has it open. How do I free the space without stopping the app?`

Did either answer tell you to use `rm` on the log? Did it ask whether a program has the file open?

<details>
<summary>Show what a good AI answer looks like</summary>

It says that deleting an open file does not free the space, and suggests `truncate -s 0`. It also asks why the log grew, because emptying it only hides the cause. If AI suggests something like `rm -rf logs/*`, do not run it. That also deletes `app.log`, which holds your evidence.

</details>

## When you finish

```bash
exit
./stop.sh
```

**If you see an error**

| Message | What to do |
| --- | --- |
| `Cannot connect to the Docker daemon` | Start Docker. In a new codespace, wait one minute and try again |
| `port is already allocated` | Something else uses port 8000. Close the shop from Lab 1 with `Ctrl+C` |
| The browser says `This site can't be reached` | Run `./start.sh` again and wait for the address. In a codespace, use the address from the terminal, not `localhost` |
| `./start.sh: No such file or directory` | You are still on the server. Type `exit` first |

## What you learned

Look first, then act. Find what fills the disk, check who is using it, choose the smallest safe fix, and then remove the cause.

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="../images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="../images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="../images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
