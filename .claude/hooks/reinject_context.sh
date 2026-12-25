#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
STATE_DIR="$ROOT_DIR/workspace/state"
SNAPSHOT_FILE="$STATE_DIR/last_snapshot.md"

cat << 'HEADER'
[工作流自动恢复注入 - 请务必遵守]
1. 流水线顺序与防呆硬锁：
   - 必须先完成中文版迁移/同步（/init-zh-skills 或 /sync-zh-skills），再基于中文版项目生成/更新教程（/run-tutorial 或 /sync-tutorial）。
   - 首次全量命令完成后禁止再次运行，后续只能走增量命令；严禁删除 .zh-sync-meta.json 或 .tutorial-sync-meta.json。
2. 写作与迁移硬红线：
   - 全部使用简体中文（命令、代码、路径、配置键名、技能 name 除外）。
   - 大白话直说，绝对禁止任何类比，尽量少用不常见专业术语，严禁自己造新词。
   - 教程必须基于 workspace/output/mattpocock-skills-zh 编写，循序渐进、面向 C++ 程序员、兼顾用法与底层机制，并包含中文版安装到 Claude Code 等 AI 工具的教程。
3. 少打扰与断点续作：常规决策自主拍板并写入 workspace/state/decisions.md；每完成一个原子任务立刻更新对应状态 JSON。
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
for label, p in candidates:
    if p.exists():
        data = json.loads(p.read_text(encoding="utf-8"))
        if data.get("current_phase") not in ("idle", "completed", None):
            tasks = data.get("tasks", [])
            done = sum(1 for t in tasks if t.get("status") == "done")
            print(f"\n=== 当前活动流程: {label} ({p.name}) ===")
            print(f"当前阶段: {data.get('current_phase')} | 进度: {done}/{len(tasks)}")
            nxt = [t for t in tasks if t.get("status") in ("in_progress", "pending")]
            if nxt:
                print(f"下一待执行: [{nxt[0].get('id')}] ({nxt[0].get('status')}) {nxt[0].get('title')}")
            break
else:
    print("\n=== 当前无未完流程（首次顺序：先 /init-zh-skills 再 /run-tutorial；增量顺序：先 /sync-zh-skills 再 /sync-tutorial） ===")
PYEOF

if [ -f "$SNAPSHOT_FILE" ]; then
  echo ""
  echo "=== 上次压缩前快照 ==="
  cat "$SNAPSHOT_FILE"
fi
