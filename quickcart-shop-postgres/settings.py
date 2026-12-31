"""What can be different on each computer. The values come from outside, as environment variables."""
import os

SHOP_NAME = "QuickCart"
PORT = int(os.environ.get("PORT", "8000"))

# Where is the database, and how do we log in to it?
DB_HOST = os.environ.get("DB_HOST", "localhost")
DB_PORT = int(os.environ.get("DB_PORT", "5432"))
DB_NAME = "quickcart"
DB_USER = "quickcart"
DB_PASSWORD = os.environ.get("DB_PASSWORD", "")
