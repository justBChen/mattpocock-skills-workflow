---
name: sync-tutorial
description: 【增量第 2 步】基于中文版项目 workspace/output/mattpocock-skills-zh 的最新提交，按 Git 差异仅更新 workspace/output/mattpocock-skills-tutorial 中受影响的教程章节与 HANDOFF.md。必须先完成 /sync-zh-skills。
---

# `/sync-tutorial` 基于中文版增量更新教程

每次调用先读取 `workspace/state/tutorial_sync_progress.json`：若为 `idle` 或 `completed` 则进入 `pull_and_diff`，否则从断点续作。

1. **Phase 1: `pull_and_diff`** — 执行 `bash workflow/scripts/prep_tutorial_sync.sh`。
   - **若返回 `BLOCKED [防呆拦截]`（例如上游有新提交还没跑 `/sync-zh-skills`），立即停止并提示用户先运行 `/sync-zh-skills`。**
   - 若输出 `NO_CHANGES` 重置为 `idle` 并结束；否则读取 `workspace/state/tutorial_sync_diff.json`，将中文版变动文件分批写入 `tutorial_sync_progress.json`，推进到 `analyze_diff`。
2. **Phase 2: `analyze_diff`** — 委派 `repo-reader` 仅重读中文版变动文件，增量更新 `workspace/state/facts/`，推进到 `map_impact`。
3. **Phase 3: `map_impact`** — 对照 `HANDOFF.md` 第 3 节映射表与 `tutorial_sync_diff.md`，锁定受影响教程章节写入 `tutorial_sync_progress.json`，记录理由到 `decisions.md`，推进到 `apply_updates`。
4. **Phase 4: `apply_updates`** — 逐章仅改受影响部分（不动无关章节），每章均通过 `check_style.py` 与 `tutorial-reviewer` 审校。全部完成后跑全局 `python3 workflow/scripts/check_style.py workspace/output/mattpocock-skills-tutorial/`，推进到 `finalize_and_handoff`。
5. **Phase 5: `finalize_and_handoff`** — 更新 `.tutorial-sync-meta.json` 中的 `last_synced_zh_sha` 与 `upstream_sha`；在教程子仓提交并尝试 `push`；在主仓 `git add workspace/output/mattpocock-skills-tutorial`；更新 `HANDOFF.md`；将 `tutorial_sync_progress.json` 设为 `completed`。
