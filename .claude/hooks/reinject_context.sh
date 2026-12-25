#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
STATE_DIR="$ROOT_DIR/workspace/state"
SNAPSHOT_FILE="$STATE_DIR/last_snapshot.md"

cat << 'HEADER'
[工作流自动恢复注入 - 请务必遵守]
1. 写作与中文迁移硬红线：
   - 全部使用简体中文（命令、代码、路径、配置键名、技能 name 除外）。
   - 大白话直说，绝对禁止任何类比，尽量少用不常见专业术语，严禁自己造新词。
   - 教程必须循序渐进、面向 C++ 程序员、兼顾用法与底层机制，并包含中文版安装到 Claude Code 等 AI 工具的教程。
2. 防呆硬锁：首次全量命令（/run-tutorial、/init-zh-skills）完成后禁止再次执行，后续只能执行增量命令（/sync-tutorial、/sync-zh-skills）；严禁删除 .tutorial-sync-meta.json 或 .zh-sync-meta.json。
3. 少打扰原则：常规决策自主拍板并写入 workspace/state/decisions.md；每完成一个原子任务立刻更新对应状态 JSON。
HEADER

python3 - "$STATE_DIR" << 'PYEOF'
import json, sys
from pathlib import Path

state_dir = Path(sys.argv[1])
candidates = [
    ("中文版技能仓增量同步 (/sync-zh-skills)", state_dir / "zh_sync_progress.json"),
    ("中文版技能仓首次迁移 (/init-zh-skills)", state_dir / "zh_init_progress.json"),
    ("中文教程增量更新 (/sync-tutorial)", state_dir / "tutorial_sync_progress.json"),
    ("中文教程首次生成 (/run-tutorial)", state_dir / "tutorial_init_progress.json"),
]

active_name = None
active_data = None
for label, p in candidates:
    if p.exists():
        data = json.loads(p.read_text(encoding="utf-8"))
        if data.get("current_phase") not in ("idle", "completed", None):
            active_name = f"{label} -> {p.name}"
            active_data = data
            break

if active_data is not None:
    print(f"\n=== 当前活动流程: {active_name} ===")
    print(f"当前阶段: {active_data.get('current_phase')}")
    tasks = active_data.get("tasks", [])
    done = sum(1 for t in tasks if t.get("status") == "done")
    print(f"任务进度: {done}/{len(tasks)} 已完成")
    nxt_list = [t for t in tasks if t.get("status") in ("in_progress", "pending")]
    if nxt_list:
        nxt = nxt_list[0]
        print(f"下一个待执行任务: [{nxt.get('id')}] ({nxt.get('status')}) {nxt.get('title')}")
        if nxt.get("output"):
            print(f"目标输出: {nxt.get('output')}")
    else:
        print("当前阶段已列任务均已完成，请推进到下一阶段或更新 HANDOFF.md。")
else:
    print("\n=== 当前无未完流程（可执行 /init-zh-skills、/run-tutorial、/sync-zh-skills 或 /sync-tutorial） ===")
PYEOF

if [ -f "$SNAPSHOT_FILE" ]; then
  echo ""
  echo "=== 上次压缩前快照 (workspace/state/last_snapshot.md) ==="
  cat "$SNAPSHOT_FILE"
fi
