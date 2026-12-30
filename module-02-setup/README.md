# Lab 2. Onboarding Setup Issues - Set up your machine

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-02%2Fdevcontainer.json)

> **First time?** [Set your idle timeout to 15 minutes and your retention period to 7 days](https://github.com/settings/codespaces), before you click the button. [Why?](../README.md#set-this-once-before-your-first-lab)

**Time:** 20 to 30 minutes, mostly downloads. **Goal:** get 8 of 8 on the check.

In a codespace, Git, Python and Docker are already installed. You add the AI part. On your own laptop, first follow the student guide for your system.

## Step 1. See what is missing

```bash
cd module-02-setup
./check-setup.sh
```

Every `FAIL` line tells you what to do. In a new codespace, you should see at least the two Ollama lines fail.

## Step 2. Run your first container

```bash
docker run --rm hello-world
docker run --rm -d --name shop -p 8080:8000 ghcr.io/devshi-video/quickcart
```

The second line opens **the whole QuickCart shop**, and you installed neither Python nor any library for it. Sunita packed it into a box for the team.

Open <http://localhost:8080>. In a codespace, use the **Ports** tab and port 8080. Log in as **shreya** with the password **test**, and buy something. Then look at what the shop wrote, and stop it:

```bash
docker logs shop
docker stop shop
```

How such a box is made, you learn in Module 5.

## Step 3. Install Ollama, after reading the script

```bash
curl -fsSL https://ollama.com/install.sh -o install-ollama.sh
less install-ollama.sh        # press q to leave
sh install-ollama.sh
```

In a codespace, open a **second terminal** and leave this running:

```bash
ollama serve
```

In the first terminal, download the AI model (1.3 GB):

```bash
ollama pull llama3.2:1b
```

## Step 4. Human versus AI

The right answer is 65. Run each one three times.

```bash
ollama run llama3.2:1b "The notebook costs 60. Increase the price by 5. What is the new price?"
ollama run llama3.2:1b "The notebook costs 60 rupees. Increase the price by 5 rupees, not 5 percent. What is the new price in rupees?"
```

| Question | First prompt | Second prompt |
| --- | --- | --- |
| How many times out of 3 did it say 65? | | |
| Did it add something you did not ask for? | | |

## Final result

```bash
./check-setup.sh
```

```text
Result: 8 of 8 passed. You are ready for Module 3.
```

## If a line still says FAIL

<details>
<summary>Show the fix for each line</summary>

| FAIL line | Command or step |
| --- | --- |
| Git knows your name and email | `git config --global user.name "Your Name"` and then `git config --global user.email "you@example.com"` |
| Docker is running | Laptop: open Docker Desktop. Linux: `sudo systemctl start docker`. Codespace: wait one minute and check again |
| Ollama is installed | Do Step 3 |
| An AI model is downloaded | Run `ollama serve` in a second terminal, then `ollama pull llama3.2:1b` in the first |

</details>

---

**Follow Devshi Tech:** <a href="https://www.youtube.com/@Devshi_Tech"><img src="../images/youtube.svg" width="18" height="18" alt=""> YouTube</a> &nbsp; <a href="https://www.instagram.com/devshi_tech/"><img src="../images/instagram.svg" width="18" height="18" alt=""> Instagram</a> &nbsp; <a href="https://www.facebook.com/profile.php?id=61597730237270"><img src="../images/facebook.svg" width="18" height="18" alt=""> Facebook</a>
