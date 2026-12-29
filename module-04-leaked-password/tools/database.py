"""A pretend customer database for the lab. The real one would be PostgreSQL, which comes in Module 6."""
import hashlib, json, secrets, subprocess, sys, threading
from pathlib import Path

def store():                                                  # the folder "work", from wherever we are started
    here = Path(__file__).resolve().parent
    for folder in [here, *here.parents]:
        if (folder / "work" / "github.git").exists(): return folder / "work" / ".database.json"
    raise SystemExit("Run ./start.sh first.")

scramble = lambda text: hashlib.sha256(text.encode()).hexdigest()

def connect(password):
    data = json.loads(store().read_text())
    if scramble(password) != data["password"]:
        raise SystemExit("DatabaseError: wrong password")
    return data["customers"]

lock = threading.Lock()

def save_order(password, cart):
    connect(password)
    with lock:
        data = json.loads(store().read_text()); data["orders"] = data.get("orders", []) + [cart]
        store().write_text(json.dumps(data))

def set_password(new):
    data = {"customers": ["Anita, 98xxxxxx01", "Farhan, 98xxxxxx02", "Lakshmi, 98xxxxxx03"], "password": scramble(new)}
    store().write_text(json.dumps(data))

if __name__ == "__main__":
    if sys.argv[1:2] == ["create"]: set_password(sys.argv[2])
    elif sys.argv[1:2] == ["change-password"]:
        new = "shop-" + secrets.token_hex(8); set_password(new)
        live = store().parent.parent / "tools" / "live.sh"
        if live.exists(): subprocess.run([str(live), "start", new], check=True)       # Sunita gives the live store the new password
        print(f"The database password is changed. The new one is:\n\n{new}\n\nIt is shown only once. Sunita has given it to the live store too.")
