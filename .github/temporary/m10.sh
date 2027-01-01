cd module-10-the-terraform-plan; ./start.sh; cat box/apply.log; source use-terraform.sh; cd live; terraform version; say() { echo; echo "@@@ $*"; }
orders() { docker exec quickcart-live-database psql -U quickcart -Atc 'select count(*) from orders'; }
sleep 3; python3 ../../quickcart-shop/test-order.py; orders
say second plan; terraform plan -no-color; terraform state list; ls -la; grep -c practice-only terraform.tfstate
say hostname; cp main.tf a.tf.bak; sed -i 's/"server-1"/"quickcart-database"/' main.tf; terraform plan -no-color | tee /tmp/plan1; cp a.tf.bak main.tf
say backup; docker exec quickcart-live-database pg_dump -U quickcart --clean --if-exists quickcart > orders-backup.sql; wc orders-backup.sql
say own disk; python3 - <<'P'
s=open('main.tf').read()
s=s.replace('''# The server of the database''','''resource "docker_volume" "orders" {
  name = "quickcart-${var.place}-orders"

  lifecycle {
    prevent_destroy = true
  }
}

# The server of the database''',1).replace('''    aliases = ["db"]
  }
''','''    aliases = ["db"]
  }

  volumes {
    volume_name    = docker_volume.orders.name
    container_path = "/var/lib/postgresql"
  }
''',1); open('main.tf','w').write(s)
P
terraform plan -no-color | tail -45; terraform apply -auto-approve -no-color | tail -15; sleep 6; orders; docker exec -i quickcart-live-database psql -q -v ON_ERROR_STOP=1 -U quickcart quickcart < orders-backup.sql; echo restore $?; orders
say rename hostname now; sed -i 's/"server-1"/"quickcart-database"/' main.tf; terraform plan -no-color | grep -E '^ *#|forces|^Plan|mount'; terraform apply -auto-approve -no-color | tail -8; sleep 5; orders; docker exec quickcart-live-database hostname; terraform plan -no-color | tail -5
say prevent destroy; sed 's/-orders"/-order-disk"/' main.tf > x; cp main.tf a.tf.bak; cp x main.tf; rm x; terraform plan -no-color; cp a.tf.bak main.tf; terraform plan -destroy -no-color | tail -12
say drift; docker update --restart=no quickcart-live-shop; terraform plan -no-color; terraform apply -auto-approve -no-color | tail -4; docker inspect quickcart-live-shop --format '{{.HostConfig.RestartPolicy.Name}}'
say drift2 removed by hand; docker rm -f quickcart-live-shop; terraform plan -no-color | grep -E '^ *#|^Plan'; terraform apply -auto-approve -no-color | tail -3
say lost state; mv terraform.tfstate s; terraform plan -no-color | grep -E '^ *#|^Plan'; mv s terraform.tfstate
say label; sed -i 's/"docker_volume" "orders"/"docker_volume" "order_disk"/; s/docker_volume.orders/docker_volume.order_disk/' main.tf; terraform plan -no-color | tee /tmp/plan2
say moved; printf '\nmoved {\n  from = docker_volume.orders\n  to   = docker_volume.order_disk\n}\n' >> main.tf; terraform plan -no-color; 
say read only door; docker run -d --name look -e POST=0 -e CONTAINERS=1 -e IMAGES=1 -e NETWORKS=1 -e VOLUMES=1 -e INFO=1 -v /var/run/docker.sock:/var/run/docker.sock:ro --network quickcart-live tecnativa/docker-socket-proxy:latest; sleep 3
ro() { docker run --rm --network quickcart-live -e DOCKER_HOST=tcp://look:2375 -v "$PWD:/work:ro" -w /work hashicorp/terraform:latest "$@"; }
ro plan -lock=false -no-color | tail -12; sed -i 's/"server-2"/"quickcart-shop"/' main.tf; ro plan -lock=false -no-color | grep -E 'forces|^Plan'; ro apply -lock=false -auto-approve -no-color 2>&1 | tail -12; docker ps --format '{{.Names}} {{.Status}}'
docker rm -f look; sed -i 's/"quickcart-shop"/"server-2"/' main.tf; say "moved without: really lost?"; python3 - <<'P'
s=open('main.tf').read(); open('main.tf','w').write(s[:s.index('\nmoved {')])
P
terraform apply -auto-approve -no-color | tail -12; sleep 6; orders
