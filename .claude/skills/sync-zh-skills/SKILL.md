---
name: sync-zh-skills
description: 【增量第 1 步】拉取上游 mattpocock/skills 新提交，按 Git 差异增量迁移变动文件到 workspace/output/mattpocock-skills-zh。支持 /clear 和 /compact 断点续作。
---

# `/sync-zh-skills` 增量同步中文版技能仓

每次调用先读取 `workspace/state/zh_sync_progress.json`：若为 `idle` 或 `completed` 则进入 `pull_and_diff`，否则从断点续作。

1. **Phase 1: `pull_and_diff`** — 执行 `bash workflow/scripts/prep_zh_sync.sh`。若防呆拦截立即停止；若 `NO_CHANGES`/`NO_EFFECTIVE_CHANGES` 重置为 `idle` 并结束；否则读取 `workspace/state/zh_sync_diff.json` 拆分任务写入 `zh_sync_progress.json`，推进到 `sync_static_and_deletions`。
2. **Phase 2: `sync_static_and_deletions`** — 在 `workspace/output/mattpocock-skills-zh/` 删除废弃文件并覆盖变动静态文件，推进到 `translate_diff_batches`。
3. **Phase 3: `translate_diff_batches`** — 委派 `zh-translator` 仅增量更新 `translate_changes` 文件，每批更新 `zh_sync_progress.json`，推进到 `verify_and_commit`。
4. **Phase 4: `verify_and_commit`** — 运行 `python3 workflow/scripts/check_zh_skills.py` 确保 `ALL PASSED`；更新 `.zh-sync-meta.json` 的 `last_synced_sha`；在中文版子仓提交并尝试 `push`；在主仓 `git add workspace/repos/mattpocock-skills workspace/output/mattpocock-skills-zh`；推进到 `handoff`。
5. **Phase 5: `handoff`** — 更新 `HANDOFF.md`，将 `zh_sync_progress.json` 设为 `completed`，提示用户下一步可运行 `/sync-tutorial` 同步教程。
