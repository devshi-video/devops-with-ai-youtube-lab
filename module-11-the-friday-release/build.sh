#!/usr/bin/env bash
# Builds one version of the shop, and gives it a tag. Use: ./build.sh 1.3.0        or: ./build.sh 1.4.0 latest
cd "$(dirname "$0")" || exit 1
version=$1; tag=${2:-$1}; box=box/$version; from=../quickcart-shop-postgres
case "$version" in 1.3.0|1.4.0) ;; *) echo "There is no version $version. Use 1.3.0 or 1.4.0"; exit 1 ;; esac
rm -rf "$box"; mkdir -p "$box"
cp ../quickcart-shop/{cart,gateway,invoice,logs}.py "$box/"
cp -r $from/{shop.py,shop.html,database.py,settings.py,requirements.txt,database} $from/from-module-9/*.py files/Dockerfile "$box/"; cp $from/from-module-9/*.sql "$box/database/"
[ "$version" = 1.4.0 ] && { cp $from/from-module-11/{shop.py,shop.html,database.py} "$box/"; cp $from/from-module-11/01-tables.sql "$box/database/"; }      # new: gift notes
docker build -q -t "quickcart:$tag" "$box" >/dev/null && echo "Built version $version as quickcart:$tag"
