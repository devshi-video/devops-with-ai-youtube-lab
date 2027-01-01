# An example of an AI report for Lab 9

Use this if you have no AI credits left, or if AI is not available. The report of your own AI has other words, and it may contain mistakes.

```text
Looked at: servers, disks, addresses, NAT gateways, rules and storage, with ai-aws.sh.

Finding 1: The disk "order-backup" (50 GB) has the state "available". No server uses it.
           Saving: about $4 a month.
           Suggestion: delete it.
Finding 2: The server quickcart-shop (t3.medium) runs all day and all night.
           Saving: about $15 a month, if it stops every night.
           Suggestion: stop it from 10 p.m. to 8 a.m.
Finding 3: No NAT gateway and no unused address. Nothing to do.
```

Check it like a real one: run `./show.sh disks` yourself, and read the **tags** of this disk before you believe Finding 1. Then think about a customer at 11 p.m. before you believe Finding 2.
