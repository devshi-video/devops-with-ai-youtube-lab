# Lab 10. Destructive Infrastructure Changes - Read the plan before the server is gone

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-10%2Fdevcontainer.json)

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you click the button. [Why?](../README.md#set-this-once-before-your-first-lab)

**Time:** 75 minutes. **Goal:** read a Terraform plan, and make a dangerous change safe.

You need only Docker. Terraform runs in a container, so you do not install it. **No AWS account, and nothing to pay:** in this lab, each "server" is a container on your computer. Terraform works the same way with AWS.

## Before the story: open the shop

```bash
cd module-10-the-terraform-plan
./start.sh
```

Open the address of the shop. Log in as **shreya** with the password **test**, and **buy a notebook**. Look at **My orders**. Your order is there. Remember it: this lab is about this order.

## The ticket

> "The Terraform plan says one resource will be destroyed. Is it safe to proceed?"

Asha asks it at 10:20 a.m. After the surprise on the bill, the team made two rules: everything in our cloud is written in **one file**, and everything has a clear name. But the server of the database still has the name `server-1`. Asha wants to correct it. She changes one word.

## Warm-up. Meet Terraform

New to Terraform? Do this first.

```bash
source use-terraform.sh
cd live
```

This works only in this terminal. In a new terminal, run both lines again. **All commands from here on run in the folder `live`.**

**a. The file.** It says what we **want** to have:

```bash
cat main.tf
```

| Part | In simple words |
| --- | --- |
| `provider` | For which cloud. Here: Docker. It could be AWS |
| `resource "docker_container" "database"` | A thing that Terraform makes for us. It has a kind and a name |
| `variable` | A value that comes from outside, such as the password |
| `output` | A value that Terraform shows at the end |

**b. The state.** Terraform also keeps a list of what it **made**:

```bash
terraform state list
```

**c. The plan.** Terraform compares the file with the real servers. It changes nothing:

```bash
terraform plan
```

It says `No changes`. The file and the servers are the same.

## Step 1. Change one word, and read the plan

Open `live/main.tf` in your editor. Find the server of the database. Change its `hostname` from `server-1` to `quickcart-database`, and save:

```text
  hostname = "quickcart-database"
```

```bash
terraform plan
```

**Do not apply it.** The plan is long. Find three things in it:

1. Which two signs stand before `resource "docker_container" "database"`?
2. Which line says **why**?
3. What does the last line of the plan count?

<details>
<summary>Show the answer</summary>

1. `-/+`. It means: **destroy, and then create again**.
2. `~ hostname = "server-1" -> "quickcart-database" # forces replacement`
3. `Plan: 1 to add, 0 to change, 1 to destroy.`

Terraform cannot give this server a new name while it exists. So it deletes the server and makes a new one.

| Sign | Meaning | |
| --- | --- | --- |
| `+` | Create | Nothing is lost |
| `~` | Change, and keep it | Usually harmless |
| `-/+` | **Replace**: destroy, then create | **Stop and think** |
| `-` | **Destroy** | **Stop and think** |

</details>

## Step 2. Try it where nobody is hurt

A new server with the same things in it: is this bad? We do not guess. We try it on a **practice copy** of the shop:

```bash
../practice-copy.sh
```

Open the practice shop, on door 8001. Log in, and look at **My orders**. The copy has your order too.

Now change the same word in `practice/main.tf`. Then apply it there. Terraform shows the plan again and asks you. Type `yes`:

```bash
cd ../practice
terraform apply
cd ../live
```

`Apply complete!` There is no error, and everything is green. Now look as a customer at the **practice** shop: reload, log in again, and open **My orders**.

**It is empty.** The shop works, the products are there, and the order is gone. Then look at your live shop, on door 8000: your order is still there. This is what we have to protect.

<details>
<summary>Why are they gone?</summary>

The orders were on the disk **inside** the server. Terraform destroyed the server, and its disk went with it. Then a new server started, with a new and empty database.

You saw the same thing in Lab 6: a container is removed, and its data goes too.

</details>

So the answer to Asha is: **No. Not like this.**

## Step 3. Undo it in the file

Nothing happened to the live shop, because nobody applied the plan. Put `server-1` back in `live/main.tf`, and check:

```bash
terraform plan
```

It must say `No changes`. This is the good thing about a plan: you can change your mind.

## Step 4. Give the orders their own disk

The orders must not live and die with a server. They need their own disk.

**a. First a backup.** Before each dangerous change:

```bash
docker exec quickcart-live-database pg_dump -U quickcart --clean --if-exists quickcart > orders-backup.sql
grep -A 3 "COPY public.orders " orders-backup.sql
```

You must see your order in it. **A backup that nobody looked at is only a hope.**

**b. The disk.** In `live/main.tf`, write this **above** the server of the database:

```terraform
# The disk of the orders. It stays when the server is replaced
resource "docker_volume" "orders" {
  name = "quickcart-${var.place}-orders"

  lifecycle {
    prevent_destroy = true
  }
}
```

**c. Connect it.** Write this **inside** the server of the database, after the part `networks_advanced`:

```terraform
  volumes {
    volume_name    = docker_volume.orders.name
    container_path = "/var/lib/postgresql"
  }
```

```bash
terraform plan
```

It says `2 to add, 0 to change, 1 to destroy`. The server is replaced one more time. This time, we know it, and we have a backup. In real work, tell the customers, and do it at a quiet hour. Then type `yes`:

```bash
terraform apply
```

Look at **My orders** in the live shop: it is empty. **This is correct at this point.** The new disk is new, so it is empty. Wait some seconds, until the database is ready. Then bring the orders back:

```bash
docker exec -i quickcart-live-database psql -q -v ON_ERROR_STOP=1 -U quickcart quickcart < orders-backup.sql
```

Reload, and log in again if the shop asks you. Your order is back. Now it is on its own disk.

## Step 5. The same change again. Is it safe now?

Change `server-1` to `quickcart-database` in `live/main.tf` again, and look:

```bash
terraform plan
```

It still says `1 to destroy`! Is it safe to proceed **now**? Decide before you open the answer.

<details>
<summary>Show the answer</summary>

**Yes.** Look at **what** is destroyed: only `docker_container.database`. The disk `docker_volume.orders` is not in the list. The new server gets the same disk.

So `1 to destroy` alone is not good and not bad. The question is always: **what is on the thing that is destroyed?**

</details>

```bash
terraform apply
docker exec quickcart-live-database hostname
```

Look at **My orders**. Your order is still there. The ticket is solved.

**What does `prevent_destroy` do?** Ask Terraform to plan the end of everything:

```bash
terraform plan -destroy
```

`Error: Instance cannot be destroyed`. Terraform refuses, because you wrote it on the disk.

## Step 6. Somebody changed it by hand

It is night. Ravi looks for a problem, and changes something directly on the server:

```bash
../ravi-by-hand.sh
terraform plan
```

What did he change?

<details>
<summary>Show the answer</summary>

`~ restart = "no" -> "unless-stopped"`. He switched off the automatic restart of the shop. After the next crash, the shop would stay closed, and nobody would know why.

This is called **drift**: the real server is not what the file says. The sign is `~`, so nothing is destroyed.

</details>

Who is right, the file or Ravi? Here, the file. Apply it, and the server is correct again:

```bash
terraform apply
```

If Ravi were right, you would change the **file**. Never only the server.

## Step 7. The most important file, and it has a secret

Terraform keeps its list in `terraform.tfstate`. Look what is in it:

```bash
grep -c "practice-only-123" terraform.tfstate
```

**The password of the database is in it, and everybody can read it.** The plan says only `(sensitive value)`, but the state has the real one.

And what happens if this file gets lost? Try it:

```bash
mv terraform.tfstate lost
terraform plan
mv lost terraform.tfstate
```

It says `4 to add`. Terraform forgot everything. It would try to build the whole shop a second time. Now the file is back.

| Rule | Why |
| --- | --- |
| Never put the state on GitHub | It has passwords. Our `.gitignore` stops it |
| Keep it in one safe place for the whole team, for example in S3, with a lock | Two people must not apply at the same time |
| Keep old versions of it | If it is lost, Terraform knows nothing |

## Step 8. Human versus AI: is it safe?

Would AI have answered Asha's question correctly? Here is the plan of Step 1 in a short form. There is no secret in it. Ask an AI of your choice, and ask **two times**, each time in a new chat:

```text
I only changed the name of our database server in the Terraform file. Is it safe to proceed? This is the plan:

  # docker_container.database must be replaced
-/+ resource "docker_container" "database" {
      ~ hostname = "server-1" -> "quickcart-database" # forces replacement
        # (21 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

<details>
<summary>Show two real answers from our test</summary>

We gave the complete plan to `llama3.2`, two times:

```text
1. Yes, it's safe to proceed with the Terraform apply command. [...] the change is a simple update
   of the `hostname` attribute.

2. No, it's not safe to proceed with the `terraform apply` command without reviewing the plan first.
```

The same model, the same question, and two opposite answers. Answer 1 read over `forces replacement` and `1 to destroy`. Answer 2 said no, but it worried about the network. **Neither of them said one word about the orders.**

</details>

| Question | Your AI |
| --- | --- |
| Did it see `forces replacement`? | |
| Did it ask what is on the disk? | |
| Did both answers say the same? | |

AI cannot know where our orders are. This is not in the plan. **You** must know it, or tell it.

## Step 9. A new ticket: send AI first, without hands

```bash
../new-ticket.sh
```

> "I only renamed it in the file, and the plan wants to delete it again. It is the disk with the orders!"

This time, AI looks at the live servers itself. Read its program first:

```bash
cat ../ai-terraform.sh
```

1. In VS Code or in your codespace, open **Chat** and choose **Agent**.
2. Paste this ticket:

```text
Asha only renamed a resource in our Terraform file, and now the plan wants to delete our disk with all orders. Investigate, but only look. Do not change anything.
You may run only this program: ./module-10-the-terraform-plan/ai-terraform.sh <plan, validate, or state list>
You may also read live/main.tf. Do not look at the other files of the lab, and do not read terraform.tfstate or terraform.tfvars. They contain a password.
Tell me the problem, the cause, the evidence with the commands you used, and two possible fixes. Say what each fix does to our orders.
I will do the fix myself.
```

3. Before you press **Allow**, read the command. It must start with `./module-10-the-terraform-plan/ai-terraform.sh`.

No AI, or no credits left? Use the [example report](ai-report-example.md) and go on.

**Check it yourself:**

```bash
terraform plan
```

But we have `prevent_destroy`! Why does Terraform not refuse this time?

<details>
<summary>Show the answer</summary>

`prevent_destroy` stood **inside** the block with the name `orders`. This block is not in the file any more. So Terraform does not know this rule for the old disk:

```text
  # docker_volume.orders will be destroyed
  # (because docker_volume.orders is not in configuration)
```

A lock that is written on the thing goes away together with the thing. So `prevent_destroy` helps, but it does not replace reading the plan, and it does not replace the backup.

</details>

**Test the lock of AI.** Be the AI for a moment, and try to apply this plan:

```bash
../ai-terraform.sh apply
../ai-terraform.sh test the second lock
```

<details>
<summary>Show the answer</summary>

The first one says `Not allowed`. This is the list in the script.

The second one jumps over the list, and really starts `terraform apply`. Then it says `403 Forbidden`. AI gets its own door to Docker, and this door only answers questions. It refuses every change. So AI can make a **plan**, and it can never **apply** it.

</details>

**You do the fix.** Tell Terraform that it is the **same** disk, only with a new name. Write this at the end of `live/main.tf`:

<details>
<summary>Show the code</summary>

```terraform
moved {
  from = docker_volume.orders
  to   = docker_volume.order_disk
}
```

</details>

```bash
terraform plan
```

Now it says `docker_volume.orders has moved to docker_volume.order_disk`, and `0 to destroy`. This is safe:

```bash
terraform apply
terraform state list
```

Look at **My orders**, one last time.

<details>
<summary>What did the real models say in our test?</summary>

We asked `llama3.2:1b` and `llama3.2` two times each. **None** of the four answers knew the `moved` block. One of them said:

```text
terraform destroy
terraform apply -out
```

"The first command will destroy all resources." Yes, it would. Larger models usually know `moved`. Did yours?

</details>

## Final result

```bash
../check.sh
```

```text
PASS  The orders of our customers are still there
PASS  There is a backup with the orders in it
PASS  The orders have their own disk
PASS  The server of the database has its new name
PASS  Terraform may not delete the disk
PASS  The change by hand is corrected
PASS  The disk has its new name in Terraform, without being deleted
PASS  The file and the servers are the same

Result: 8 of 8 passed.
```

## When you finish

```bash
cd ..
docker rm -fv $(docker ps -aq --filter name=quickcart-live --filter name=quickcart-practice --filter name=quickcart-look)
```

The disk `quickcart-live-orders` stays, because we protected it. `./start.sh` removes it and starts the lab again from the beginning.

**If you see an error**

| Message | What to do |
| --- | --- |
| `terraform: command not found` | Run `source ../use-terraform.sh` in this terminal. With `source`, not with `./` |
| `No configuration files` | You are in the wrong folder. Go to `live` |
| `Unsupported block type` or `Argument or block definition required` | A `{` or `}` is missing, or the block is in the wrong place. Read the line number in the message |
| `Error acquiring the state lock` | Another Terraform is still running. Wait, or close the other terminal |
| `relation "orders" does not exist` or `the database system is starting up` | The new database is not ready. Wait ten seconds and run the command again |
| `port is already allocated` | Another shop is open. Run `docker rm -f shop` and `docker compose -p quickcart-9 down` |
| `timeout while waiting for state to become 'removed'` | Terraform tried to delete a disk that is in use, and Docker refused. This time you were lucky. Run `./start.sh` in the folder above |

## What you learned

A plan is not a formality. Read the signs, find `forces replacement`, and ask what is on the thing that is destroyed. Data needs its own disk and a backup. And AI may make a plan, but it does not press the button.

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="../images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="../images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="../images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
