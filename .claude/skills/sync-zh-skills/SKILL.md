---
name: sync-zh-skills
description: 【日常增量】拉取上游 mattpocock/skills 新提交，按 Git 差异增量迁移变动文件到 workspace/output/mattpocock-skills-zh。支持 /clear 和 /compact 断点续作。
---

# `/sync-zh-skills` 增量同步中文版技能仓

每次调用时先读取 `workspace/state/zh_sync_progress.json`：若为 `idle` 或 `completed`，重置进入 `pull_and_diff`；否则从断点续作。

## 五阶段执行规范

1. **Phase 1: `pull_and_diff`** — 执行 `bash workflow/scripts/prep_zh_sync.sh`。
   - 若返回 `BLOCKED [防呆拦截]`，立即停止并告知用户先运行 `/init-zh-skills`。
   - 若输出 `NO_CHANGES` 或 `NO_EFFECTIVE_CHANGES`，重置为 `idle` 并告知用户无需更新。
   - 否则读取 `workspace/state/zh_sync_diff.json`，拆分静态同步/删档任务与变动文档翻译批次写入 `zh_sync_progress.json`，推进到 `sync_static_and_deletions`。
2. **Phase 2: `sync_static_and_deletions`** — 在 `workspace/output/mattpocock-skills-zh/` 删除 `delete_paths` 对应文件，原样覆盖 `copy_changes` 文件，推进到 `translate_diff_batches`。
3. **Phase 3: `translate_diff_batches`** — 委派 `zh-translator` 仅增量更新 `translate_changes` 列出的文件（严禁重译未变动文件），每批更新 `zh_sync_progress.json`，推进到 `verify_and_commit`。
4. **Phase 4: `verify_and_commit`** — 运行 `python3 workflow/scripts/check_zh_skills.py` 确保 `ALL PASSED`；更新 `.zh-sync-meta.json` 的 `last_synced_sha`；在中文版子仓 `git commit` 并尝试 `git push origin main`；在主仓 `git add workspace/repos/mattpocock-skills workspace/output/mattpocock-skills-zh`；推进到 `handoff`。
5. **Phase 5: `handoff`** — 更新 `HANDOFF.md` 第 2、4 节，将 `zh_sync_progress.json` 设为 `completed`，输出变更摘要。
