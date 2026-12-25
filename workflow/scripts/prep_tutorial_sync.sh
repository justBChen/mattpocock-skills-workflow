#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONFIG_FILE="$ROOT_DIR/workflow/config.json"
STATE_DIR="$ROOT_DIR/workspace/state"
DIFF_JSON="$STATE_DIR/tutorial_sync_diff.json"
DIFF_MD="$STATE_DIR/tutorial_sync_diff.md"

mkdir -p "$STATE_DIR"

# 1. 硬性防呆检查（未完成首次生成则直接阻断）
(cd "$ROOT_DIR" && python3 "$ROOT_DIR/workflow/scripts/guard.py" --config "$CONFIG_FILE" --action sync-tutorial)

# 2. 拉取上游子仓更新并对比基准 SHA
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

up_dir = root_dir / cfg["upstream"]["path"]
up_branch = cfg["upstream"]["branch"]
tut_dir = root_dir / cfg["tutorial"]["path"]
meta_path = tut_dir / cfg["tutorial"]["meta_file"]

meta = json.loads(meta_path.read_text(encoding="utf-8"))
old_sha = meta["last_synced_sha"]

subprocess.run(["git", "-C", str(up_dir), "fetch", "origin", up_branch], check=True)
subprocess.run(["git", "-C", str(up_dir), "checkout", up_branch], check=False)
subprocess.run(["git", "-C", str(up_dir), "reset", "--hard", f"origin/{up_branch}"], check=True)

new_sha = subprocess.check_output(["git", "-C", str(up_dir), "rev-parse", "HEAD"], text=True).strip()
now_iso = datetime.now(timezone.utc).isoformat()

if old_sha == new_sha:
    res = {"checked_at": now_iso, "has_changes": False, "old_sha": old_sha, "new_sha": new_sha, "commits": [], "changes": []}
    diff_json_path.write_text(json.dumps(res, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    diff_md_path.write_text(f"# 教程上游同步差异报告（{now_iso}）\n\n上游保持在 `{new_sha[:12]}`，无新提交。\n", encoding="utf-8")
    print("NO_CHANGES: 上游仓库无新提交，教程已是最新。")
    sys.exit(0)

raw_log = subprocess.check_output(["git", "-C", str(up_dir), "log", "--oneline", f"{old_sha}..{new_sha}"], text=True).strip()
commits = [l for l in raw_log.splitlines() if l.strip()]
raw_diff = subprocess.check_output(["git", "-C", str(up_dir), "diff", "--name-status", f"{old_sha}..{new_sha}"], text=True).strip()

changes = []
for line in raw_diff.splitlines():
    parts = line.split("\t")
    if len(parts) >= 2:
        st = parts[0]
        if st.startswith("R") and len(parts) >= 3:
            changes.append({"status": st, "old_path": parts[1], "path": parts[2]})
        else:
            changes.append({"status": st, "path": parts[1]})

res = {
    "checked_at": now_iso,
    "has_changes": bool(changes),
    "upstream_path": cfg["upstream"]["path"],
    "tutorial_path": cfg["tutorial"]["path"],
    "old_sha": old_sha,
    "new_sha": new_sha,
    "commits": commits,
    "changes": changes,
}

md_lines = [
    f"# 教程上游同步差异报告（{now_iso}）",
    "",
    f"- 变更范围: `{old_sha[:12]}` -> `{new_sha[:12]}`（{len(commits)} 条提交，{len(changes)} 个文件变动）",
    "## 提交记录",
    *[f"- {c}" for c in commits[:30]],
    "## 变动文件",
    *[f"- `{c['status']}` `{c.get('old_path') + ' -> ' if c.get('old_path') else ''}{c['path']}`" for c in changes],
    "",
]
diff_json_path.write_text(json.dumps(res, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
diff_md_path.write_text("\n".join(md_lines) + "\n", encoding="utf-8")
print("CHANGES_DETECTED: 已写入 workspace/state/tutorial_sync_diff.json 和 tutorial_sync_diff.md")
PYEOF
