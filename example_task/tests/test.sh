#!/usr/bin/env bash
set -eu

app_dir="${TASK_APP_DIR:-/app}"
logs_dir="${TASK_VERIFIER_LOG_DIR:-/logs/verifier}"
mkdir -p "$logs_dir"

if python3 - "$app_dir/scene.json" <<'PY'
import json
import sys
from pathlib import Path

expected = {
    "scene": "pick-tray",
    "gripper": {"clearance_mm": 12, "max_force_n": 25},
    "physics": {"step_hz": 240},
}

try:
    scene = json.loads(Path(sys.argv[1]).read_text())
except (OSError, ValueError) as error:
    print(f"FAIL: {error}")
    sys.exit(1)

if scene != expected:
    print("FAIL: clearance must be 12 mm and the other fields must be preserved.")
    sys.exit(1)

print("PASS: clearance is 12 mm and the other fields are unchanged.")
PY
then
    reward=1
else
    reward=0
fi

printf '%s\n' "$reward" > "$logs_dir/reward.txt"
