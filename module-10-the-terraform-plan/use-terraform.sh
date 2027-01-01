# Use: source use-terraform.sh
# After that, "terraform" in this terminal runs the real Terraform in a container. You do not need to install it.
terraform() {
  docker run --rm -i $([ -t 1 ] && echo -t) -v "$PWD:/work" -w /work -v /var/run/docker.sock:/var/run/docker.sock --entrypoint sh hashicorp/terraform:1.17.3 \
    -c 'terraform "$@"; result=$?; chown -R '"$(id -u):$(id -g)"' /work; exit $result' terraform "$@"
}
echo "terraform in this terminal is ready."
