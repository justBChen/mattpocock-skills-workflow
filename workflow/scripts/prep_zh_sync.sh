#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONFIG_FILE="$ROOT_DIR/workflow/config.json"
STATE_DIR="$ROOT_DIR/workspace/state"
DIFF_JSON="$STATE_DIR/zh_sync_diff.json"
DIFF_MD="$STATE_DIR/zh_sync_diff.md"

mkdir -p "$STATE_DIR"

# 1. 硬性防呆检查（未完成首次迁移则直接阻断）
(cd "$ROOT_DIR" && python3 "$ROOT_DIR/workflow/scripts/guard.py" --config "$CONFIG_FILE" --action sync-zh)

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
zh_dir = root_dir / cfg["zh_skills"]["path"]
meta_path = zh_dir / cfg["zh_skills"]["meta_file"]
exclude_paths = set(cfg["zh_skills"].get("exclude_paths", [".git", "node_modules"]))

meta = json.loads(meta_path.read_text(encoding="utf-8"))
old_sha = meta["last_synced_sha"]

subprocess.run(["git", "-C", str(up_dir), "fetch", "origin", up_branch], check=True)
subprocess.run(["git", "-C", str(up_dir), "checkout", up_branch], check=False)
subprocess.run(["git", "-C", str(up_dir), "reset", "--hard", f"origin/{up_branch}"], check=True)

new_sha = subprocess.check_output(["git", "-C", str(up_dir), "rev-parse", "HEAD"], text=True).strip()
now_iso = datetime.now(timezone.utc).isoformat()

if old_sha == new_sha:
    res = {
        "checked_at": now_iso, "has_changes": False, "old_sha": old_sha, "new_sha": new_sha,
        "commits": [], "translate_changes": [], "copy_changes": [], "delete_paths": [],
    }
    diff_json_path.write_text(json.dumps(res, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    diff_md_path.write_text(f"# 中文版技能仓同步差异报告（{now_iso}）\n\n上游保持在 `{new_sha[:12]}`，无新提交。\n", encoding="utf-8")
    print("NO_CHANGES: 上游仓库无新提交，中文版项目已是最新。")
    sys.exit(0)

raw_log = subprocess.check_output(["git", "-C", str(up_dir), "log", "--oneline", f"{old_sha}..{new_sha}"], text=True).strip()
commits = [l for l in raw_log.splitlines() if l.strip()]
raw_diff = subprocess.check_output(["git", "-C", str(up_dir), "diff", "--name-status", f"{old_sha}..{new_sha}"], text=True).strip()

translate_changes = []
copy_changes = []
delete_paths = []

for line in raw_diff.splitlines():
    parts = line.split("\t")
    if len(parts) < 2:
        continue
    st = parts[0]
    if st.startswith("R") and len(parts) >= 3:
        old_p, target_p = parts[1], parts[2]
        delete_paths.append(old_p)
        eff_st = "R"
    else:
        target_p = parts[1]
        eff_st = st

    if any(target_p.startswith(ex + "/") or target_p == ex for ex in exclude_paths):
        continue
    if eff_st == "D":
        delete_paths.append(target_p)
        continue

    suffix = Path(target_p).suffix.lower()
    if suffix in {".md", ".mdx"} or target_p.endswith(".claude-plugin/plugin.json") or Path(target_p).name == "marketplace.json":
        translate_changes.append({"status": eff_st, "path": target_p})
    else:
        copy_changes.append({"status": eff_st, "path": target_p})

res = {
    "checked_at": now_iso,
    "has_changes": bool(translate_changes or copy_changes or delete_paths),
    "upstream_path": cfg["upstream"]["path"],
    "zh_skills_path": cfg["zh_skills"]["path"],
    "old_sha": old_sha,
    "new_sha": new_sha,
    "commits": commits,
    "translate_changes": translate_changes,
    "copy_changes": copy_changes,
    "delete_paths": sorted(set(delete_paths)),
}

md_lines = [
    f"# 中文版技能仓同步差异报告（{now_iso}）",
    "",
    f"- 变更范围: `{old_sha[:12]}` -> `{new_sha[:12]}`（{len(commits)} 条提交）",
    f"- 需翻译更新文档: {len(translate_changes)} 个 | 需原样同步: {len(copy_changes)} 个 | 需删除: {len(res['delete_paths'])} 个",
    "## 提交记录",
    *[f"- {c}" for c in commits[:30]],
    "## 需翻译更新",
    *[f"- `{c['status']}` `{c['path']}`" for c in translate_changes],
    "## 需原样同步",
    *[f"- `{c['status']}` `{c['path']}`" for c in copy_changes],
    "## 需删除",
    *[f"- `D` `{p}`" for p in res["delete_paths"]],
    "",
]
diff_json_path.write_text(json.dumps(res, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
diff_md_path.write_text("\n".join(md_lines) + "\n", encoding="utf-8")
if res["has_changes"]:
    print("CHANGES_DETECTED: 已写入 workspace/state/zh_sync_diff.json 和 zh_sync_diff.md")
else:
    print("NO_EFFECTIVE_CHANGES: 上游有新提交但均在排除目录内，中文版项目无需修改。")
PYEOF
