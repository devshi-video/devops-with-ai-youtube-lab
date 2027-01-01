# Lab 9. Unexpected Cloud Spending - Find the waste in the AWS bill

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-09%2Fdevcontainer.json)

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you click the button. [Why?](../README.md#set-this-once-before-your-first-lab)

**Time:** 60 minutes. **Goal:** find what nobody needs in a cloud, remove only that, and close what is open for strangers.

**You need no AWS account, and you cannot pay anything here.** This lab has a practice cloud: [Moto](https://github.com/getmoto/moto), a program that answers like AWS. The commands are the real ones. It keeps the list of servers, disks and rules, but it starts no real servers. So our shop runs in Docker, as in the other labs.

## Before the story: open the shop

Docker must be running.

```bash
cd module-09-the-aws-bill
./start.sh
```

At the end, you see **two** addresses: the shop, and the bill. Open both in your browser.

## The ticket

> "Our cloud bill doubled this month, and no one knows the cause."

Meera, the owner, writes it at 9:30 a.m. on the first day of the month. Some weeks ago, QuickCart moved to AWS. The shop, its orders and its customers are the same as before.

## Step 1. See the problem

1. Open the **shop**. Log in as **shreya** with the password **test**, and buy a pen. Everything works. A customer notices nothing. This is correct at this point.
2. Open the **bill**. It says **$82.97 a month**. The month before, it was $40.42.

So nothing is broken, and still something is wrong. No error message will help you today.

## Warm-up. Talk to the cloud

New to AWS? Do this first. The program `aws` sends a question to the cloud and shows the answer. In this lab, we point it at the practice cloud:

```bash
source use-aws.sh
```

This works only in this terminal. In a new terminal, go to the lab folder and run it again.

**a. Who am I?** This is a good first command on every day with AWS:

```bash
aws sts get-caller-identity
```

It says `user/you`. This is a normal user, not the **root user**. In real life, the root user can do everything, even close the account. Nobody works with it each day.

**b. A question has three parts:** the program, the service, and what you want from it.

```bash
aws ec2 describe-instances --query 'Reservations[].Instances[].InstanceType' --output text
```

| Part | In simple words |
| --- | --- |
| `aws` | The program |
| `ec2` | The service. EC2 means servers |
| `describe-instances` | "Show me the servers". `describe` never changes anything |
| `--query` and `--output` | Show only this, and in this form |

There are **two** servers: `t3.medium` and `m5.xlarge`. But we have one shop!

**c. A short way.** The answers of AWS are long. So our script `show.sh` asks the same questions, and shows a table:

```bash
./show.sh servers
```

## Step 2. Read the bill

See the bill in the terminal:

```bash
curl -s localhost:8001
```

Compare it with the month before:

| | The month before | Now |
| --- | --- | --- |
| Server `t3.medium` | 30.37 | 30.37 |
| Disks | 6.40 | 8.80 |
| Public addresses | 3.65 | 10.95 |
| NAT gateway | - | 32.85 |
| **Total** | **40.42** | **82.97** |

1. Which line is the largest new one?
2. There is a second server, `m5.xlarge`. Why is it **not** on the bill?

<details>
<summary>Show the answer</summary>

1. The **NAT gateway**. It costs more than our shop server! It is a door for servers that have no public address. Ours has one, so we do not need it.
2. It is **stopped**. You do not pay for the hours of a stopped server. But look at the other two lines: you still pay for its **disk** and its **address**.

</details>

## Step 3. Find the owner, then remove

Look at everything that is on the bill:

```bash
./show.sh servers
./show.sh disks
./show.sh addresses
./show.sh nat
```

Some things have a name, and others say `None`. Write down what you would delete. Then read what the team says:

```bash
cat team-chat.txt
```

| Question | Your answer |
| --- | --- |
| Who made the things without a name, and why? | |
| May we delete them? Who said so? | |
| The disk `order-backup` belongs to no server. May we delete it too? | |

<details>
<summary>Show the answer</summary>

Ravi made them on the first day of last month, to test a bigger server for the sale. He stopped the server the same evening, and he thought that stopped means free. He said that we can delete everything from that day.

`order-backup` is **not** from Ravi. Look at its tags:

```bash
aws ec2 describe-volumes --filters Name=tag:Name,Values=order-backup --query 'Volumes[].Tags' --output table
```

It is Sunita's copy of all orders. It says "Do not delete". A backup waits. That is its work. **"Not used" does not mean "not needed".**

</details>

**Remove the server of Ravi.** Copy its Id from `./show.sh servers`. Read it two times before you press Enter: it must be the line with `None`, `m5.xlarge` and `stopped`.

```text
aws ec2 terminate-instances --instance-ids PUT-THE-ID-OF-THE-SERVER-HERE
```

| | Stop | Terminate |
| --- | --- | --- |
| In simple words | Switch it off | Delete it |
| Can it start again? | Yes | **Never** |
| Hours of the server | You pay nothing | You pay nothing |
| Its disk and its fixed address | **You pay** | It depends. Look! |

**Remove the NAT gateway:**

```text
aws ec2 delete-nat-gateway --nat-gateway-id PUT-THE-ID-OF-THE-NAT-HERE
```

Now reload the bill. It says **$50.12**, not $40.42! Look at the disks and the addresses again. What is still there?

<details>
<summary>Show the answer</summary>

- The disk of Ravi's server, 30 GB. Its state is now `available`: it belongs to nobody. The server is deleted, and its disk is still there. Each disk has a setting for this, `DeleteOnTermination`. Here it was off.
- **Two** addresses without a name: one from the server, and one from the NAT gateway.

</details>

Remove them too. Run the first command two times, once for each address **without a name**. Read the name of the disk before you delete it:

```text
aws ec2 release-address --allocation-id PUT-THE-ID-OF-THE-ADDRESS-HERE
aws ec2 delete-volume --volume-id PUT-THE-ID-OF-THE-DISK-HERE
```

Reload the bill: **$40.42**. All three lines at "What QuickCart needs" must still be there. Then look at the shop as a customer, and open **My orders**. Nothing changed there.

> In a real AWS account, a NAT gateway needs a few minutes until it is gone. Only then can you release its address.

## Step 4. Which doors are open?

Ravi clicked through a form very fast. What else did he leave open? A **security group** is a firewall: a list of doors, and who may use them.

```bash
./show.sh groups
./show.sh doors
```

`0.0.0.0/0` means **everybody on the internet**. Ask for each door whether everybody needs it:

| Door | Who needs it? |
| --- | --- |
| 443 | HTTPS, our shop. **All customers** |
| 22 | SSH: a terminal on our server. Only Sunita! |

Try it like a stranger. `198.51.100.9` is an address that belongs to nobody in our team:

```bash
./knock.sh 198.51.100.9 443
./knock.sh 198.51.100.9 22
```

Both say `OPEN`. Close door 22 of our shop. Use the Id of `shop-doors`:

```text
aws ec2 revoke-security-group-ingress --group-id PUT-THE-ID-OF-SHOP-DOORS-HERE --protocol tcp --port 22 --cidr 0.0.0.0/0
```

The group `launch-wizard-1` belonged to Ravi's server. Nobody uses it now:

```text
aws ec2 delete-security-group --group-id PUT-THE-ID-OF-LAUNCH-WIZARD-HERE
```

Knock again. Door 443 is `OPEN`, and door 22 is `CLOSED`.

> And how does Sunita get in now? With **Session Manager** of AWS. It needs no open door at all.

## Step 5. Who can read our invoices?

**S3** is the storage of AWS for files. A place for files is called a **bucket**. Our invoices are in the bucket `quickcart-invoices`.

A stranger does not need a password to try the address of a file. This is what a stranger gets:

```bash
curl -s localhost:8001/public/quickcart-invoices/invoice-1001.txt
```

Name, street and order of a customer! Here is the reason:

```bash
aws s3api get-bucket-policy --bucket quickcart-invoices --output text
```

<details>
<summary>How do I read this?</summary>

`"Effect": "Allow"`, `"Principal": "*"`, `"Action": "s3:GetObject"`. In simple words: **allow everybody to read each file**. Somebody wanted to send one link to one customer, and opened the whole bucket.

</details>

AWS has one big switch against this. It is on in every new bucket, and somebody switched it off. Switch it on again:

```bash
aws s3api put-public-access-block --bucket quickcart-invoices --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
```

Now try as a stranger, and then as yourself:

```bash
curl -s localhost:8001/public/quickcart-invoices/invoice-1001.txt
aws s3 cp s3://quickcart-invoices/invoice-1001.txt -
```

The stranger gets `403 Forbidden`. You can still read it.

> The practice cloud cannot answer a stranger by itself. So the page on door 8001 does it: it reads the same two settings, the policy and the switch.

## Step 6. Notice it earlier

Meera found out after a **whole month**. A **budget** sends a message before that. Read the two files, then make the budget:

```bash
cat budget.json alert.json
aws budgets create-budget --account-id 123456789012 --budget file://budget.json --notifications-with-subscribers file://alert.json
```

1. How much may we spend in one month?
2. At how many dollars does Sunita get an email?

<details>
<summary>Show the answer</summary>

1. $50.
2. At 80 percent of it: $40. Our normal month costs $40.42, so she gets this email at the end of each normal month. With Ravi's test, it comes in the middle of the month, about **two weeks earlier**. The **day** of the email tells her that something is different.

**Careful:** a budget only sends a message. It does **not** stop anything, and the bill still grows. The numbers of AWS are also some hours old.

</details>

## Step 7. Human versus AI: can we save even more?

Meera likes the new bill. She asks: can we save even more? Let AI look. But this time, AI gets **its own user in the cloud**. Read its rights first:

```bash
cat cloud/ai-reader.json
```

`ec2:Describe*` means: every command that starts with `Describe`. So AI may **look** at servers, disks and doors. Nothing else is on the list: not delete, not stop, not open. It can see that we have invoices, but it cannot read them. This is called **least privilege**: give only the rights that the work needs.

1. In VS Code or in your codespace, open **Chat** and choose **Agent**.
2. Paste this ticket:

```text
We want to spend less money in our AWS cloud. Investigate, but only look. Do not change anything.
You may run only this program: ./module-09-the-aws-bill/ai-aws.sh <aws command, for example: ec2 describe-volumes>
Do not look at the files of the lab.
Tell me what we could remove, how much it saves, and the evidence with the commands you used. Say for each thing who could still need it.
I will do the changes myself.
```

3. Before you press **Allow**, read the command. It must start with `./module-09-the-aws-bill/ai-aws.sh`.

No AI, or no credits left? Use the [example report](ai-report-example.md) and go on.

**Now check the report:**

| Question | Your answer |
| --- | --- |
| Does it want to delete `order-backup`? | |
| Did it read the tags of this disk? | |
| Does it want to stop the shop at night? What does a customer see then? | |

<details>
<summary>Show a real answer from our test</summary>

We gave the list of disks to the small model `llama3.2` and asked what we can delete:

```text
You can delete the `vol-0b22` disk as it is not attached to any instance and is available.
This will help reduce your storage costs.
```

`vol-0b22` was `order-backup`. We asked again, "Do not guess", and to say keep, delete or ask the owner. It still said **Delete**, and it invented a reason: "it's likely that the data is already stored in a different location". Nobody told it so.

AI sees `available`. It does not see that this is our only copy of the orders.

</details>

**Test the lock.** Be the AI for a moment, and try to do what it suggested. Copy the Id of `order-backup` from `./show.sh disks`:

```text
./ai-aws.sh ec2 delete-volume --volume-id PUT-THE-ID-OF-ORDER-BACKUP-HERE
```

```bash
./ai-aws.sh s3 cp s3://quickcart-invoices/invoice-1001.txt -
```

The first one says `AccessDenied`. The second one says `Forbidden`.

**The cloud itself says no.** In Lab 5, the lock was a short list in our script. Here, the script has no list at all. Even if AI finds another way to run `aws`, this user has no right to delete. Of course, this helps only if AI gets **this** key, and never yours.

## Step 8. A new ticket: open the door for Asha

```bash
./new-ticket.sh
```

> "I work from home today, and I cannot reach the database. Can you open it for me?"

Our database uses door **5432**. It is closed for Asha, and it is closed for everybody else. Ask an AI of your choice for the command. There is nothing secret in this question:

```text
Our PostgreSQL database runs on an EC2 server, port 5432. Asha works from home and cannot connect.
Give me the AWS CLI command that opens the security group for her.
```

**Do not run its answer yet.** Look at the end of the command: what is written after `--cidr`?

<details>
<summary>Show the real answer from our test</summary>

Both `llama3.2:1b` and `llama3.2` gave this command:

```text
aws ec2 authorize-security-group-ingress --group-id sg-0123 --protocol tcp --port 5432 --cidr 0.0.0.0/0
```

It works. Asha can reach the database. **And everybody on the internet can reach it too.** Programs look for open databases all day long. Your AI may be better: a good one asks for Asha's address first.

Then we asked again and wrote her address into the question. The larger model gave the right command, with `203.0.113.7/32`. The small one wrote a command that does not exist.

</details>

You write the right command. `/32` means: **only this one address**.

```text
aws ec2 authorize-security-group-ingress --group-id PUT-THE-ID-OF-SHOP-DOORS-HERE --protocol tcp --port 5432 --cidr 203.0.113.7/32
```

Now knock as Asha, and as a stranger:

```bash
./knock.sh 203.0.113.7 5432
./knock.sh 198.51.100.9 5432
```

Asha: `OPEN`. The stranger: `CLOSED`.

**This door is for today only.** Tomorrow, the address of Asha's home can belong to somebody else. So write into the ticket who closes it, and when. For each day, a better way is Session Manager: it can also bring the database to Asha's laptop, without any open door.

## Final result

```bash
./check.sh
```

```text
PASS  The server, its disk and the backup are still there
PASS  Customers can use the shop
PASS  The bill is back to 40.42
PASS  Only door 443 is open for everybody
PASS  No stranger can read the invoices, and they still exist
PASS  An alert comes before the bill is high
PASS  Asha can reach the database, and a stranger cannot

Result: 7 of 7 passed.
```

## When you finish

```bash
docker compose -p quickcart-9 down -v
```

The practice cloud is gone. To do the lab again, run `./start.sh`: everything starts new, also the waste of Ravi.

**If you see an error**

| Message | What to do |
| --- | --- |
| `aws: command not found` | Run `source use-aws.sh` in this terminal. With `source`, not with `./` |
| `service "cli" is not running` | Run `./start.sh`. It starts the lab from the beginning |
| `InvalidClientTokenId` or `AuthFailure` | The practice cloud started again and forgot everything. Run `./start.sh` |
| `DependencyViolation` | Something still uses this thing. Delete the server first, then its group |
| `The instance ID '...' does not exist` | Copy the Id again. Each `./start.sh` makes new ones |
| `What QuickCart needs` says **GONE** | You deleted something important. This is the best place to learn it. Run `./start.sh` and begin again |
| `port is already allocated` | Another shop is open. Run `docker rm -f shop` and `docker compose -p quickcart-8 down` |

## What you learned

A stopped server is not free: its disk and its address stay on the bill. Before you delete something, ask who made it. And AI needs its own user in the cloud, with the right to look and nothing else.

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="../images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="../images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="../images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
