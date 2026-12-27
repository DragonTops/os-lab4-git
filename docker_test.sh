#!/usr/bin/env bash
set -euo pipefail
image=${1:-my-web-app:v1}
docker build -t "$image" .
docker image inspect --format='{{.Id}}' "$image"
id=$(docker run -d -p 127.0.0.1:8080:8080 --name web_server_instance "$image")
trap 'docker rm -f "$id" >/dev/null' EXIT
bash check_http.sh
