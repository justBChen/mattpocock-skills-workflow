#!/usr/bin/env python3
'''防呆硬锁校验脚本：强制执行“先中文版、后教程”顺序，且首次全量流程只能完成一次。'''

import argparse
import json
import subprocess
import sys
from pathlib import Path


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", default="workflow/config.json")
    parser.add_argument(
        "--action",
        required=True,
        choices=["init-zh", "sync-zh", "init-tutorial", "sync-tutorial"],
    )
    args = parser.parse_args()

    root = Path.cwd()
    cfg = json.loads((root / args.config).read_text(encoding="utf-8"))

    up_dir = root / cfg["upstream"]["path"]
    zh_dir = root / cfg["zh_skills"]["path"]
    tut_dir = root / cfg["tutorial"]["path"]
    zh_meta = zh_dir / cfg["zh_skills"]["meta_file"]
    tut_meta = tut_dir / cfg["tutorial"]["meta_file"]

    for name, d in [("上游子仓", up_dir), ("中文版产出子仓", zh_dir), ("中文教程产出子仓", tut_dir)]:
        if not d.exists() or not (d / ".git").exists():
            print(
                f"BLOCKED: {name}未初始化 ({d.relative_to(root)})，请先运行 bash workflow/scripts/bootstrap.sh。",
                file=sys.stderr,
            )
            return 2

    if args.action == "init-zh":
        if zh_meta.exists():
            sha = json.loads(zh_meta.read_text(encoding="utf-8")).get("last_synced_sha", "unknown")[:12]
            print(
                f"BLOCKED [防呆拦截]: 中文版项目已完成首次全量迁移（上游基准: {sha}）。\n"
                "禁止再次运行 /init-zh-skills，请改用 /sync-zh-skills 执行增量同步。",
                file=sys.stderr,
            )
            return 2
        print("GUARD OK: 允许执行首次中文版迁移 /init-zh-skills。")
        return 0

    if args.action == "sync-zh":
        if not zh_meta.exists():
            print(
                "BLOCKED [防呆拦截]: 尚未完成首次中文版迁移（缺少 .zh-sync-meta.json）。\n"
                "请先运行 /init-zh-skills 完成首次迁移。",
                file=sys.stderr,
            )
            return 2
        print("GUARD OK: 允许执行中文版增量同步 /sync-zh-skills。")
        return 0

    if args.action == "init-tutorial":
        if not zh_meta.exists():
            print(
                "BLOCKED [防呆拦截]: 教程必须基于中文版项目生成，但尚未完成中文版首次迁移（缺少 .zh-sync-meta.json）。\n"
                "请先运行 /init-zh-skills，完成后再运行 /run-tutorial。",
                file=sys.stderr,
            )
            return 2
        if tut_meta.exists():
            sha = json.loads(tut_meta.read_text(encoding="utf-8")).get("last_synced_zh_sha", "unknown")[:12]
            print(
                f"BLOCKED [防呆拦截]: 中文教程已完成首次全量生成（中文版基准: {sha}）。\n"
                "禁止再次运行 /run-tutorial，请改用 /sync-tutorial 执行增量更新。",
                file=sys.stderr,
            )
            return 2
        print("GUARD OK: 中文版已就绪，允许执行首次教程生成 /run-tutorial。")
        return 0

    if args.action == "sync-tutorial":
        if not zh_meta.exists():
            print(
                "BLOCKED [防呆拦截]: 尚未完成中文版首次迁移，请先运行 /init-zh-skills。",
                file=sys.stderr,
            )
            return 2
        if not tut_meta.exists():
            print(
                "BLOCKED [防呆拦截]: 尚未完成首次教程生成（缺少 .tutorial-sync-meta.json）。\n"
                "请先运行 /run-tutorial 完成首次生成。",
                file=sys.stderr,
            )
            return 2
        # 检查上游是否有尚未同步到中文版的新提交（非强制网络失败，仅当本地 fetch 成功时校验）
        up_branch = cfg["upstream"]["branch"]
        fetch_res = subprocess.run(["git", "-C", str(up_dir), "fetch", "origin", up_branch], capture_output=True)
        if fetch_res.returncode == 0:
            remote_up_sha = subprocess.check_output(
                ["git", "-C", str(up_dir), "rev-parse", f"origin/{up_branch}"], text=True
            ).strip()
            zh_synced_up = json.loads(zh_meta.read_text(encoding="utf-8")).get("last_synced_sha", "")
            if remote_up_sha != zh_synced_up:
                print(
                    f"BLOCKED [防呆拦截]: 上游仓库已有新提交 ({remote_up_sha[:12]}) 尚未同步到中文版项目（当前中文版停留在 {zh_synced_up[:12]}）。\n"
                    "请先运行 /sync-zh-skills 更新中文版项目，再运行 /sync-tutorial 同步教程。",
                    file=sys.stderr,
                )
                return 2
        print("GUARD OK: 允许基于中文版执行教程增量更新 /sync-tutorial。")
        return 0

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
