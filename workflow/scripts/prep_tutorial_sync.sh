#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONFIG_FILE="$ROOT_DIR/workflow/config.json"
STATE_DIR="$ROOT_DIR/workspace/state"
DIFF_JSON="$STATE_DIR/tutorial_sync_diff.json"
DIFF_MD="$STATE_DIR/tutorial_sync_diff.md"

mkdir -p "$STATE_DIR"

# 1. 硬性防呆检查（必须已完成首次教程生成，且中文版已同步到上游最新）
(cd "$ROOT_DIR" && python3 "$ROOT_DIR/workflow/scripts/guard.py" --config "$CONFIG_FILE" --action sync-tutorial)

# 2. 对比中文版技能仓（mattpocock-skills-zh）自上次教程同步以来的变更
python3 - "$ROOT_DIR" "$CONFIG_FILE" "$DIFF_JSON" "$DIFF_MD" << 'PYEOF'
import json
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

root_dir = Path(sys.argv[1])
cfg = json.loads(Path(sys.argv[2]).read_text(encoding="utf-8"))
diff_json_path = Path(sys.argv[3])
diff_md_path = Path(sys.argv[4])

zh_dir = root_dir / cfg["zh_skills"]["path"]
tut_dir = root_dir / cfg["tutorial"]["path"]
zh_meta = json.loads((zh_dir / cfg["zh_skills"]["meta_file"]).read_text(encoding="utf-8"))
tut_meta = json.loads((tut_dir / cfg["tutorial"]["meta_file"]).read_text(encoding="utf-8"))

old_zh_sha = tut_meta["last_synced_zh_sha"]
new_zh_sha = subprocess.check_output(["git", "-C", str(zh_dir), "rev-parse", "HEAD"], text=True).strip()
now_iso = datetime.now(timezone.utc).isoformat()

if old_zh_sha == new_zh_sha:
    res = {
        "checked_at": now_iso, "has_changes": False,
        "old_zh_sha": old_zh_sha, "new_zh_sha": new_zh_sha,
        "upstream_sha": zh_meta.get("last_synced_sha", "unknown"),
        "commits": [], "changes": [],
    }
    diff_json_path.write_text(json.dumps(res, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    diff_md_path.write_text(f"# 教程增量同步差异报告（{now_iso}）\n\n中文版项目保持在 `{new_zh_sha[:12]}`，无新提交。\n", encoding="utf-8")
    print("NO_CHANGES: 中文版项目无新提交，教程已是最新。")
    sys.exit(0)

raw_log = subprocess.check_output(["git", "-C", str(zh_dir), "log", "--oneline", f"{old_zh_sha}..{new_zh_sha}"], text=True).strip()
commits = [l for l in raw_log.splitlines() if l.strip()]
raw_diff = subprocess.check_output(["git", "-C", str(zh_dir), "diff", "--name-status", f"{old_zh_sha}..{new_zh_sha}"], text=True).strip()

changes = []
for line in raw_diff.splitlines():
    parts = line.split("\t")
    if len(parts) >= 2:
        st = parts[0]
        target = parts[2] if (st.startswith("R") and len(parts) >= 3) else parts[1]
        if target == cfg["zh_skills"]["meta_file"]:
            continue
        if st.startswith("R") and len(parts) >= 3:
            changes.append({"status": st, "old_path": parts[1], "path": parts[2]})
        else:
            changes.append({"status": st, "path": parts[1]})

res = {
    "checked_at": now_iso,
    "has_changes": bool(changes),
    "zh_skills_path": cfg["zh_skills"]["path"],
    "tutorial_path": cfg["tutorial"]["path"],
    "old_zh_sha": old_zh_sha,
    "new_zh_sha": new_zh_sha,
    "upstream_sha": zh_meta.get("last_synced_sha", "unknown"),
    "commits": commits,
    "changes": changes,
}

md_lines = [
    f"# 教程增量同步差异报告（基于中文版 {now_iso}）",
    "",
    f"- 中文版变更范围: `{old_zh_sha[:12]}` -> `{new_zh_sha[:12]}`（对应上游 `{res['upstream_sha'][:12]}`，{len(commits)} 条提交，{len(changes)} 个文件变动）",
    "## 提交记录",
    *[f"- {c}" for c in commits[:30]],
    "## 变动文件",
    *[f"- `{c['status']}` `{c.get('old_path') + ' -> ' if c.get('old_path') else ''}{c['path']}`" for c in changes],
    "",
]
diff_json_path.write_text(json.dumps(res, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
diff_md_path.write_text("\n".join(md_lines) + "\n", encoding="utf-8")
if res["has_changes"]:
    print("CHANGES_DETECTED: 已写入 workspace/state/tutorial_sync_diff.json 和 tutorial_sync_diff.md")
else:
    print("NO_CHANGES: 中文版仅元数据变动，教程无需修改。")
PYEOF
