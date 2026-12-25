---
name: run-tutorial
description: 【仅首次】读取上游 mattpocock/skills，为有 C++ 经验程序员编写从入门到精通的简体中文教程（含中文版安装到 Claude 等 AI 工具的实操教程）写入 workspace/output/mattpocock-skills-tutorial，并生成 HANDOFF.md。完成后锁定禁止重复运行。
---

# `/run-tutorial` 首次全量生成中文教程（仅允许成功运行一次）

每次调用时先读取 `workspace/state/tutorial_init_progress.json`：若为 `idle`，重置进入 `prep_and_inventory`；否则从第一个未完成任务续作。

## 五阶段执行规范

1. **Phase 1: `prep_and_inventory`** — 执行 `bash workflow/scripts/prep_tutorial_init.sh`。
   - **若返回 `BLOCKED [防呆拦截]`，立即停止并原样告知用户改用 `/sync-tutorial`，严禁绕过。**
   - 读取 `workspace/state/tutorial_init_inventory.json`，按目录把上游源码划分成每批 5~10 个文件的分析任务写入 `tutorial_init_progress.json`，推进到 `analyze_repos`。
2. **Phase 2: `analyze_repos`** — 委派 `repo-reader` 分批提取事实笔记写入 `workspace/state/facts/<batch_id>.md`，每批更新 `tutorial_init_progress.json`，全部完成后推进到 `plan_outline`。
3. **Phase 3: `plan_outline`** — 通读 `workspace/state/facts/`，在 `workspace/state/outline.md` 规划写入 `workspace/output/mattpocock-skills-tutorial/` 的 5 层递进目录：
   - `README.md`（总目录、适用读者说明、学习路线）
   - `00-入门准备/`（仓库定位与全景 + **必含独立章节：`02-将中文版安装到Claude等AI工具.md`，结合 `https://github.com/justBChen/mattpocock-skills-zh` 写清安装到 Claude Code、Codex、GitHub Copilot、Gemini CLI 及 `npx skills` 的具体命令与初始化步骤**）
   - `01-快速上手/`（高频实用技能与最小可运行流程）
   - `02-核心原理与机制/`（文件发现与加载、用户触发与模型自动触发机制、上下文与状态流转、钩子与边界控制）
   - `03-模块拆解与组合实战/`（逐个核心模块拆解与开发全链路组合用法）
   - `04-进阶定制与工程化/`（修改现有技能、编写自定义技能、团队落地与排错）
   - `appendix/术语直白表.md`（源码原生英文词与大白话对照）
   将每个待写 Markdown 拆为独立任务写入 `tutorial_init_progress.json`，取舍记入 `decisions.md`，推进到 `write_chapters`。
4. **Phase 4: `write_chapters`** — 逐章依据 `workflow/STYLE_RULES.md` 与事实笔记编写到 `workspace/output/mattpocock-skills-tutorial/`；每章通过 `PostToolUse` 自动 `check_style.py` 校验并交 `tutorial-reviewer` 审校通过后标记 `done`。全部完成后运行全局 `python3 workflow/scripts/check_style.py workspace/output/mattpocock-skills-tutorial/`，推进到 `finalize_and_handoff`。
5. **Phase 5: `finalize_and_handoff`** — 写入 `workspace/output/mattpocock-skills-tutorial/.tutorial-sync-meta.json`（含 `last_synced_sha`、`synced_at`）；在教程子仓执行 `git add -A`、`git commit -m "docs: initial C++-oriented Chinese tutorial (<short_sha>)"` 并尝试 `git push origin main`；在工作流主仓 `git add workspace/output/mattpocock-skills-tutorial`；依据 `workflow/HANDOFF_TEMPLATE.md` 生成/更新根目录 `HANDOFF.md`；将 `tutorial_init_progress.json` 设为 `completed`，输出完成汇报。
