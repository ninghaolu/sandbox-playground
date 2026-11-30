#!/usr/bin/env bash
set -euo pipefail

task_dir="$(cd "$(dirname "$0")" && pwd -P)"
image="harbor-sandbox-playground:local"

docker build -t "$image" "$task_dir/environment"

run_dir="$(mktemp -d "${TMPDIR:-/tmp}/sandbox-play.XXXXXX")"
run_dir="$(cd "$run_dir" && pwd -P)"
mkdir -p "$run_dir/logs"

agent_container="$(docker create --interactive --tty --network none "$image" bash)"
trap 'docker rm -f "$agent_container" >/dev/null 2>&1 || true' EXIT

printf '\nYou are the agent. Read the task, change /app/scene.json, then type exit.\n\n'
cat "$task_dir/instruction.md"
printf '\nStarting the agent container.\n'
docker start --attach --interactive "$agent_container"

printf '\nCopying /app/scene.json to the host, then starting a fresh verifier.\n'
docker cp "$agent_container:/app/scene.json" "$run_dir/scene.json"
docker run --rm --network none \
    --mount "type=bind,source=$run_dir/scene.json,target=/app/scene.json,readonly" \
    --mount "type=bind,source=$task_dir/tests,target=/tests,readonly" \
    --mount "type=bind,source=$run_dir/logs,target=/logs/verifier" \
    "$image" bash /tests/test.sh

printf 'Reward: '
cat "$run_dir/logs/reward.txt"
printf 'Saved artifact and score: %s\n' "$run_dir"
