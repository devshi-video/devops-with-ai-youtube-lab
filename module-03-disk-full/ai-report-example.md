# An example of an AI report for Lab 3

Use this if you have no AI credits left, or if AI is not available. It shows what a good report looks like. The report of your own AI has other words, and it may contain mistakes.

```text
Problem:  Orders fail, because the disk of the shop is 100% full.
Cause:    Debug logging is on (DEBUG=on), and logs/debug.log has grown to 49 MB on a 60 MB disk.
Evidence: grep ERROR logs/app.log  ->  No space left on device
          df -h .                  ->  100%
          ls -l logs               ->  debug.log, 49 MB
          sudo open-files          ->  python3 has debug.log open
Fix:      Empty the file with truncate, set DEBUG=off, and restart the shop.
```

Check it like a real one: run two of its commands yourself before you do the fix.
