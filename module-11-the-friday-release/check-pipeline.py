"""Looks for dangerous lines in a release pipeline. Use: python3 check-pipeline.py FILE
It knows only some simple rules. So it does not replace a person who reads the file."""
import re
import sys

text = open(sys.argv[1], encoding="utf-8").read()
lines = [line.split(" #")[0] for line in text.splitlines()]      # comments do not count
found = []

def look(pattern, problem):
    for number, line in enumerate(lines, 1):
        if re.search(pattern, line): found.append(f"Line {number}: {problem}\n          {line.strip()}")

look(r"(?i)secrets\.\w*(ACCESS_KEY|SECRET_KEY)\w*|AKIA[0-9A-Z]{16}", "A permanent AWS key. If it leaks, it works until somebody notices it. Use a role for a short time.")
look(r":latest\b", "An image without a version. You cannot go back to it.")
look(r"permissions:\s*write-all", "The pipeline may change everything.")
if not any(re.match(r"\s*permissions:", line) for line in lines): found.append("The file has no \"permissions\". Say what the pipeline may do.")
if not any(re.match(r"\s*environment:", line) for line in lines): found.append("The file has no \"environment\". Nobody is asked before it goes live.")

for problem in found: print("PROBLEM   " + problem)
print(f"\n{len(found)} problems found." if found else "No problem found. Now read it yourself.")
sys.exit(1 if found else 0)
