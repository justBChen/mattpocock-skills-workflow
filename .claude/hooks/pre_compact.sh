#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
STATE_DIR="$ROOT_DIR/workspace/state"
SNAPSHOT_FILE="$STATE_DIR/last_snapshot.md"
mkdir -p "$STATE_DIR"

{
  echo "- 快照时间 (UTC): $(date -u '+%Y-%m-%d %H:%M:%S')"
  python3 - "$STATE_DIR" << 'PYEOF' || true
import json, sys
from pathlib import Path

state_dir = Path(sys.argv[1])
for label, fname in [
    ("sync-zh-skills", "zh_sync_progress.json"),
    ("init-zh-skills", "zh_init_progress.json"),
    ("sync-tutorial", "tutorial_sync_progress.json"),
    ("run-tutorial", "tutorial_init_progress.json"),
]:
    p = state_dir / fname
    if p.exists():
        data = json.loads(p.read_text(encoding="utf-8"))
        if data.get("current_phase") not in ("idle", "completed", None):
            tasks = data.get("tasks", [])
            done = sum(1 for t in tasks if t.get("status") == "done")
            print(f"- 活动流程: {label} | 阶段: {data.get('current_phase')} | 进度: {done}/{len(tasks)}")
            break
PYEOF
} > "$SNAPSHOT_FILE"
exit 0
