# An example of an AI report for Lab 10

Use this if you have no AI credits left, or if AI is not available. The report of your own AI has other words, and it may contain mistakes.

```text
Problem:   The plan wants to destroy docker_volume.orders and create docker_volume.order_disk.
Cause:     The name of the resource changed in main.tf. For Terraform, this is a new resource, and the old one is gone.
Evidence:  plan        ->  docker_volume.orders will be destroyed
                           (because docker_volume.orders is not in configuration)
           state list  ->  docker_volume.orders. So the state still has the old name
Fix:       Option A: run terraform apply. The new volume has the same name, so the data stays.
           Option B: add a moved block from docker_volume.orders to docker_volume.order_disk.
```

Check it like a real one: run `../ai-terraform.sh plan` yourself. The cause is right.

**Look at Option A again before you use it.** What does "destroy" mean for a disk?
