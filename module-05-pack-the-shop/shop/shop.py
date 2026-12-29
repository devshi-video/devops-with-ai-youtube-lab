"""The QuickCart shop, on port 8000. Press Ctrl+C to close it."""
import getpass
import os
import platform

from flask import Flask

import prices

password = os.environ["DB_PASSWORD"]          # a setting, not a part of the code (Module 4)
app = Flask(__name__)

@app.get("/")
def home():
    return f"""<!doctype html><meta charset="utf-8"><title>QuickCart</title>
<body style="font-family:sans-serif;max-width:480px;margin:60px auto;font-size:22px">
<h1 style="color:#0b4f6c">QuickCart</h1>
<p><b>Notebook: ₹{prices.NOTEBOOK}</b></p><p><b>Pen: ₹{prices.PEN}</b></p>
<p style="color:#52616f">Python {platform.python_version()}, user {getpass.getuser()}</p></body>
"""

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)        # 0.0.0.0 means: also accept visitors from outside the box
