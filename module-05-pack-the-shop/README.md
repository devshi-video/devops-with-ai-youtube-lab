# Lab 5. Environment Inconsistencies - Pack the shop in a box

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-05%2Fdevcontainer.json)

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you click the button. [Why?](../README.md#set-this-once-before-your-first-lab)

**Time:** 45 minutes. **Goal:** open the store on any machine from one image, and make that image safe.

## Before the story: get the shop

Do this first. Docker must be running.

**1. Open a terminal.** Use the Codespaces button above, or your own machine. If you cloned the labs before, run `git pull` first, and close the shops of the other labs.

**2. Go to the shop and look at the files:**

```bash
cd module-05-pack-the-shop/shop
ls
```

```text
env.example  prices.py  shop.html  shop.py
```

This is everything that the team has on GitHub. The setup is ready, and the story can start.

## The ticket

> "I cloned the entire repository, yet the store does not start on my laptop."

You are Asha. The shop is in the folder `shop`, and this time no file is missing.

## Step 1. See the problem

Try to open the shop, exactly as Ravi told you:

```bash
python3 shop.py
```

```text
ModuleNotFoundError: No module named 'flask'
```

Now ask for the address, and open it in your browser:

```bash
../address.sh
```

```text
Address of the shop:  http://localhost:8000
The shop does not answer.
```

The browser shows an error page. **Both errors are correct at this point.** You will fix them in Steps 2 and 3. In Lab 4, this store was open and took orders. Here, on another laptop, there is nothing.

In Lab 1 the missing thing was our own file. Is it the same this time?

<details>
<summary>Show the answer</summary>

No. `flask` is a **library**: code written by other people, which helps to build web pages. Ravi installed it on his laptop months ago and never wrote it down. Git shares our files, not what is installed on Ravi's machine.

</details>

Keep the browser tab open. At the end, the store must open in it.

## Warm-up. Your first container

New to Docker? Do this first. `nginx` is a small web server that is already packed for you:

```bash
docker pull nginx
docker images
docker run -d --name web -p 8080:80 nginx
docker ps
curl localhost:8080
docker logs web
docker stop web
docker ps
docker ps -a
docker rm web
```

After `docker stop`, the first list is empty, but `web` is still in the second one. Why?

<details>
<summary>Show the answer</summary>

`docker ps` shows only running containers. `docker ps -a` shows all of them. A stopped container stays on your machine until you remove it with `docker rm`.

</details>

## Step 2. Write down what the shop needs

Create a file called `requirements.txt` in the `shop` folder, with the library and its exact version:

```text
flask==3.1.3
```

Then create a file called `Dockerfile` (no ending). It is the packing list for the box:

```dockerfile
FROM python:3.13-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["python", "shop.py"]
```

Can you say what each line does?

<details>
<summary>Show what each line does</summary>

| Line | Meaning |
| --- | --- |
| `FROM python:3.13-slim` | Start with a small Linux that already has Python 3.13 |
| `WORKDIR /app` | Work in the folder `/app` inside the box |
| `COPY requirements.txt .` | Put the list of libraries in |
| `RUN pip install ...` | Install them, while packing |
| `COPY . .` | Put all our files in |
| `CMD [...]` | What to start when somebody opens the box |

</details>

The shop also needs its password. As in Lab 4, it stays outside the code:

```bash
cp env.example .env
```

## Step 3. Pack it and open it

```bash
docker build -t quickcart:1 .
docker run -d --name shop -p 8000:8000 quickcart:1
docker ps
```

`docker ps` shows an empty list. The shop started and stopped again. Look for it, and read what it said:

```bash
docker ps -a
docker logs shop
```

What is missing now?

<details>
<summary>Show the answer and the commands</summary>

```text
KeyError: 'DB_PASSWORD'
```

The box has the code and the library, but nobody gave it the setting. Remove the stopped container and start a new one with the settings from `.env`:

```bash
docker rm shop
docker run -d --name shop -p 8000:8000 --env-file .env quickcart:1
docker ps
```

Now it says `Up`.

</details>

**Now reload the browser tab from Step 1.** The store is open. Search for `note`, add it to the cart, and press **Checkout**:

> Order saved. Thank you!

You installed neither Python nor flask for it. The shop wrote your order into its log, so you can see it from outside the box:

```bash
docker logs shop
```

The line at the bottom of the page says `user root`. Remember that for Step 5.

## Step 4. Change one price and pack again

Look at the pen in the store: it costs ₹10. Meera wants it at 12 rupees. Change `PEN = 10` to `PEN = 12` in `prices.py`, and build again:

```bash
docker build -t quickcart:1 .
```

It is much faster. Look for the word `CACHED` in the output. Which step was **not** done again?

<details>
<summary>Show the answer</summary>

`pip install` was not done again, because `requirements.txt` did not change. Docker repeats only the first changed line and everything after it. That is why we copy `requirements.txt` first and the rest later.

Reload the store. The pen still costs ₹10, because the running shop was started from the old image. Replace it:

```bash
docker rm -f shop
docker run -d --name shop -p 8000:8000 --env-file .env quickcart:1
```

Reload again: ₹12.

</details>

## Step 5. Look inside the box

You are about to give this image to other people. What do they get?

```bash
docker run --rm quickcart:1 whoami
docker run --rm quickcart:1 cat .env
```

<details>
<summary>Show what is wrong</summary>

1. `root`: the shop runs as the administrator of the box. If somebody breaks into the shop, they get those rights.
2. `DB_PASSWORD=...`: `COPY . .` also packed the password. We just fixed this in GitHub, and now it leaks in the image.

</details>

## Step 6. Make it safe

Two changes are needed.

**a.** Create a file called `.dockerignore` in the `shop` folder. It works like `.gitignore`:

```text
.env
.git
__pycache__/
```

**b.** In the `Dockerfile`, create a normal user and switch to it before `CMD`. Try it yourself with `RUN useradd --create-home shop` and `USER shop`.

<details>
<summary>Show the finished Dockerfile</summary>

```dockerfile
FROM python:3.13-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
RUN useradd --create-home shop
COPY . .
USER shop
CMD ["python", "shop.py"]
```

</details>

Build it as version 2, and replace the running shop:

```bash
docker build -t quickcart:2 .
docker rm -f shop
docker run -d --name shop -p 8000:8000 --env-file .env quickcart:2
docker run --rm quickcart:2 whoami
docker run --rm quickcart:2 cat .env
```

`whoami` now says `shop`, and `cat` says `No such file or directory`.

**Look as a customer once more.** Reload the store: the line at the bottom says `user shop`. Order something. Checkout still works, so the safe box is as good as the first one.

> The orders are inside the container. When you remove it, they are gone. A real shop needs a database outside the box, and that is Module 6.

## Final result

```bash
../check.sh
```

```text
PASS  The shop opens from the box and shows ₹65
PASS  It does not run as root
PASS  No .env file inside the image
PASS  No password saved in the image settings
PASS  Exact versions are written down
PASS  The image is small

Result: 6 of 6 passed.
```

## Step 7. Human versus AI

An AI assistant was asked: `Write a Dockerfile for my Flask shop. It needs DB_PASSWORD.` Its answer is in `Dockerfile.ai`:

```bash
cat ../Dockerfile.ai
```

It works. Find the five problems before you open the answer.

<details>
<summary>Show the five problems</summary>

| Line | Problem |
| --- | --- |
| `FROM python:latest` | A different Python version may arrive next month, and the image is much bigger |
| `COPY . .` before `pip install` | Every small change installs the libraries again |
| `RUN pip install flask` | No version is written down |
| `ENV DB_PASSWORD=...` | Everybody who has the image can read the password |
| No `USER` line | The shop runs as root |

See the password yourself (this downloads about 400 MB the first time):

```bash
docker build -f ../Dockerfile.ai -t quickcart:ai .
docker history quickcart:ai
docker images
```

Compare the sizes of `quickcart:2` and `quickcart:ai`.

</details>

Now ask your own AI assistant to review **your** Dockerfile. Which of its suggestions are useful, and which are not needed for a small shop?

## When you finish

```bash
docker rm -f shop
```

To do the lab again, delete `Dockerfile`, `.dockerignore`, `.env` and `requirements.txt` in the `shop` folder.

**If you see an error**

| Message | What to do |
| --- | --- |
| `failed to read dockerfile` | You are in the wrong folder, or the file has an ending such as `.txt`. Run `ls` |
| `The container name "/shop" is already in use` | `docker rm -f shop` |
| `port is already allocated` | Something else uses port 8000. Close it, or use `-p 8001:8000` |
| The page does not open | `docker ps -a`, then `docker logs shop` |

## What you learned

An app needs more than its files. An image packs the files, the right Python and the libraries together. The passwords stay outside.

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="../images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="../images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="../images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
