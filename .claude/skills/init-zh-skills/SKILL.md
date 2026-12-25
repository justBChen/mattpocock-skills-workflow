---
name: init-zh-skills
description: 【首次第 1 步】将上游 mattpocock/skills 完整迁移为中文版写入 workspace/output/mattpocock-skills-zh。完成后写入防呆基准文件，禁止重复运行。支持 /clear 和 /compact 断点续作。
---

# `/init-zh-skills` 首次全量迁移中文版技能仓（仅允许成功运行一次）

每次调用先读取 `workspace/state/zh_init_progress.json`：若为 `idle` 则进入 `prep_and_classify`，否则从断点续作。

1. **Phase 1: `prep_and_classify`** — 执行 `bash workflow/scripts/prep_zh_init.sh`。若返回 `BLOCKED [防呆拦截]` 立即停止并告知用户改用 `/sync-zh-skills`。读取 `workspace/state/zh_init_inventory.json`，拆分复制与翻译任务写入 `zh_init_progress.json`，推进到 `copy_static`。
2. **Phase 2: `copy_static`** — 按 `copy_exact_files` 原样复制脚本与配置到 `workspace/output/mattpocock-skills-zh/`，推进到 `translate_batches`。
3. **Phase 3: `translate_batches`** — 委派 `zh-translator` 分批迁移文档与说明型 JSON，每批更新 `zh_init_progress.json`，全部完成后推进到 `verify_and_commit`。
4. **Phase 4: `verify_and_commit`** — 运行 `python3 workflow/scripts/check_zh_skills.py` 确保 `ALL PASSED`；写入 `workspace/output/mattpocock-skills-zh/.zh-sync-meta.json`（含 `last_synced_sha`、`synced_at`）；在中文版子仓 `git add -A`、`git commit` 并尝试 `git push origin main`；在主仓 `git add workspace/output/mattpocock-skills-zh`；推进到 `handoff`。
5. **Phase 5: `handoff`** — 更新 `HANDOFF.md`，将 `zh_init_progress.json` 设为 `completed`，提示用户下一步可运行 `/run-tutorial`。
