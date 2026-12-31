# Lab 6. Database Connection Failures - Connect the shop to its database

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-06%2Fdevcontainer.json)

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you click the button. [Why?](../README.md#set-this-once-before-your-first-lab)

**Time:** 60 minutes. **Goal:** connect the shop to its database, keep the orders safe, and let AI investigate a new fault without giving it the power to delete.

## Before the story: open the shop

Do this first. Docker must be running.

**1. Open a terminal.** Use the Codespaces button above, or your own machine. If you cloned the labs before, run `git pull` first, and close the shops of the other labs (`docker rm -f shop`).

**2. Start the shop:**

```bash
cd module-06-connect-the-database
./start.sh
cd shop
```

The first time takes a few minutes. At the end, you see the address of the shop. Open it in your browser.

> **Safari wants to save a file instead of opening the shop?** Click Cancel, and open the same address in Chrome. Log in to GitHub there first.

**What is new in the shop?** You can look around without a login. You log in only when you want to buy.

## The ticket

> "The app starts, but every single product page throws an error."

Meera sends it at 6:20 p.m. Until yesterday, the shop kept its orders in one small file inside its own container. When the container was removed, the orders were gone (Lab 5). So Ravi gave the shop a real database, **PostgreSQL**. It runs in a second container. He tested it on his laptop, and it worked. At 6 p.m. he put both into containers.

## Step 1. See the problem as a customer

Look at the store in your browser. The shop opens, and you see the names and the prices. But under every product it says:

> Something went wrong. (Error 500)

Open the notebook: the same error, and no button to buy it. **This is correct at this point.** You did nothing wrong, and you will fix it in Step 3.

Keep the browser tab open. At the end, every product must show how many pieces are left.

## Warm-up. Your first Compose file

New to databases, networks or Compose? Do this first.

**a. Look into a database.** PostgreSQL is already running. Open it and ask it one question:

```bash
docker compose exec db psql -U quickcart
```

```sql
SELECT * FROM stock;
```

You see a table with the products and the pieces that are left. Type `\q` to leave.

**b. Write a small Compose file.** Go to a new folder:

```bash
mkdir ../warm-up
cd ../warm-up
```

Create a file called `compose.yaml` in the folder `warm-up`:

```yaml
services:
  web:
    image: nginx
    ports:
      - "8080:80"
```

In YAML, the **spaces at the start of a line** show what belongs to what. Use spaces, never the Tab key. Now start it, look at it, and remove it:

```bash
docker compose up -d
docker compose ps
curl localhost:8080
docker compose logs web
docker compose down
cd ../shop
```

In Lab 5, you typed `docker run -d --name web -p 8080:80 nginx`. Where is each part of that command now?

<details>
<summary>Show the answer</summary>

| In the command | In the file |
| --- | --- |
| `--name web` | The word `web` under `services` |
| `-p 8080:80` | `ports` |
| `nginx` | `image` |
| `-d` | Still in the command: `docker compose up -d` |

You write it once, and then everybody can start it with the same short command.

</details>

## Step 2. Ask both boxes

You are in the folder `shop`. Look at what is running, and read what each container says:

```bash
docker compose ps
docker compose logs shop
docker compose logs db
```

Both are **Up**. Which container has a problem, and what is it?

<details>
<summary>Show the answer</summary>

The database is fine. It says:

```text
database system is ready to accept connections
```

The shop has the problem. Look for the word `ERROR`:

```text
ERROR /api/products/notebook: database at localhost:5432: Connection refused
```

So the shop looks for the database at `localhost`, door `5432`, and nobody answers there.

</details>

## Step 3. Knock on the door

Ravi says: "But `localhost` works on my laptop!" He is right. Test it with the small program `knock.py`. It knocks on a door and tells you whether somebody answers.

First from **your machine**, as on Ravi's laptop. Then from **inside the shop's container**:

```bash
python3 knock.py localhost 5432
docker compose exec shop python knock.py localhost 5432
```

```text
localhost:5432  Somebody answers.
localhost:5432  Nobody answers.
```

The same address, two answers. Why?

<details>
<summary>Show the answer</summary>

`localhost` means "this machine, where I am". On the laptop, that is the laptop, and the door 5432 of the laptop leads to the database. Inside the shop's container, `localhost` is **the shop's container itself**. There is no database in it.

You saw the same idea in Lab 5 with `127.0.0.1`.

</details>

In Compose, every container can find the others by their **service name**. Open `compose.yaml`. What is the name of the database? Try it:

```bash
docker compose exec shop python knock.py db 5432
```

Now correct one word in `compose.yaml`, and start the shop again.

<details>
<summary>Show the fix and the commands</summary>

Under `shop`, change `DB_HOST: localhost` to:

```yaml
      DB_HOST: db
```

Save the file. Then:

```bash
docker compose up -d
```

Compose sees that only `shop` changed, and replaces only that container.

</details>

**Now reload the browser tab.** Every product shows a number, for example `12 left`. Add a notebook to the cart, log in as **shreya** with the password **test**, and buy it:

> Payment accepted. Order placed!

Go back to the store. The notebook says `11 left`. The shop and the database work together.

## Step 4. Do the orders survive?

Close both containers and start them again, as after an update:

```bash
docker compose down
docker compose up -d
```

Reload the store after a few seconds. The notebook says `12 left` again. Log in, and look at **My orders**. What happened?

<details>
<summary>Show the answer and the fix</summary>

Your order is gone. `docker compose down` removes the containers, and the new database container starts empty.

The database needs a place **outside** the container: a **volume**. Change two places in `compose.yaml`. Under `db`, add one line to `volumes`:

```yaml
    volumes:
      - ./database:/docker-entrypoint-initdb.d:ro
      - orders:/var/lib/postgresql
```

And at the very end of the file, without spaces at the start:

```yaml
volumes:
  orders:
```

Then:

```bash
docker compose up -d
```

</details>

Now test it. Buy a notebook again, then run `docker compose down` and `docker compose up -d`. Reload the store: `11 left`, and your order is still in **My orders**.

> **Careful:** `docker compose down` keeps the volume. `docker compose down -v` **deletes it, with all orders**. Remember this `-v` for Step 8.

## Step 5. Take the password out, and close the door

Look at `compose.yaml` again, as a stranger on GitHub would. Two things are not safe. Can you find them?

<details>
<summary>Show the answer</summary>

1. The password `practice-only-123` is in the file, two times. This is the fault from Module 4 again.
2. The `ports` of `db` open a door to the database from outside. Ravi needed it when the shop ran directly on his laptop. Now only the shop needs the database, and it is in the same network.

</details>

As in Labs 4 and 5, the password goes into the file `.env`:

```bash
cp env.example .env
```

Compose reads `.env` by itself. In `compose.yaml`, `${DB_PASSWORD}` means "take the value from there". Change both passwords, and remove the two lines with `ports` from `db`.

<details>
<summary>Show the changed parts</summary>

```yaml
      DB_PASSWORD: ${DB_PASSWORD}
```

```yaml
      POSTGRES_PASSWORD: ${DB_PASSWORD}
```

Remove these two lines under `db`. Keep the `ports` of `shop`:

```yaml
    ports:
      - "127.0.0.1:5432:5432"
```

Then:

```bash
docker compose up -d
```

</details>

Knock again from your machine, and from the shop:

```bash
python3 knock.py localhost 5432
docker compose exec shop python knock.py db 5432
```

Your machine gets `Nobody answers.` The shop gets `Somebody answers.` That is what we want.

## Step 6. Wait until the database is ready

A container can be **Up** while the program inside is still starting. PostgreSQL needs a few seconds. A customer who comes too early sees an error.

A **health check** asks the database again and again: "Are you ready?" Add it under `db`:

```yaml
    healthcheck:
      test: ["CMD", "pg_isready", "-h", "localhost", "-U", "quickcart"]
      interval: 3s
      retries: 20
```

And tell the shop to wait for it. Add this under `shop`:

```yaml
    depends_on:
      db:
        condition: service_healthy
```

Start it, and watch the words `Waiting` and `Healthy`:

```bash
docker compose down
docker compose up -d
docker compose ps
```

The health check says `localhost`. Is that not the mistake from Step 3?

<details>
<summary>Show the answer</summary>

No. The question is asked **inside the container of the database**. There, `localhost` is the database. The word is the same, but you must always ask: "Who is speaking?"

</details>

<details>
<summary>Show the finished compose.yaml</summary>

```yaml
name: quickcart

services:
  shop:
    build: .
    image: quickcart:6
    ports:
      - "8000:8000"
    environment:
      DB_HOST: db
      DB_PASSWORD: ${DB_PASSWORD}
    depends_on:
      db:
        condition: service_healthy

  db:
    image: postgres:18-alpine
    environment:
      POSTGRES_USER: quickcart
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - ./database:/docker-entrypoint-initdb.d:ro
      - orders:/var/lib/postgresql
    healthcheck:
      test: ["CMD", "pg_isready", "-h", "localhost", "-U", "quickcart"]
      interval: 3s
      retries: 20

volumes:
  orders:
```

</details>

**Look as a customer once more.** Reload the store. Every product shows its number, and your order is still in **My orders**.

## Final result

```bash
../check.sh
```

```text
PASS  The product pages open
PASS  The shop looks for its database at the right name
PASS  No password in compose.yaml
PASS  No .env file inside the image
PASS  The database door is closed to the outside
PASS  The shop waits until the database is ready
      Closing both boxes and starting them again ...
PASS  Your orders are still there after that

Result: 7 of 7 passed.
```

## Step 7. Human versus AI

An AI assistant was asked: `Write a Compose file for my Python shop with a PostgreSQL database. The orders must survive a restart.` Its answer is in `compose.ai.yaml`:

```bash
cat ../compose.ai.yaml
```

It looks right. Find the five problems before you open the answer.

<details>
<summary>Show the five problems</summary>

| Line | Problem |
| --- | --- |
| `DB_HOST: localhost` | The mistake of this module: the shop looks for the database inside itself |
| `/var/lib/postgresql/data` | The right folder for old versions. From PostgreSQL 18 on, the volume belongs at `/var/lib/postgresql`. With this line, the new database does not start |
| `postgres:latest` | Another version arrives one day, and it cannot read the files of the old one |
| `practice-only-123` | The password is in the file, two times |
| `"5432:5432"` | Opens the database to every computer in your network |

`depends_on` without a health check waits only for the container, not for the database inside.

</details>

Now ask your own AI assistant. Give it Ravi's file **and** the error together, because one without the other is a guess:

```text
Two containers run with this Compose file. The shop says: "database at localhost:5432: Connection refused".
What is the cause? Quote the line. Do not suggest anything that deletes data.
<paste compose.yaml here, without the password>
```

Did it quote the right line? Did it suggest something that is not needed?

## Step 8. A new ticket: send AI first

This time you have not solved the problem yet. AI looks first, and you decide. Finish Step 5 before this step, and have at least one order in **My orders**. Get the new ticket:

```bash
../new-ticket.sh
```

> "I changed the database password in .env, as we learned in Module 4. Now every product shows an error again."

Reload the store: the errors are back. `docker compose ps` says that both containers are **Up**, and the database is even **healthy**.

AI gets a **short list of commands**, as in Lab 5. But this time the list has one more: it may ask the database a question. Read the program first:

```bash
cat ../ai-look.sh
cat database/02-ai-reader.sql
```

1. In VS Code or in your codespace, open **Chat** and choose **Agent**.
2. Paste this ticket:

```text
Sunita changed the database password in .env. Since then, every product in our store shows an error. Investigate, but only look. Do not change anything.
You may run only this program: ./module-06-connect-the-database/ai-look.sh <status, logs shop, logs db, file, volumes, knock db, visit, or sql "SELECT ...">
Do not look at the files of the lab.
Tell me the problem, the cause, the evidence with the commands you used, and two possible fixes. Say what each fix does to our orders.
I will do the fix myself.
```

3. Before you press **Allow**, read the command. It must start with `./module-06-connect-the-database/ai-look.sh`.

No AI, or no credits left? Use the [example report](ai-report-example.md) and go on.

**Now check the report. Do not trust it yet.** Run the most important looks yourself:

```bash
../ai-look.sh logs shop
../ai-look.sh knock db
../ai-look.sh sql "SELECT number, total FROM orders"
```

| Question | Your answer |
| --- | --- |
| Is the evidence true? | |
| Does the cause explain why the database is healthy, but refuses the shop? | |
| Does one of its fixes delete the orders? Did it warn you? | |

<details>
<summary>Show the cause</summary>

PostgreSQL reads `POSTGRES_PASSWORD` **only the first time**, when its database is new and empty. Since Step 4, our database lives in a volume, so it is not new. It still has the old password. Only the shop got the new one.

</details>

**You do the fix.** Many answers on the internet, and many AI answers, say `docker compose down -v`. It works: the database starts again, new and empty, with the new password. And **every order is gone**. Do not use it.

Change the password **inside** the database instead:

<details>
<summary>Show the commands</summary>

```bash
docker compose exec db psql -U quickcart -c "ALTER USER quickcart PASSWORD 'practice-only-456'"
```

It answers `ALTER ROLE`. This works without the password, because you are already inside the container of the database.

</details>

Reload the store. The products are back, and your orders are still in **My orders**. You did not even start anything again.

## Step 9. Test the lock

Be the AI for a moment, and try to do more than you may:

```bash
../ai-look.sh down -v
../ai-look.sh sql "DELETE FROM orders"
../ai-look.sh sql "SELECT address FROM orders"
```

<details>
<summary>Show the answer</summary>

The first one is `Not allowed`: it is not on the list. This is the lock from Lab 5.

The other two say `permission denied for table orders`. This time **the database itself** says no. The list allows `sql`, but the user `ai_reader` may only read, and not the addresses of our customers. So there are two locks, one behind the other. If the first one has a hole, the second one still holds.

The locks protect you only if AI uses this program. VS Code could also run `docker` directly, so keep reading before you press Allow.

</details>

## When you finish

```bash
docker compose down
```

To delete also the practice orders of this lab, use `docker compose down -v`. Here it is right, because you decided it.

To do the lab again, run `./start.sh` in the folder `module-06-connect-the-database`. It makes the folder `shop` new.

**If you see an error**

| Message | What to do |
| --- | --- |
| Safari wants to save a file instead of opening the shop | Click Cancel. Open the same address in Chrome, and log in to GitHub there first |
| `no configuration file provided` | You are in the wrong folder. Go to `shop` |
| `yaml: ...` or `did not find expected key` | Look at the spaces in the line it names. Compare with the finished file in Step 6 |
| `port is already allocated` or `address already in use`, with 8000 | Another shop is open. Run `docker rm -f shop` |
| The same message with 5432 | You have a PostgreSQL on your own computer. Stop it, or do the lab in the browser |
| `The "DB_PASSWORD" variable is not set` | The file `.env` is missing. Run `cp env.example .env` |
| `password authentication failed` before Step 8 | The database was made with another password. Run `./start.sh` again |
| `dependency failed to start` | Read `docker compose logs db` |

## What you learned

Containers find each other by their service name, not by `localhost`. A volume keeps the data when a container is removed. And before you use a fix, ask what it deletes.

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="../images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="../images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="../images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
