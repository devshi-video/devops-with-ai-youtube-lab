# Lab 11. Botched Release - Go back, and release again safely

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-11%2Fdevcontainer.json)

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you click the button. [Why?](../README.md#set-this-once-before-your-first-lab)

**Time:** 90 minutes. **Goal:** bring a broken shop back in seconds, and build a release that goes back by itself.

## Before the story: choose your way, and open the shop

| | You did Lab 7 | You skipped Lab 7 |
| --- | --- | --- |
| Where you work | In **your own copy**, `quickcart-pipeline` | Use the button above, or your clone of our labs |
| Steps 1 to 9 | On your machine | On your machine, the same steps |
| Step 10, the release on GitHub | Yes | Read it |

Docker must be running. "The live shop" in this lab is the shop on your machine.

**Only if you work in your own copy:** open it as in Lab 7. Get the newest files of this lab on a new branch. Run this at the top of your repository:

```text
git switch main
git pull
git fetch https://github.com/devshi-video/devops-with-ai-youtube-lab.git main
git switch -c safe-release
git checkout FETCH_HEAD -- module-11-the-friday-release quickcart-shop quickcart-shop-postgres
```

**Everybody:** start the live shop.

```bash
cd module-11-the-friday-release
./start.sh
```

It is Friday afternoon. Open the shop, log in as **shreya** with the password **test**, and buy a pen. Everything works.

Then it is **5:45 p.m.** Ravi has something nice: customers can now write a **gift note** for a present. Do what he did:

```bash
./friday.sh
```

The pipeline is **green**. The release is done, and Ravi goes home.

## The ticket

> "The latest release is broken, and customers cannot buy anything."

Meera writes it at 6:10 p.m. It is the evening before a holiday, and many people need a present.

## Step 1. See the problem as a customer

Reload the store. It opens, and all products are there. Put a notebook in the cart. At the address, there is a new field, **Gift note**. Write `Happy birthday, Asha!`. Pay, and type the code of the bank.

**Something went wrong.** And look **when** it happened: after the bank said yes. This is the worst moment for a customer.

Now ask the shop if it is healthy:

```bash
curl -s localhost:8000/health
```

It says `ok`. The program runs. It only cannot sell.

## Warm-up. Three words

New to releases? Do this first.

| Word | In simple words |
| --- | --- |
| **Version** | A name for one exact state of the shop, for example `1.4.0` |
| **Release**, or deploy | Bring a version to the customers |
| **Rollback** | Go back to the version before |

In `1.4.0`, the last number grows for a small repair, the one in the middle for something new, and the first one when old things stop working.

Which version is live now? Look:

```bash
docker images quickcart
```

There is only one line: `latest`. Nobody can say which version this is. Remember this.

## Step 2. First bring the shop back. How?

You could search for the cause now. But each minute, customers go away. **First stop the damage, then search.**

So: back to the version before. Try what the team always did. It starts the image again:

```bash
cd server
docker compose up -d shop
docker compose restart shop
cd ..
```

Try to buy again. It is still broken! Why?

<details>
<summary>Show the answer</summary>

Look at the file `server/compose.yaml`: `image: quickcart:latest`. The old version had the name `latest`. The new version got the same name. So "the version before" has no name any more, and the server deleted it, because its disk was full once (you know this from Module 3).

`latest` does not mean "the newest". It is only a name, and it moves.

</details>

## Step 3. Give each version its own name

We still have the code of the old version. Build it, with its number:

```bash
./build.sh 1.3.0
docker images quickcart
```

Now tell the server which one to use. In `server/compose.yaml`, replace the line of the image:

<details>
<summary>Show the line</summary>

```yaml
    image: quickcart:${VERSION}
```

</details>

And write the number into `server/.env`:

```bash
echo "VERSION=1.3.0" >> server/.env
```

```bash
cd server
docker compose up -d shop
cd ..
```

**Buy a notebook as a customer.** It works, and your pen from the afternoon is still in **My orders**. It is 6:25 p.m. Write to Meera: "We can sell again. We are searching for the cause."

## Step 4. Now find the cause

See what version 1.4.0 said. Build it again with its number, and look at the log of a broken order. The pipeline can do this without touching the live shop. But it was green! So first look at the difference between the two versions:

```bash
./build.sh 1.4.0
diff -r box/1.3.0 box/1.4.0 | grep gift_note
```

Three files use `gift_note`: the page, the program, and **the tables of the database** in `01-tables.sql`. Does the live database have this column?

```bash
docker compose -p quickcart-11 exec db psql -U quickcart -c "\d orders"
```

<details>
<summary>Show the answer</summary>

**No.** PostgreSQL reads `01-tables.sql` only when its database is new and empty. You know this from Lab 6 and Lab 8. Our live database is old, because it has the orders of our customers.

So the new code says "save the gift note", and the old table has no place for it:

```text
column "gift_note" of relation "orders" does not exist
```

**Why was the pipeline green?** It starts with a **new** database each time. There, the column exists.

</details>

## Step 5. A release that goes back by itself

Ravi went home at 5:55 p.m., and Meera noticed it at 6:10. This is 15 minutes too long. The release itself must look if customers can buy, and go back if they cannot.

Open `deploy.sh`. It starts a version, and then `check` places one practice order, like a customer. Look what it does now with the broken version:

```bash
./deploy.sh 1.4.0
```

It says that the check is red, and the broken version is **still live**. Finish the script. Replace everything from the `TODO in Step 5` to the end:

<details>
<summary>Show the code</summary>

```sh
echo "The check is red. Going back to version $old."
start "$old"
exit 1
```

`exit 1` tells a pipeline: this release failed.

</details>

First bring the good version back by hand. Then try the broken release again:

```bash
./deploy.sh 1.3.0
./deploy.sh 1.4.0
```

Count the seconds. It releases 1.4.0, sees the problem, and goes back. Buy something in the browser: it works. In our test, all of this took about **24 seconds**, and nobody had to wake up.

## Step 6. Repair the release: first the database, then the shop

The live database needs the new column, and it must keep its orders. Such a change is called a **migration**. Create the file `migrations/001-gift-note.sql`:

```sql
ALTER TABLE orders ADD COLUMN IF NOT EXISTS gift_note TEXT;
```

`IF NOT EXISTS` is important: the file runs before **each** release, and the second time it must do nothing.

Now `deploy.sh` must run it **before** the new version starts. Replace the line `TODO in Step 6`:

<details>
<summary>Show the code</summary>

```sh
for file in ../migrations/*.sql; do
  docker compose exec -T db psql -q -v ON_ERROR_STOP=1 -U quickcart < "$file" || exit 1
done
```

</details>

```bash
./deploy.sh 1.4.0
```

`RELEASE OK`. Now buy a present in the browser, and write a **gift note**. Look at **My orders**: the note is there, and so are all old orders. The ticket is solved.

**Can we still go back?** Try it. The database has the new column now, and the old version does not know it:

```bash
./deploy.sh 1.3.0
./deploy.sh 1.4.0
```

Both are `RELEASE OK`. The old version simply does not use the new column. **This is the trick: only add, never rename or delete in the same release.** If the migration had deleted something, there would be no way back.

## Step 7. Repair the pipeline too

Why did our pipeline say green on Friday? Open `pipeline.sh` and find this line:

```text
database=$new              # the test database starts with the tables of this version
```

The test used a database that no customer has. Change one word, so that the test starts with the tables of the version that is **live**:

<details>
<summary>Show the line</summary>

```sh
database=$live             # the test database starts with the tables of the live version
```

</details>

Would it have caught Ravi's mistake? Take the migration away for a moment:

```bash
mv migrations/001-gift-note.sql box/
./pipeline.sh 1.4.0
mv box/001-gift-note.sql migrations/
```

**`PIPELINE RED`**, with the real reason: `column "gift_note" ... does not exist`. This is correct at this point. Now with the migration:

```bash
./pipeline.sh 1.4.0
```

`PIPELINE GREEN`. And this time, the green is worth something.

## Step 8. Human versus AI: compare two releases

Could AI have warned Ravi before the release? Show it the difference of the two versions. There is no secret in it:

```bash
diff -u box/1.3.0/database.py box/1.4.0/database.py
```

Give the output to an AI of your choice, with this question:

```text
We release this change of our online shop on Friday evening. Compare the two versions and list the risks for our customers.
```

| Question | Your AI |
| --- | --- |
| Did it say that the **live** database has no column `gift_note`? | |
| How many other risks did it list? | |
| Which of them are real? | |

<details>
<summary>Show what we got in our test</summary>

We asked `llama3.2:1b` and `llama3.2` three times each. They gave long lists: data loss, SQL injection, slow answers, old browsers, wrong deliveries. **None of the six lists had the real reason.**

Then we helped, and wrote: "The live database already exists, and it is not new." Six more answers, and the real reason was still missing.

A larger AI usually finds it, above all when you give it this hint. But a list with ten risks is not a test. The pipeline of Step 7 finds this mistake **every time**.

</details>

## Step 9. A new ticket: "Write the release pipeline for us"

On Monday, Meera asks for one more thing: nobody should release from a laptop any more. Asha asks an AI:

> "Write the release pipeline for us."

Here is a real answer from our test:

```bash
cat ai-release.yml
```

It looks professional. Would you use it? Find at least three problems. Then let a small program look too:

```bash
python3 check-pipeline.py ai-release.yml
```

<details>
<summary>Show the problems</summary>

| Problem | Why it is dangerous |
| --- | --- |
| `secrets.AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` | **Permanent keys.** Somebody must make them, and store them in GitHub. If they leak, they work until somebody notices it. You know this from Module 4 |
| `:latest` | The problem of this Friday, one more time |
| No `permissions` | It does not say what the pipeline may do |
| No `environment` | It goes live after each merge, and nobody is asked |
| `ecr:DeleteRepository` | This pipeline may delete all our images. Why? |
| No check after the release, and no way back | The problem of this Friday, again |
| Actions such as `aws-actions authenticate@v2` | AI invented this name. It cannot run |

We asked two models three times each. **All six pipelines used permanent keys. None of them waited for a person.**

</details>

Now read ours, and compare:

```bash
cat files/release.yml
python3 check-pipeline.py files/release.yml
```

| Line | What it does |
| --- | --- |
| `tags: ["v*"]` | It starts when somebody pushes a version, for example `v1.4.0` |
| `./pipeline.sh` | The test with the old database |
| `secrets.GITHUB_TOKEN` | A key that GitHub makes for **this run**. It ends with the job. Nobody stores it |
| `packages: write` | The first job may store images, and nothing else |
| `environment: live` | **The lock:** GitHub waits for your click |
| `./deploy.sh` | Release, check, and go back if it is red |

## Step 10. Release with one click

**Only in your own copy.** If you skipped Lab 7, read this step and go to the final result.

**a. Make the lock.** On GitHub, in your copy, open **Settings**, then **Environments**, then **New environment**. Name it `live`. Tick **Required reviewers**, add yourself, leave **Prevent self-review** empty, and click **Save protection rules**. (This is free in public repositories.)

**b. Put the pipeline in its place**, and bring your work to `main` with a pull request, as in Lab 7:

```text
cp files/release.yml ../.github/workflows/release.yml
git add -A ..
git commit -m "Safe releases: versions, a check, a way back"
git push -u origin safe-release
```

**c. Release version 1.4.0.** After the merge:

```text
git switch main
git pull
git tag v1.4.0
git push origin v1.4.0
```

**d. Press the button.** Open **Actions**, and then the run with the name `v1.4.0` or **Release**. The job `build` runs. Then the job `live` says **Waiting**. Click **Review deployments**, tick `live`, and click **Approve and deploy**.

At the end, the log says `RELEASE OK: version 1.4.0 is live.` The "live server" of this pipeline is a practice server on GitHub. It starts with version 1.3.0 and lives for a few minutes. With a real server, only this part is different.

> AI may write this file, and it may open a pull request. But it cannot click this button for you. So do not give it your browser with your GitHub login.

## Final result

```bash
./check.sh
```

```text
PASS  Version 1.4.0 is live, and it has a version number
PASS  A customer bought something with a gift note
PASS  The old orders are still there
PASS  A red release goes back by itself
PASS  The database changes before the shop
PASS  The change of the database can run two times
PASS  The pipeline tests with the old database
PASS  The release pipeline has no permanent keys, and waits for a person

Result: 8 of 8 passed.
```

If you skipped Lab 7, the last line says `SKIP`, and the result is 7 of 7.

## When you finish

```bash
docker compose -p quickcart-11 down -v
```

To do the lab again, go to the folder above, and run `git restore module-11-the-friday-release` (in your own copy, make a new branch first). Delete `migrations/001-gift-note.sql`, and start with `./start.sh`.

**If you see an error**

| Message | What to do |
| --- | --- |
| `First write VERSION into server/.env` | Do Step 3 |
| `The "VERSION" variable is not set` | The same: Step 3, the second part |
| `The check is red` with version 1.3.0 | Look at the log: `docker compose -p quickcart-11 logs shop`. Is the image there? `docker images quickcart` |
| `There is no version ...` | This lab has only 1.3.0 and 1.4.0 |
| `syntax error` in `deploy.sh` | Compare your lines with the code in the step. Is every `done` there? |
| `denied` or `403` when the image is pushed | In your copy: **Settings**, **Actions**, **General**. Look at **Workflow permissions**, and at `packages: write` in the file |
| `port is already allocated` | Another shop is open. Run `docker rm -f shop quickcart-live-shop` and `docker compose -p quickcart-9 down` |

## What you learned

First bring the shop back, then search for the cause. Each version needs its own name. A release is finished only when a customer can buy. And a pipeline needs a key for a short time, and a person who clicks.

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="../images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="../images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="../images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
