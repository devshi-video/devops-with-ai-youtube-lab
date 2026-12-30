# The ready image of the QuickCart shop: ghcr.io/devshi-video/quickcart
FROM python:3.13-slim-bookworm
WORKDIR /app
COPY quickcart-shop/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
RUN useradd --create-home shop && mkdir /data && chown shop /data
COPY quickcart-shop/*.py quickcart-shop/shop.html ./
ENV DATABASE_FILE=/data/quickcart.db PYTHONDONTWRITEBYTECODE=1
USER shop
EXPOSE 8000
CMD ["python", "shop.py"]
