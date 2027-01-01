#!/usr/bin/env bash
# Shows the address of the shop, and whether it answers.
url="http://localhost:8000"
[ -n "$CODESPACE_NAME" ] && url="https://$CODESPACE_NAME-8000.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
echo "Address of the shop:  $url"
if curl -fs -o /dev/null localhost:8000; then echo "The shop answers. Open the address in your browser."; else echo "The shop does not answer."; exit 1; fi
