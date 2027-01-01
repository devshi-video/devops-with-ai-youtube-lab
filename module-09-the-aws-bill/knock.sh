#!/usr/bin/env bash
# Asks: may this address use this door of the shop server? It changes nothing. Use: ./knock.sh ADDRESS PORT
[ $# = 2 ] || { echo "Use: ./knock.sh ADDRESS PORT     for example: ./knock.sh 198.51.100.9 443"; exit 1; }
curl -fs "localhost:8001/knock/$1/$2" || { echo "No answer. Is the practice cloud open? Run ./start.sh. Is the address right?"; exit 1; }
