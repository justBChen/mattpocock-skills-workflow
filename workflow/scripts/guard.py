#!/usr/bin/env python3
'''防呆硬锁校验脚本：确保首次全量流程只能完成一次，之后只能走增量同步。'''

import argparse
import json
import sys
from pathlib import Path


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", default="workflow/config.json")
    parser.add_argument(
        "--action",
        required=True,
        choices=["init-tutorial", "sync-tutorial", "init-zh", "sync-zh"],
    )
    args = parser.parse_args()

    root = Path.cwd()
    cfg = json.loads((root / args.config).read_text(encoding="utf-8"))

    upstream_dir = root / cfg["upstream"]["path"]
    if not upstream_dir.exists() or not (upstream_dir / ".git").exists():
        print(
            f"BLOCKED: 上游子仓未初始化 ({cfg['upstream']['path']})，请先运行 bash workflow/scripts/bootstrap.sh。",
            file=sys.stderr,
        )
        return 2

    if args.action in ("init-tutorial", "sync-tutorial"):
        out_dir = root / cfg["tutorial"]["path"]
        meta_path = out_dir / cfg["tutorial"]["meta_file"]
        label = "中文教程"
        init_cmd = "/run-tutorial"
        sync_cmd = "/sync-tutorial"
    else:
        out_dir = root / cfg["zh_skills"]["path"]
        meta_path = out_dir / cfg["zh_skills"]["meta_file"]
        label = "中文版技能项目"
        init_cmd = "/init-zh-skills"
        sync_cmd = "/sync-zh-skills"

    if not out_dir.exists() or not (out_dir / ".git").exists():
        print(
            f"BLOCKED: 产出子仓未初始化 ({out_dir.relative_to(root)})，请先运行 bash workflow/scripts/bootstrap.sh。",
            file=sys.stderr,
        )
        return 2

    is_init = args.action.startswith("init-")
    if is_init:
        if meta_path.exists():
            try:
                meta = json.loads(meta_path.read_text(encoding="utf-8"))
                sha = meta.get("last_synced_sha", "unknown")[:12]
            except Exception:
                sha = "unknown"
            print(
                f"BLOCKED [防呆拦截]: {label}已完成首次全量流程（基准 Commit: {sha}，见 {meta_path.relative_to(root)}）。\n"
                f"禁止再次运行 {init_cmd}，请改用 {sync_cmd} 执行增量更新。",
                file=sys.stderr,
            )
            return 2
        print(f"GUARD OK: 允许执行首次流程 {init_cmd}。")
        return 0
    else:
        if not meta_path.exists():
            print(
                f"BLOCKED [防呆拦截]: {label}尚未完成首次全量流程（缺少 {meta_path.relative_to(root)}）。\n"
                f"请先运行 {init_cmd} 完成首次初始化，之后再使用 {sync_cmd}。",
                file=sys.stderr,
            )
            return 2
        print(f"GUARD OK: 允许执行增量流程 {sync_cmd}。")
        return 0


if __name__ == "__main__":
    raise SystemExit(main())
