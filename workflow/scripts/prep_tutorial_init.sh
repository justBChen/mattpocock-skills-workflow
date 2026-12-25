#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONFIG_FILE="$ROOT_DIR/workflow/config.json"
STATE_DIR="$ROOT_DIR/workspace/state"
INV_FILE="$STATE_DIR/tutorial_init_inventory.json"

mkdir -p "$STATE_DIR"

# 1. 硬性防呆检查（必须已完成 /init-zh-skills，且未完成过 /run-tutorial）
(cd "$ROOT_DIR" && python3 "$ROOT_DIR/workflow/scripts/guard.py" --config "$CONFIG_FILE" --action init-tutorial)

# 2. 盘点中文版技能子仓（mattpocock-skills-zh）作为教程的直接输入源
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

zh_dir = root_dir / cfg["zh_skills"]["path"]
zh_meta = json.loads((zh_dir / cfg["zh_skills"]["meta_file"]).read_text(encoding="utf-8"))
zh_sha = subprocess.check_output(["git", "-C", str(zh_dir), "rev-parse", "HEAD"], text=True).strip()

files = []
for cur_root, dirs, filenames in os.walk(zh_dir):
    dirs[:] = sorted(d for d in dirs if d not in {".git", "node_modules", "__pycache__", ".venv"})
    for fn in sorted(filenames):
        if fn == cfg["zh_skills"]["meta_file"]:
            continue
        files.append(str((Path(cur_root) / fn).relative_to(zh_dir)))

inventory = {
    "generated_at": datetime.now(timezone.utc).isoformat(),
    "source_repo": "zh_skills",
    "zh_skills_url": cfg["zh_skills"]["url"],
    "zh_skills_slug": cfg["zh_skills"]["github_slug"],
    "zh_skills_path": cfg["zh_skills"]["path"],
    "zh_skills_sha": zh_sha,
    "upstream_sha": zh_meta.get("last_synced_sha", "unknown"),
    "tutorial_path": cfg["tutorial"]["path"],
    "file_count": len(files),
    "files": files,
}
inv_path.write_text(json.dumps(inventory, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(
    f"OK: 已盘点中文版技能仓 @ {zh_sha[:12]}（对应上游 {inventory['upstream_sha'][:12]}，共 {len(files)} 个文件），"
    f"清单已写入 {inv_path.relative_to(root_dir)}"
)
PYEOF
