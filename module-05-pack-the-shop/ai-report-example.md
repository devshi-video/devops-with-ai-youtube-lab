# An example of an AI report for Lab 5

Use this if you have no AI credits left, or if AI is not available. The report of your own AI has other words, and it may contain mistakes.

```text
Problem:  The container runs, but the store does not answer on port 8000.
Cause:    The app listens on 127.0.0.1. Inside a container, that means "only visitors from inside this container".
Evidence: list          ->  shop is Up, 0.0.0.0:8000->8000/tcp
          visit         ->  the connection is closed without an answer
          logs          ->  Running on http://127.0.0.1:8000
          read shop.py  ->  app.run(host="127.0.0.1", port=8000)
Fix:      Change the host to "0.0.0.0" in shop.py, build a new image and start a new container.
```

Check it like a real one: run `../ai-look.sh logs` and `../ai-look.sh visit` yourself before you do the fix.
