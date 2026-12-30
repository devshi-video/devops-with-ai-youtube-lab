"""What can be different on each computer. The values come from outside, as environment variables."""
import os

SHOP_NAME = "QuickCart"
PORT = int(os.environ.get("PORT", "8000"))
DATABASE_FILE = os.environ.get("DATABASE_FILE", "quickcart.db")
PASSWORD = os.environ.get("DB_PASSWORD", "")
