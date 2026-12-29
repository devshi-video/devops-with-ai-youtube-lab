# Lab 2. Set up your machine

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/devshi-video/devops-with-ai-youtube-lab?quickstart=1&devcontainer_path=.devcontainer%2Fmodule-02%2Fdevcontainer.json)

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
docker run --rm -d --name first-web -p 8080:80 nginx
```

Open port 8080 (**Ports** tab in a codespace). You should see **Welcome to nginx!** Then stop it:

```bash
docker stop first-web
```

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

Stuck? See [SOLUTION.md](SOLUTION.md).
