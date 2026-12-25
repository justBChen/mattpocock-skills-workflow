# HANDOFF 流水线交接记录

> 本文件由工作流自动维护，记录 3-Submodule 串行流水线的当前状态，供下一个会话或 `/clear`、`/compact` 之后续作使用。

## 当前状态（2026-12-25 更新）

- `/init-zh-skills` 首次全量迁移：**已完成**
- `/run-tutorial` 首次全量教程：**未开始**（这是下一步）
- `/sync-zh-skills`、`/sync-tutorial` 增量同步：尚未使用过

## 中文版技能仓迁移结果

- 上游源仓：`workspace/repos/mattpocock-skills`，同步到提交 `688f28b1fffc493a91d0d92f4a41ec1a8a853194`
- 中文版仓：`workspace/output/mattpocock-skills-zh`，远端 `git@github.com:justBChen/mattpocock-skills-zh.git`
- 中文版提交：`120a9c5`（feat: 首次全量迁移中文版技能仓），已推送到远端 `main` 分支，184 个文件变更
- 迁移内容：128 个文档译为简体中文、2 个说明型 JSON（`.claude-plugin/marketplace.json`、`.claude-plugin/plugin.json`）描述字段中文化、53 个脚本与配置文件原样复制
- 全量校验：`python3 workflow/scripts/check_zh_skills.py` 返回 `ALL PASSED`（132 个文件）
- 防呆基准文件：`.zh-sync-meta.json` 已写入中文版仓根目录并随提交入库，记录 `last_synced_sha=688f28b1fffc493a91d0d92f4a41ec1a8a853194`

## 防呆锁状态

- `/init-zh-skills` 已成功运行一次，**禁止再次运行**；上游后续更新一律走 `/sync-zh-skills` 增量同步
- `/run-tutorial` 尚未运行，允许运行一次；完成后写入 `.tutorial-sync-meta.json`，此后只能走 `/sync-tutorial`
- 严禁删除 `.zh-sync-meta.json` 或 `.tutorial-sync-meta.json`

## 关键决策（详见 workspace/state/decisions.md）

1. README.md 五条安装路线的仓库标识改为 `justBChen/mattpocock-skills-zh`，顶部注明上游出处与 MIT 协议；Claude Code 安装改写为先 `claude plugin marketplace add justBChen/mattpocock-skills-zh` 再 `claude plugin install mattpocock-skills@mattpocock`（官方市场只收录英文原版）
2. frontmatter 的 `name`、键名、布尔配置保留英文原样，`description` 与 `argument-hint` 提示文字译为中文；代码块与行内代码一律不改动
3. 统一术语表已定稿（module=模块、interface=接口、seam=接缝、beat=节拍、runner=运行器、ticket tracker=工单系统、orchestrator=编排器等），后续教程编写与增量同步必须沿用
4. 锚点处理口径：纯文件内锚点随中文标题同步改（batch_e），有链接依赖不允许改动的标题保留英文（batch_g 的 Assets 节），以链接不失效为准

## 下一步

运行 `/run-tutorial`：基于 `workspace/output/mattpocock-skills-zh` 编写中文教程到 `workspace/output/mattpocock-skills-tutorial`，面向有 C++ 经验的程序员，包含把中文版安装到 Claude Code 等 AI 工具的教程。

## 状态文件位置

- 迁移进度：`workspace/state/zh_init_progress.json`（当前为 `completed`）
- 迁移清单：`workspace/state/zh_init_inventory.json`
- 决策记录：`workspace/state/decisions.md`
