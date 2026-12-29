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
echo "=== a new ticket for AI"
../new-ticket.sh; docker ps; no page Notebook
look() { echo "+ ai: $*"; (cd ../..; ./module-05-pack-the-shop/ai-look.sh "$@"); }
look list; look state; look images; look files; look logs | tee /tmp/l; grep -q 'http://127.0.0.1:8000' /tmp/l; ! grep -q 'all addresses' /tmp/l
look read shop.py | grep 'host="127.0.0.1"'; no look visit; no look delete; no look read .env; no look read ../etc/passwd; no look
no sh -c '../ai-look.sh state | grep practice-only'
(cd ../version-3; sed -i 's/127.0.0.1/0.0.0.0/' shop.py; docker build -q -t quickcart:4 .; docker rm -f shop; docker run -d --name shop -p 8000:8000 -e DB_PASSWORD=practice-only-123 quickcart:4)
sleep 3; page 'user shop'; order | grep -q " 200"; look visit; docker rm -f shop
echo "=== AI version"; cp ../Dockerfile.ai /tmp/; docker build -f ../Dockerfile.ai -t quickcart:ai .
docker run --rm quickcart:ai whoami; docker history --no-trunc quickcart:ai | grep PASSWORD
docker images
