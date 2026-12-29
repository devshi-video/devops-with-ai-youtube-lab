"""Opens the QuickCart shop at http://localhost:8000. Press Ctrl+C to close it."""
from http.server import BaseHTTPRequestHandler, HTTPServer

import cart
import invoice
import product_page

PAGE = f"""<!doctype html><meta charset="utf-8"><title>QuickCart</title>
<body style="font-family:sans-serif;max-width:480px;margin:60px auto;font-size:22px">
<h1 style="color:#0b4f6c">QuickCart</h1>
<p><b>{product_page.show()}</b></p>
<p>Cart, 2 notebooks: ₹{cart.total(2)}</p>
<p>{invoice.bill(2)}</p></body>"""

class Shop(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.end_headers()
        self.wfile.write(PAGE.encode())

if __name__ == "__main__":
    print("The shop is open: http://localhost:8000")
    print(product_page.show(), flush=True)
    try:
        HTTPServer(("", 8000), Shop).serve_forever()
    except KeyboardInterrupt:
        print("\nThe shop is closed.")
