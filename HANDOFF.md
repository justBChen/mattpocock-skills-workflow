# HANDOFF 流水线交接记录

> 本文件由工作流自动维护，记录 3-Submodule 串行流水线的当前状态，供下一个会话或 `/clear`、`/compact` 之后续作使用。

## 当前状态（2026-12-26 更新）

- `/init-zh-skills` 首次全量迁移：**已完成**
- `/run-tutorial` 首次全量教程：**已完成**
- `/sync-zh-skills`、`/sync-tutorial` 增量同步：尚未使用过

## 中文版技能仓迁移结果

- 上游源仓：`workspace/repos/mattpocock-skills`，同步到提交 `688f28b1fffc493a91d0d92f4a41ec1a8a853194`
- 中文版仓：`workspace/output/mattpocock-skills-zh`，远端 `git@github.com:justBChen/mattpocock-skills-zh.git`
- 中文版提交：`120a9c5`（feat: 首次全量迁移中文版技能仓），已推送到远端 `main` 分支，184 个文件变更
- 迁移内容：128 个文档译为简体中文、2 个说明型 JSON（`.claude-plugin/marketplace.json`、`.claude-plugin/plugin.json`）描述字段中文化、53 个脚本与配置文件原样复制
- 全量校验：`python3 workflow/scripts/check_zh_skills.py` 返回 `ALL PASSED`（132 个文件）
- 防呆基准文件：`.zh-sync-meta.json` 已写入中文版仓根目录并随提交入库，记录 `last_synced_sha=688f28b1fffc493a91d0d92f4a41ec1a8a853194`

## 中文教程仓生成结果

- 教程仓：`workspace/output/mattpocock-skills-tutorial`，远端 `git@github.com:justBChen/mattpocock-skills-tutorial.git`
- 事实基准：中文版仓 `120a9c5`（对应上游 `688f28b1fffc`），插件版本 1.3.2
- 教程结构：27 个文件，五层递进
  - `README.md`：总入口，学习路径导航、译名统一说明、写作口径
  - `00-入门准备/` 5 章：技能库总览、预备知识与环境、安装到 Claude Code、安装到 Codex 与 Copilot 与 Gemini CLI、安装验证与排错
  - `01-快速上手/` 3 章：第一次调用技能、跑通一条最小工作流、27 个正式技能速查表
  - `02-核心原理与机制/` 6 章：技能文件结构与发现、触发与调用、附属文件按需加载、插件打包分发、项目接入三层间接引用、文档层与技能层分工
  - `03-模块拆解与组合实战/` 7 章：按技能组拆解（grilling 系列、任务流水线、实现质量、架构设计、知识沉淀、辅助工具、在建与冻结）
  - `04-进阶定制与工程化/` 4 章：编写自己的技能、工程化配套、hook 实战 git-guardrails、已知缺陷与规避汇总
  - `appendix/术语直白表.md`：297 条术语，五组分类，含 13 组译名冲突注记
- 质量流程：9 批 `repo-reader` 事实分析（3955 行笔记在 `workspace/state/facts/`）、6 个写作代理、4 批 `tutorial-reviewer` 审校（第三批因 API 内容审查错误拆分重试）共修复约 139 处问题
- 最终复检：`check_style.py` 全局 `ALL PASSED`（27 文件）、内部链接 208 断链 0、内部流水线状态泄漏 0、比喻词残留 0、译名残留 59 处均为合法引用语境
- 防呆基准文件：`.tutorial-sync-meta.json` 已写入教程仓根目录，记录 `last_synced_zh_sha=120a9c5`、`upstream_sha=688f28b1fffc`

## 防呆锁状态

- `/init-zh-skills` 与 `/run-tutorial` 均已成功运行一次，**禁止再次运行**
- 上游后续更新一律走增量顺序：先 `/sync-zh-skills` 再 `/sync-tutorial`
- 严禁删除 `.zh-sync-meta.json` 或 `.tutorial-sync-meta.json`

## 关键决策（详见 workspace/state/decisions.md）

1. 译名统一最终口径：agent=智能体、smart zone=聪明区、loop=循环（"人在回路"作为 human in the loop 固定译名除外）、grilling 动作=盘问（技能名保留英文）、token=词元；引用中文版原文保留原写法并注明
2. 教程如实呈现缺陷：中文版仓 8 处内部不一致、上游已知 issue 17 条、docs 页滞后于 SKILL.md 的三处矛盾（#589、#616、#674）都在对应章节提醒并给规避方法，汇总在教程 `04-进阶定制与工程化/04-已知缺陷与规避汇总.md`
3. issue #616 状态勘误：已在 1.3.2 版修复（落在 setup SKILL.md 第 108 行），滞后的是 docs 页第 67 行
4. 有据边界写法：文档未记录的终端回显写"文档未记录，以实际回显为准"，不编造；单技能 npx 命令按 README 标识替换规则推导并注明依据
5. 教程正文不得出现内部流水线名称（workspace/state/facts 笔记名等），出处一律指向中文版仓真实文件
6. README.md 五条安装路线仓库标识改为 `justBChen/mattpocock-skills-zh`；Claude Code 安装为先 `claude plugin marketplace add justBChen/mattpocock-skills-zh` 再 `claude plugin install mattpocock-skills@mattpocock`（官方市场只收录英文原版）

## 下一步

流水线首次全量已全部完成。后续上游更新时按增量顺序执行：先 `/sync-zh-skills`（按 Git 差异增量迁移变动文件）再 `/sync-tutorial`（按中文版差异更新受影响教程章节）。

## 状态文件位置

- 迁移进度：`workspace/state/zh_init_progress.json`（`completed`）
- 教程进度：`workspace/state/tutorial_init_progress.json`（`completed`）
- 迁移清单：`workspace/state/zh_init_inventory.json`、`workspace/state/tutorial_init_inventory.json`
- 教程大纲：`workspace/state/outline.md`
- 事实笔记：`workspace/state/facts/`（9 份，3955 行）
- 决策记录：`workspace/state/decisions.md`
