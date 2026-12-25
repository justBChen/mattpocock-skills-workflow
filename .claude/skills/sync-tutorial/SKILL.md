---
name: sync-tutorial
description: 【日常增量】拉取上游 mattpocock/skills 新提交，按 Git 差异只更新 workspace/output/mattpocock-skills-tutorial 中受影响的教程章节与 HANDOFF.md。支持 /clear 和 /compact 断点续作。
---

# `/sync-tutorial` 增量更新中文教程

每次调用时先读取 `workspace/state/tutorial_sync_progress.json`：若为 `idle` 或 `completed`，重置进入 `pull_and_diff`；否则从断点续作。

## 五阶段执行规范

1. **Phase 1: `pull_and_diff`** — 执行 `bash workflow/scripts/prep_tutorial_sync.sh`。
   - 若返回 `BLOCKED [防呆拦截]`，立即停止并告知用户先运行 `/run-tutorial`。
   - 若输出 `NO_CHANGES`，重置为 `idle` 并告知用户无需更新。
   - 否则读取 `workspace/state/tutorial_sync_diff.json`，将需重读的变动源码分批写入 `tutorial_sync_progress.json`，推进到 `analyze_diff`。
2. **Phase 2: `analyze_diff`** — 委派 `repo-reader` 仅重读变动文件，增量更新 `workspace/state/facts/`，推进到 `map_impact`。
3. **Phase 3: `map_impact`** — 对照 `HANDOFF.md` 第 3 节源码映射表与 `tutorial_sync_diff.md`，锁定受影响章节（修改/新增/删改；若上游安装方式变动，同步更新中文版安装章节），写入 `tutorial_sync_progress.json`，记录理由到 `decisions.md`，推进到 `apply_updates`。
4. **Phase 4: `apply_updates`** — 逐章仅改受影响部分（严禁改写无关章节），每章均通过 `check_style.py` 与 `tutorial-reviewer` 审校。全部完成后跑全局 `python3 workflow/scripts/check_style.py workspace/output/mattpocock-skills-tutorial/`，推进到 `finalize_and_handoff`。
5. **Phase 5: `finalize_and_handoff`** — 更新 `.tutorial-sync-meta.json` 中的 `last_synced_sha`；在教程子仓 `git commit` 并尝试 `git push origin main`；在主仓 `git add workspace/repos/mattpocock-skills workspace/output/mattpocock-skills-tutorial`；更新 `HANDOFF.md`；将 `tutorial_sync_progress.json` 设为 `completed`，输出同步摘要。
