---
name: run-tutorial
description: 【首次第 2 步】基于中文版项目 workspace/output/mattpocock-skills-zh，为有 C++ 经验程序员编写入门到精通中文教程（含安装到 Claude 等 AI 工具的教程）写入 workspace/output/mattpocock-skills-tutorial，并生成 HANDOFF.md。必须先完成 /init-zh-skills，且仅允许成功运行一次。
---

# `/run-tutorial` 基于中文版首次全量生成教程（仅允许成功运行一次）

每次调用先读取 `workspace/state/tutorial_init_progress.json`：若为 `idle` 则进入 `prep_and_inventory`，否则从断点续作。

1. **Phase 1: `prep_and_inventory`** — 执行 `bash workflow/scripts/prep_tutorial_init.sh`。
   - **若返回 `BLOCKED [防呆拦截]`（例如还没跑 `/init-zh-skills`，或已完成过首次生成），立即停止并原样告知用户。**
   - 读取 `workspace/state/tutorial_init_inventory.json`，按目录把中文版源码划分分析批次写入 `tutorial_init_progress.json`，推进到 `analyze_repos`。
2. **Phase 2: `analyze_repos`** — 委派 `repo-reader` 分批分析 `workspace/output/mattpocock-skills-zh/`，把事实笔记写入 `workspace/state/facts/<batch_id>.md`，推进到 `plan_outline`。
3. **Phase 3: `plan_outline`** — 在 `workspace/state/outline.md` 规划写入 `workspace/output/mattpocock-skills-tutorial/` 的 5 层递进目录（`README.md`、`00-入门准备/`（**必含结合 `justBChen/mattpocock-skills-zh` 安装到 Claude Code、Codex、GitHub Copilot、Gemini CLI 等 AI 工具的实操章节**）、`01-快速上手/`、`02-核心原理与机制/`、`03-模块拆解与组合实战/`、`04-进阶定制与工程化/`、`appendix/术语直白表.md`），拆分章节任务写入 `tutorial_init_progress.json`，推进到 `write_chapters`。
4. **Phase 4: `write_chapters`** — 逐章依据 `workflow/STYLE_RULES.md` 与中文版事实笔记编写到 `workspace/output/mattpocock-skills-tutorial/`，每章通过 `check_style.py` 与 `tutorial-reviewer` 审校后标记 `done`。全部完成后跑全局 `python3 workflow/scripts/check_style.py workspace/output/mattpocock-skills-tutorial/`，推进到 `finalize_and_handoff`。
5. **Phase 5: `finalize_and_handoff`** — 写入 `workspace/output/mattpocock-skills-tutorial/.tutorial-sync-meta.json`（含 `last_synced_zh_sha`、`upstream_sha`、`synced_at`）；在教程子仓提交并尝试 `git push origin main`；在主仓 `git add workspace/output/mattpocock-skills-tutorial`；生成/更新根目录 `HANDOFF.md`；将 `tutorial_init_progress.json` 设为 `completed`。
