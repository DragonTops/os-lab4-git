#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p results
profile="linux-lab9-$$"
minikube start -p "$profile" --driver=docker --cpus=2 --memory=3072
trap 'minikube delete -p "$profile"' EXIT
k() { kubectl --context="$profile" -n default "$@"; }
app=deployment/web-app-deployment
rollout() { k rollout status "$app" --timeout=240s; }
k apply -f k8s/
rollout
k get deployments,pods,services
k scale "$app" --replicas=4
rollout
k set image "$app" web-server=nginx:1.26-alpine
rollout
k rollout history "$app"
k rollout undo "$app"
rollout
test "$(k get "$app" -o jsonpath='{.spec.template.spec.containers[0].image}')" = nginx:1.25-alpine
for attempt in {1..60}; do
    count=$(k get pods -l app=web-app --no-headers | wc -l)
    if [[ $count -eq 4 ]]; then break; fi
    sleep 1
done
k get pods -l app=web-app
test "$count" -eq 4
test "$(k get "$app" -o jsonpath='{.status.readyReplicas}')" = 4
kind=$(k get service web-app-service -o jsonpath='{.spec.type}')
test "$kind" = NodePort
{
    echo "$count"
    echo "$kind"
    git log -1 --oneline --abbrev=7 -- k8s/deployment.yaml | sha256sum | cut -d' ' -f1
} > results/lab9_k8s_status.txt
cat results/lab9_k8s_status.txt
