#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p results
sha() { sha256sum | cut -d' ' -f1; }
log() { git log --no-decorate --oneline --abbrev=7 "$@"; }

# Для каждой работы берём её коммит, даже если в main уже есть следующие.
server=$(git log -1 --diff-filter=A --format=%H -- server.py)
playbook=$(git log -1 --diff-filter=A --format=%H -- ansible_iac/setup_env.yml)
test -n "$server" && test -n "$playbook"
if git rev-parse -q --verify refs/remotes/origin/update-docs >/dev/null; then
    log origin/update-docs | sha > results/result_hash.txt
fi
log "$server^" | sha > results/lab5_hash.txt
log -n 3 "$server" | sha > results/lab6_final_hash.txt
{
    git show "$playbook:ansible_iac/setup_env.yml" | sha
    log -n 1 "$playbook" | sha
} > results/lab7_ansible_hash.txt
git log --oneline --abbrev=7 --all --graph --no-decorate > results/history.txt
cat results/history.txt
