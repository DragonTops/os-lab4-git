#!/usr/bin/env bash
set -euo pipefail
url=http://127.0.0.1:8080
for _ in {1..20}; do
    if curl -fs "$url/health" >/dev/null; then break; fi
    sleep 1
done
get() { curl --fail -sS "$url$1"; }
home=$(get /)
health=$(get /health)
missing=$(curl -sS -o /dev/null -w '%{http_code}' "$url/missing")
printf 'GET / -> %s\nGET /health -> %s\nGET /missing -> %s\n' "$home" "$health" "$missing"
[[ $home == 'Linux Lab 6 | Puras | v1' && $health == 'ok' && $missing == 404 ]]
