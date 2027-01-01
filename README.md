# DevOps with AI: labs

Hands-on labs for the YouTube course. Each lab has its own button. Click it to open a ready Linux workspace in your browser, with nothing to install.

| Module | Lab | Start |
| --- | --- | --- |
| 1 | [Understanding DevOps and AI's Role - One missed file breaks the shop](module-01-price-change/README.md) | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-01%2Fdevcontainer.json) |
| 2 | [Onboarding Setup Issues - Set up your machine](module-02-setup/README.md) | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-02%2Fdevcontainer.json) |
| 3 | [Server Storage Exhausted - The disk is full](module-03-disk-full/README.md) | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-03%2Fdevcontainer.json) |
| 4 | [Exposed Database Credentials - A password was pushed to GitHub](module-04-leaked-password/README.md) | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-04%2Fdevcontainer.json) |
| 5 | [Environment Inconsistencies - Pack the shop in a box](module-05-pack-the-shop/README.md) | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-05%2Fdevcontainer.json) |
| 6 | [Database Connection Failures - Connect the shop to its database](module-06-connect-the-database/README.md) | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-06%2Fdevcontainer.json) |
| 7 | [Pricing Bug in Production - Catch a wrong price before the customers do](module-07-test-the-price/README.md) | [Make your own copy first](module-07-test-the-price/README.md#before-the-story-your-own-copy-and-the-shop) |
| 8 | [Massive Build Logs - Find the real cause in 2,000 lines](module-08-read-the-log/README.md) | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-08%2Fdevcontainer.json) |
| 9 | [Unexpected Cloud Spending - Find the waste in the AWS bill](module-09-the-aws-bill/README.md) | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-09%2Fdevcontainer.json) |
| 10 | [Destructive Infrastructure Changes - Read the plan before the server is gone](module-10-the-terraform-plan/README.md) | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-10%2Fdevcontainer.json) |
| 11 | [Botched Release - Go back, and release again safely](module-11-the-friday-release/README.md) | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-11%2Fdevcontainer.json) |
| 12 to 16 | Coming | |

## Set this once, before your first lab

A codespace uses your free hours while it runs, and your free storage until it is deleted. Two settings take care of both. They take one minute.

**[Open your Codespaces settings](https://github.com/settings/codespaces)** (sign in to GitHub first), scroll down, and change these two:

| Setting | Type this | What it does |
| --- | --- | --- |
| **Default idle timeout** | `15` minutes | Stops the codespace when you do nothing for 15 minutes. The normal value is 30. Your files stay |
| **Default retention period** | `7` days | Deletes a stopped codespace after 7 days. The normal value is 30 |

Click **Save** after each one.

- **Do this before you create a codespace.** The new values are only for codespaces that you create afterwards.
- **Why not 0 days?** With `0`, GitHub deletes the codespace as soon as it stops. If you watch the video for 15 minutes without typing, your work is gone. Use `0` only if you finish every lab in one go.
- **When a codespace stops:** open it again at [github.com/codespaces](https://github.com/codespaces). Your files are there, but start the shop again with the lab's start command.
- **When you finish a lab:** you can delete it yourself on the same page. Select the three dots, then **Delete**.

## How to use a lab

1. Click the button, then **Create new codespace**. The first start takes a few minutes.
2. Follow the lab's README, which opens for you.
3. Run `check.sh` (Module 2: `check-setup.sh`) to see whether your fix works.
4. If you are stuck, open **Show the answer** inside the step. Try it yourself first.

The codespace is created in **your own** GitHub account and already has the lab files and tools. You do not need to clone or copy this repository. **Module 7 is different:** there you make your own copy with **Use this template**, because you build a pipeline in it. Start the codespace from your copy (**Code → Codespaces → three dots → New with options**), because the buttons above always open this original repository.

**Free limit:** GitHub Free accounts get [120 compute hours a month](https://docs.github.com/en/billing/concepts/product-billing/github-codespaces). A 2-core machine uses two per hour, so that is 60 hours. When you finish, stop or delete it at [github.com/codespaces](https://github.com/codespaces).

## Codespaces or your own computer?

Both work, and the lab steps are the same. Codespaces is the easy way, because everything is installed. On your own computer, you use no free hours.

| Lab | You need on your own computer |
| --- | --- |
| **1** | Python 3. On Ubuntu also `sudo apt install -y python3-venv` |
| **2** | Nothing yet. This module installs Git, Python, Docker and a free AI model |
| **3** | Docker. The practice server runs inside it, so your own disk stays safe |
| **4** | Git and Python. The lab gets the rest by itself |
| **5** | Docker |
| **6** | Docker, and Python 3 for one small test program |
| **7** | Docker, Git and Python 3. On Ubuntu also `sudo apt install -y python3-venv` |
| **8** | Docker and Python 3. Ollama from Module 2 for the AI steps, with saved answers if you do not have it |
| **9** | Only Docker. No AWS account. A practice cloud runs on your computer |
| **10** | Only Docker. Terraform runs in a container. No AWS account |
| **11** | Docker and Python 3. Your own copy from Module 7 for the last step, with a way for people who skipped it |

Finish Module 2 first, then get the labs:

```bash
git clone https://github.com/devshi-video/devops-with-ai-youtube-lab.git
cd devops-with-ai-youtube-lab
```

- **Windows:** use the Ubuntu window from Module 2, not PowerShell.
- **The shop** opens at `http://localhost:8000`.
- **New labs:** run `git pull` in this folder to get them.

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
