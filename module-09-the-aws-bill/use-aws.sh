# Use: source use-aws.sh
# After that, "aws" in this terminal talks only to the practice cloud of this lab. It never uses a real account or a real key.
aws() { docker compose -p quickcart-9 exec -T cli aws "$@"; }
echo "aws in this terminal now means: the practice cloud of QuickCart."
