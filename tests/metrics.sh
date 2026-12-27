#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../monitoring"
api=http://127.0.0.1:9090/api/v1
grafana=http://127.0.0.1:3000
out=../results
mkdir -p "$out"
# Сервисы существуют только на время теста в отдельном проекте Compose.
export COMPOSE_PROJECT_NAME="linux-check-$$"
trap 'docker compose down -v' EXIT
docker compose up -d
docker compose ps
ready=false
for attempt in {1..60}; do
    if curl -fs "$api/targets" | jq -e '.data.activeTargets[] | select(.labels.job=="node_exporter" and .health=="up") | {health}' > "$out/target.json" &&
       curl -fs "$grafana/api/health" | jq -e '.database=="ok"' >/dev/null; then
        ready=true
        break
    fi
    sleep 2
done
"$ready" || { echo "Цель или Grafana недоступна"; exit 1; }
jq -c . "$out/target.json"
curl -fsS http://127.0.0.1:9100/metrics | grep '^node_memory_MemAvailable_bytes ' > "$out/memory.txt"
cat "$out/memory.txt"
sleep 15
while IFS= read -r expr; do
    echo "$expr"
    curl -fsSG --data-urlencode "query=$expr" "$api/query" | jq -e '.data.result[0].value[1] | tonumber'
done < queries.txt
{
    jq -c . "$out/target.json" | tr -d '{}'
    git log -1 --oneline --abbrev=7 -- docker-compose.yml | sha256sum | cut -d' ' -f1
} > "$out/lab8_monitoring_status.txt"
