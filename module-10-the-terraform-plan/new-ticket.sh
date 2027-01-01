#!/usr/bin/env bash
# A new ticket: Asha gives the disk a better name in the file.
cd "$(dirname "$0")" || exit 1
grep -q '"docker_volume" "orders"' live/main.tf || { echo "Finish Step 4 first: the disk of the orders is not in live/main.tf."; exit 1; }
sed -i.old 's/"docker_volume" "orders"/"docker_volume" "order_disk"/; s/docker_volume\.orders/docker_volume.order_disk/g' live/main.tf; rm -f live/main.tf.old
echo 'New ticket from Asha: "I only renamed it in the file, and the plan wants to delete it again. It is the disk with the orders!"'
echo 'She changed the name "orders" to "order_disk" in live/main.tf.'
