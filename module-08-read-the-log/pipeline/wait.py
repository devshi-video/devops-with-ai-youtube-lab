"""Asks the shop again and again until it answers, at most 300 times."""
import sys
import time
import urllib.request

address = sys.argv[1]
for number in range(1, 301):
    now = time.strftime("%H:%M:%S")
    print(f"{now} INFO try {number} of 300: asking {address}")
    try:
        urllib.request.urlopen(address, timeout=3).close()
        print(f"{now} INFO the shop answers"); break
    except OSError as problem:
        reason = getattr(problem, "reason", problem)
        print(f"{now} ERROR {address}: {getattr(reason, 'strerror', None) or reason}")
        time.sleep(0.2)
else: sys.exit(f"{now} ERROR gave up after 300 tries")
