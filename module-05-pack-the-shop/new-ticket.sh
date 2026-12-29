#!/usr/bin/env bash
# A new ticket: Ravi made version 3 last night. The container runs, but the store does not open.
set -e
cd "$(dirname "$0")"
rm -rf version-3; mkdir version-3; cd version-3
cp ../shop/prices.py ../shop/shop.html .
sed -e 's/host="0.0.0.0", port=8000).*/host="127.0.0.1", port=8000)/' ../shop/shop.py > shop.py
echo "flask==3.1.3" > requirements.txt
printf '%s\n' 'FROM python:3.13-slim' 'WORKDIR /app' 'COPY requirements.txt .' 'RUN pip install --no-cache-dir -r requirements.txt' 'RUN useradd --create-home shop' 'COPY . .' 'USER shop' 'CMD ["python", "shop.py"]' > Dockerfile
echo "Packing version 3. This can take a minute."
docker build -q -t quickcart:3 . >/dev/null
docker rm -f shop >/dev/null 2>&1 || true
docker run -d --name shop -p 8000:8000 -e DB_PASSWORD=practice-only-123 quickcart:3 >/dev/null
sleep 2
echo
echo "New ticket from Meera: \"Since the new version last night, the store does not open at all.\""
