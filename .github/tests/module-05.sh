set -ex
no() { if "$@"; then echo "This should have failed: $*"; exit 1; fi; }
cd module-05-pack-the-shop
no ./check.sh
echo "=== warm-up from the README"
sed -n '/^## Warm-up/,/^## Step/p' README.md | sed -n '/^```bash/,/^```/p' | sed '/^```/d; s/^curl/sleep 2; curl/' > /tmp/warm.sh; cat /tmp/warm.sh; bash -ex /tmp/warm.sh
no docker inspect web
cd shop; no python3 shop.py; no ../address.sh
order() { curl -s -w ' %{http_code}' -H 'Content-Type: application/json' -d '{"notebook":1,"pen":2}' localhost:8000/order; }
page() { curl -fs -H 'Accept: text/html' localhost:8000 | grep -q "$1"; }
echo 'flask==3.1.3' > requirements.txt
cat > Dockerfile <<'D'
FROM python:3.13-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["python", "shop.py"]
D
cp env.example .env
docker build -t quickcart:1 .
docker run -d --name shop -p 8000:8000 quickcart:1; sleep 3; docker ps; docker ps -a; docker logs shop
docker rm shop
docker run -d --name shop -p 8000:8000 --env-file .env quickcart:1; sleep 3; docker ps; curl -fs localhost:8000; ../address.sh
page "user root"; page '"pen": 10'; order | grep -q " 200"; docker logs shop 2>&1 | grep "New order"
docker rm -f shop
docker run --rm quickcart:1 whoami; docker run --rm quickcart:1 cat .env
echo "=== cache"; sed -i 's/PEN = 10/PEN = 12/' prices.py; docker build -t quickcart:1 . 2>&1 | grep -E "CACHED|DONE|^#[0-9]+ \["
printf '.env\n.git\n__pycache__/\n' > .dockerignore
cat > Dockerfile <<'D'
FROM python:3.13-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
RUN useradd --create-home shop
COPY . .
USER shop
CMD ["python", "shop.py"]
D
docker build -t quickcart:2 .
docker run --rm quickcart:2 whoami; docker run --rm quickcart:2 ls -a; no docker run --rm quickcart:2 cat .env
docker run -d --name shop -p 8000:8000 --env-file .env quickcart:2; sleep 3; page "user shop"; page '"pen": 12'; order | grep -q " 200"; docker rm -f shop
../check.sh
echo "=== AI version"; cp ../Dockerfile.ai /tmp/; docker build -f ../Dockerfile.ai -t quickcart:ai .
docker run --rm quickcart:ai whoami; docker history --no-trunc quickcart:ai | grep PASSWORD
docker images
