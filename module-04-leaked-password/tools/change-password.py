"""Gives the database a new password. Sunita gives it to the live store in the same moment."""
import os, secrets, subprocess, sys
from pathlib import Path

LAB = Path(__file__).resolve().parents[1]
if not (LAB / "work/quickcart.db").exists(): sys.exit("Run ./start.sh first.")
os.chdir(LAB / "work/server"); sys.path.insert(0, os.getcwd()); sys.dont_write_bytecode = True
import database

new = "shop-" + secrets.token_hex(8)
database.change_password(new)
subprocess.run([str(LAB / "tools/live.sh"), "start", new], check=True)
print(f"The database password is changed. The new one is:\n\n{new}\n\nIt is shown only once. Sunita has given it to the live store too.")
