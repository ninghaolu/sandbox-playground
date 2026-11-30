#!/usr/bin/env bash
set -eu

app_dir="${TASK_APP_DIR:-/app}"

python3 - "$app_dir/scene.json" <<'PY'
import json
import sys
from pathlib import Path

scene_file = Path(sys.argv[1])
scene = json.loads(scene_file.read_text())
scene["gripper"]["clearance_mm"] = 12
scene_file.write_text(json.dumps(scene, indent=2) + "\n")
PY
