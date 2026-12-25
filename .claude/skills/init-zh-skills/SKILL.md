---
name: init-zh-skills
description: 【仅首次】将上游 mattpocock/skills 完整迁移为中文版写入 workspace/output/mattpocock-skills-zh。完成后写入防呆基准文件，禁止重复运行。支持 /clear 和 /compact 断点续作。
---

# `/init-zh-skills` 首次全量迁移中文版技能仓（仅允许成功运行一次）

每次调用时先读取 `workspace/state/zh_init_progress.json`：
- 若 `current_phase` 为 `idle`，重置进入 `prep_and_classify`；
- 否则从第一个未完成任务续作。

## 五阶段执行规范

1. **Phase 1: `prep_and_classify`** — 执行 `bash workflow/scripts/prep_zh_init.sh`。
   - **若返回 `BLOCKED [防呆拦截]`，立即停止并原样告知用户改用 `/sync-zh-skills`，严禁绕过。**
   - 读取 `workspace/state/zh_init_inventory.json`，生成 1 个静态文件复制任务与按每批 4~6 个文件拆分的翻译任务写入 `zh_init_progress.json`，推进到 `copy_static`。
2. **Phase 2: `copy_static`** — 按 `copy_exact_files` 将脚本、锁文件等保持目录结构与权限原样复制到 `workspace/output/mattpocock-skills-zh/`，推进到 `translate_batches`。
3. **Phase 3: `translate_batches`** — 委派 `zh-translator` 分批迁移 `translate_files` 与 `localize_json_files` 到 `workspace/output/mattpocock-skills-zh/`，每批完成后立即更新 `zh_init_progress.json`。全部完成后推进到 `verify_and_commit`。
4. **Phase 4: `verify_and_commit`** — 运行 `python3 workflow/scripts/check_zh_skills.py` 确保输出 `ALL PASSED`；写入 `workspace/output/mattpocock-skills-zh/.zh-sync-meta.json`（含 `last_synced_sha`、`synced_at`、`upstream_url`）；在中文版子仓执行 `git add -A`、`git commit -m "chore: initial Simplified Chinese migration (<short_sha>)"` 并尝试 `git push origin main`（推送失败不阻塞，记录提醒用户）；在工作流主仓 `git add workspace/output/mattpocock-skills-zh`；推进到 `handoff`。
5. **Phase 5: `handoff`** — 更新根目录 `HANDOFF.md`，将 `zh_init_progress.json` 设为 `completed`，输出精简汇报。
