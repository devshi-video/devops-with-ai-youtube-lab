# Solution: Lab 2

| FAIL line | Fix |
| --- | --- |
| Git knows your name and email | `git config --global user.name "Your Name"` and `git config --global user.email "you@example.com"` |
| Docker is running | Open Docker Desktop. On Linux: `sudo systemctl start docker`. In a codespace, wait a minute, then rebuild the container if it still fails |
| Ollama is installed | Do step 3 |
| An AI model is downloaded | Start `ollama serve` in a second terminal, then run `ollama pull llama3.2:1b` |

**Final result:** `Result: 8 of 8 passed. You are ready for Module 3.`

**About the AI answers:** there is no single correct result. A small model can say 63, 65 or something else for the first prompt. Write down what you really saw.
