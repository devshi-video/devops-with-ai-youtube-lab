#!/usr/bin/env bash
# Ravi looks for a problem at night. He changes the live server by hand, and not in the file.
docker update --restart=no quickcart-live-shop >/dev/null && echo "Ravi changed something by hand, and went to bed. Terraform does not know it yet."
