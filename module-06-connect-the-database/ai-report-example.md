# An example of an AI report for Lab 6

Use this if you have no AI credits left, or if AI is not available. The report of your own AI has other words, and it may contain mistakes.

```text
Problem:  The shop runs, but every product shows an error.
Cause:    The database refuses the password of the shop. The password in .env is new, but the database still has
          the old one. PostgreSQL reads POSTGRES_PASSWORD only when its database is new and empty.
Evidence: status              ->  shop is Up, db is Up (healthy)
          logs shop           ->  ERROR ... database at db:5432: password authentication failed
          knock db            ->  Somebody answers. So the name and the network are right
          volumes             ->  quickcart_orders exists, so the database was not new
Fix:      Option A: docker compose down -v, then docker compose up -d. The database starts again with the new password.
          Option B: change the password inside the database with ALTER USER.
```

Check it like a real one: run `../ai-look.sh logs shop` and `../ai-look.sh knock db` yourself.

**Look at Option A again before you use it.** What does `-v` delete? The answer is in Step 8 of the lab.
