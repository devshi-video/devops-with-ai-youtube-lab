# An example of an AI report for Lab 4

Use this if you have no AI credits left, or if AI is not available. The report of your own AI has other words, and it may contain mistakes.

```text
Problem:  Yes, a password is still in the history. The newest version of settings.py is clean, but an older commit is not.
Where:    settings.py, in the commit "Fix the shop on my laptop", by Ravi, at 21:55.
Evidence: git log -p -- settings.py  ->  +PASSWORD = "shop-pass-2026"
          The next commit, "Remove the password", only changed the newest version.
First:    Change the database password now. Then move it out of the code, and clean the history last.
```

Check it like a real one: run `git log -p -- settings.py` yourself, and try the password on the `/database` page.
