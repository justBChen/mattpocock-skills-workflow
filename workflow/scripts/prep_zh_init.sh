#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONFIG_FILE="$ROOT_DIR/workflow/config.json"
STATE_DIR="$ROOT_DIR/workspace/state"
INV_FILE="$STATE_DIR/zh_init_inventory.json"

mkdir -p "$STATE_DIR"

# 1. 硬性防呆检查（已完成首次迁移则直接阻断）
(cd "$ROOT_DIR" && python3 "$ROOT_DIR/workflow/scripts/guard.py" --config "$CONFIG_FILE" --action init-zh)

# 2. 扫描上游子仓并分类待迁移文件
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
exclude_paths = set(cfg["zh_skills"].get("exclude_paths", [".git", "node_modules"]))

subprocess.run(["git", "-C", str(up_dir), "fetch", "origin", up_branch], check=False)
subprocess.run(["git", "-C", str(up_dir), "checkout", up_branch], check=False)
subprocess.run(["git", "-C", str(up_dir), "pull", "--ff-only", "origin", up_branch], check=False)

sha = subprocess.check_output(["git", "-C", str(up_dir), "rev-parse", "HEAD"], text=True).strip()

translate_files = []
localize_json_files = []
copy_exact_files = []

for cur_root, dirs, filenames in os.walk(up_dir):
    rel_dir = Path(cur_root).relative_to(up_dir)
    pruned = []
    for d in sorted(dirs):
        rel_sub = str(rel_dir / d) if str(rel_dir) != "." else d
        if d in {".git", "node_modules", "__pycache__", ".venv"} or d in exclude_paths or rel_sub in exclude_paths:
            continue
        pruned.append(d)
    dirs[:] = pruned

    for fn in sorted(filenames):
        rel_file = str(rel_dir / fn) if str(rel_dir) != "." else fn
        if rel_file in exclude_paths:
            continue
        suffix = Path(fn).suffix.lower()
        if suffix in {".md", ".mdx"}:
            translate_files.append(rel_file)
        elif fn in {"plugin.json", "marketplace.json"} or rel_file.endswith(".claude-plugin/plugin.json"):
            localize_json_files.append(rel_file)
        else:
            copy_exact_files.append(rel_file)

inventory = {
    "generated_at": datetime.now(timezone.utc).isoformat(),
    "upstream_url": cfg["upstream"]["url"],
    "upstream_path": cfg["upstream"]["path"],
    "upstream_sha": sha,
    "zh_skills_path": cfg["zh_skills"]["path"],
    "zh_skills_url": cfg["zh_skills"]["url"],
    "zh_skills_slug": cfg["zh_skills"]["github_slug"],
    "counts": {
        "translate": len(translate_files),
        "localize_json": len(localize_json_files),
        "copy_exact": len(copy_exact_files),
    },
    "translate_files": translate_files,
    "localize_json_files": localize_json_files,
    "copy_exact_files": copy_exact_files,
}
inv_path.write_text(json.dumps(inventory, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(
    f"OK: 上游子仓 @ {sha[:12]} | 待翻译文档: {len(translate_files)} | "
    f"说明型JSON: {len(localize_json_files)} | 原样复制: {len(copy_exact_files)}"
)
PYEOF
