#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONFIG_FILE="$ROOT_DIR/workflow/config.json"
STATE_DIR="$ROOT_DIR/workspace/state"
INV_FILE="$STATE_DIR/tutorial_init_inventory.json"

mkdir -p "$STATE_DIR"

# 1. 硬性防呆检查（已完成首次生成则直接阻断）
(cd "$ROOT_DIR" && python3 "$ROOT_DIR/workflow/scripts/guard.py" --config "$CONFIG_FILE" --action init-tutorial)

# 2. 盘点上游子仓当前 Commit 与文件清单
python3 - "$ROOT_DIR" "$CONFIG_FILE" "$INV_FILE" << 'PYEOF'
import json
import os
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

root_dir = Path(sys.argv[1])
cfg = json.loads(Path(sys.argv[2]).read_text(encoding="utf-8"))
inv_path = Path(sys.argv[3])

up_dir = root_dir / cfg["upstream"]["path"]
up_branch = cfg["upstream"]["branch"]

subprocess.run(["git", "-C", str(up_dir), "fetch", "origin", up_branch], check=False)
subprocess.run(["git", "-C", str(up_dir), "checkout", up_branch], check=False)
subprocess.run(["git", "-C", str(up_dir), "pull", "--ff-only", "origin", up_branch], check=False)

sha = subprocess.check_output(["git", "-C", str(up_dir), "rev-parse", "HEAD"], text=True).strip()

files = []
for cur_root, dirs, filenames in os.walk(up_dir):
    dirs[:] = sorted(d for d in dirs if d not in {".git", "node_modules", "__pycache__", ".venv"})
    for fn in sorted(filenames):
        files.append(str((Path(cur_root) / fn).relative_to(up_dir)))

inventory = {
    "generated_at": datetime.now(timezone.utc).isoformat(),
    "upstream_url": cfg["upstream"]["url"],
    "upstream_path": cfg["upstream"]["path"],
    "upstream_sha": sha,
    "tutorial_path": cfg["tutorial"]["path"],
    "zh_skills_url": cfg["zh_skills"]["url"],
    "zh_skills_slug": cfg["zh_skills"]["github_slug"],
    "file_count": len(files),
    "files": files,
}
inv_path.write_text(json.dumps(inventory, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"OK: 上游子仓 @ {sha[:12]}（共 {len(files)} 个文件），清单已写入 {inv_path.relative_to(root_dir)}")
PYEOF
