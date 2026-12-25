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
candidates = [
    ("sync-zh-skills", state_dir / "zh_sync_progress.json"),
    ("init-zh-skills", state_dir / "zh_init_progress.json"),
    ("sync-tutorial", state_dir / "tutorial_sync_progress.json"),
    ("run-tutorial", state_dir / "tutorial_init_progress.json"),
]
for label, p in candidates:
    if p.exists():
        data = json.loads(p.read_text(encoding="utf-8"))
        if data.get("current_phase") not in ("idle", "completed", None):
            tasks = data.get("tasks", [])
            done = sum(1 for t in tasks if t.get("status") == "done")
            in_prog = [t for t in tasks if t.get("status") == "in_progress"]
            pending = [t for t in tasks if t.get("status") == "pending"]
            print(f"- 活动流程: {label} | 阶段: {data.get('current_phase')} | 进度: {done}/{len(tasks)}")
            if in_prog:
                print(f"- 正在进行: {in_prog[0].get('id')} - {in_prog[0].get('title')}")
            elif pending:
                print(f"- 下一待办: {pending[0].get('id')} - {pending[0].get('title')}")
            break
PYEOF
} > "$SNAPSHOT_FILE"
exit 0
