"""Plays a stranger on the internet: copies the repository, reads its whole history and tries every password in it."""
import os, re, subprocess, sys, tempfile
from pathlib import Path

LAB = Path(__file__).resolve().parent
if not (LAB / "work/quickcart.db").exists(): sys.exit("Run ./start.sh first.")
os.chdir(LAB / "work/server"); sys.path.insert(0, os.getcwd()); sys.dont_write_bytecode = True
import database

git = lambda *a: subprocess.run(["git", *a], capture_output=True, text=True).stdout
with tempfile.TemporaryDirectory() as tmp:
    git("clone", "-q", "--mirror", str(LAB / "work" / "github.git"), tmp + "/copy")
    history = git("-C", tmp + "/copy", "log", "-p", "--all")
found = sorted(set(re.findall(r'PASSWORD = "([^"]+)"', history)) - {"REMOVED"})
print("Stranger: I copied the repository and read its history.")
if not found: print("Stranger: I found no password. I leave."); sys.exit(0)
for password in found:
    print(f"Stranger: I found this password: {password}")
    try: customers = database.all_customers(password)
    except database.WrongPassword: print("Stranger: the database says no. This password is useless now."); continue
    print(f"Stranger: I AM IN. I can see {len(customers)} customers:"); print(*("   " + c for c in customers), sep="\n"); sys.exit(1)
