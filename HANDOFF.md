# HANDOFF 流水线交接记录

> 本文件由工作流自动维护，记录 3-Submodule 串行流水线的当前状态，供下一个会话或 `/clear`、`/compact` 之后续作使用。

## 当前状态（2026-12-29 更新）

- `/init-zh-skills` 首次全量迁移：**已完成**
- `/run-tutorial` 首次全量教程：**已完成**
- 教程「零出处括注」改造：**已完成**（2026-12-28 用户反馈后执行，详见下方「教程零出处改造」一节）
- `/sync-zh-skills`、`/sync-tutorial` 增量同步：尚未使用过

## 教程零出处改造（2026-12-28 至 29）

- 起因：用户指出正文穿插大量「出处：某文件第 N 行」是审计报告写法，不是教程写法；拍板彻底删除全部出处括注与行号定位，不改成链接。
- 清理量：改前全教程 179 处「出处：」与 719 处行号引用（脚本命中 603 处），改后零残留；行号指代替换为小节名、字段名、文件内位置描述（70 个节名 233 处经脚本核验在中文版仓 100% 存在）。
- 规范固化：`workflow/STYLE_RULES.md` 新增「溯源呈现规范（正文零出处括注）」一节；`workflow/scripts/check_style.py` 新增 CITATION_RE 拦截（「出处：」「（出处」「| 出处 |」「第 N 至 M 行」「第 N 行」，代码块内不查）；`.claude/hooks/post_write_check.sh` 提示语与 `.claude/agents/tutorial-reviewer.md` 检查项同步更新。
- 保留边界：issue 编号、版本号与日期、说明性文件规模数字（「一份 25 行的脚本」）、读者操作要用的文件路径、代码块里的源文件原文、章节自身编号。
- 改造后独立抽查审校：前三层 8 必须改加 17 建议（全部修复，含英文模板节名在中文版 docs 页不存在、两份分类 README 分组标题混拼、「唯一随附脚本」复合限定丢失等实质问题）；03 层前四章 2 条建议（已修）；05 章 PASS 零问题；06 章 9 处（已修）；07 章代理两次被 API 审查中断，改用脚本机器核对八项关键事实全部通过；04 层加术语表 5 必须改加 8 建议（全部修复，含 #905 实为 PR 清除破折号、user-invoked 词条「编排调度」无据、六个标准安装块计数等）。
- 终检：check_style 27 文件 ALL PASSED、内部链接 209 断链 0、内部状态泄漏 0、比喻残留 0、术语表 297 条与五组条数不变。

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

## 3. 中文版文件到教程章节的映射表

`/sync-tutorial` 的 `map_impact` 阶段用这张表锁定受影响章节。左列是中文版仓 `workspace/output/mattpocock-skills-zh/` 里的变动位置，右列是需要复查并按需更新的教程章节（路径相对教程仓根目录）。

| 中文版仓变动位置 | 受影响教程章节 |
| --- | --- |
| `README.md` | `00-入门准备/01-这套技能库是什么.md`、`00-入门准备/03-安装到ClaudeCode.md`、`00-入门准备/04-安装到Codex、Copilot与GeminiCLI.md`、`01-快速上手/03-27个正式技能速查表.md`、`appendix/术语直白表.md` |
| `AGENTS.md` | `00-入门准备/01-这套技能库是什么.md`、`00-入门准备/02-预备知识与环境.md`、`02-核心原理与机制/01-技能文件结构与发现机制.md`、`02-核心原理与机制/04-插件打包与分发机制.md`、`03-模块拆解与组合实战/07-在建与冻结技能.md`、`04-进阶定制与工程化/02-技能库的工程化配套.md` |
| `GLOSSARY.md`、`SCOPE.md` | `00-入门准备/01-这套技能库是什么.md`、`04-进阶定制与工程化/02-技能库的工程化配套.md`、`appendix/术语直白表.md` |
| `CONTRIBUTING.md`、`.github/ISSUE_TEMPLATE/` | `04-进阶定制与工程化/02-技能库的工程化配套.md` |
| `CHANGELOG.md` | `00-入门准备/05-安装验证与排错.md`、`02-核心原理与机制/04-插件打包与分发机制.md`、`02-核心原理与机制/05-项目接入机制三层间接引用.md`、`02-核心原理与机制/06-文档层与技能层分工.md`、`04-进阶定制与工程化/04-已知缺陷与规避汇总.md` |
| `package.json`、`scripts/` | `00-入门准备/03-安装到ClaudeCode.md`、`00-入门准备/05-安装验证与排错.md`、`02-核心原理与机制/04-插件打包与分发机制.md`、`04-进阶定制与工程化/01-编写你自己的技能.md`、`04-进阶定制与工程化/02-技能库的工程化配套.md` |
| `.claude-plugin/marketplace.json`、`.claude-plugin/plugin.json` | `00-入门准备/01-这套技能库是什么.md`、`00-入门准备/03-安装到ClaudeCode.md`、`00-入门准备/04-安装到Codex、Copilot与GeminiCLI.md`、`00-入门准备/05-安装验证与排错.md`、`01-快速上手/03-27个正式技能速查表.md`、`02-核心原理与机制/01-技能文件结构与发现机制.md`、`02-核心原理与机制/04-插件打包与分发机制.md`、`03-模块拆解与组合实战/07-在建与冻结技能.md`、`04-进阶定制与工程化/03-hook实战git-guardrails.md` |
| `.agents/invocation.md`、`.agents/install-block.md`、`.agents/writing-docs.md` | `00-入门准备/02-预备知识与环境.md`、`00-入门准备/03-安装到ClaudeCode.md`、`00-入门准备/04-安装到Codex、Copilot与GeminiCLI.md`、`02-核心原理与机制/01-技能文件结构与发现机制.md`、`02-核心原理与机制/02-触发与调用机制.md`、`02-核心原理与机制/06-文档层与技能层分工.md` |
| `.agents/adr/` | `00-入门准备/03-安装到ClaudeCode.md`、`00-入门准备/04-安装到Codex、Copilot与GeminiCLI.md`、`02-核心原理与机制/04-插件打包与分发机制.md`、`02-核心原理与机制/05-项目接入机制三层间接引用.md`、`04-进阶定制与工程化/02-技能库的工程化配套.md` |
| `.out-of-scope/` | `00-入门准备/01-这套技能库是什么.md`、`00-入门准备/05-安装验证与排错.md`、`03-模块拆解与组合实战/01-想法澄清组grilling系列.md`、`03-模块拆解与组合实战/07-在建与冻结技能.md`、`04-进阶定制与工程化/02-技能库的工程化配套.md` |
| `skills/engineering/ask-matt/`、`grill-with-docs/`、`domain-modeling/`、`codebase-design/`、`diagnosing-bugs/`、`code-review/` | `01-快速上手/03-27个正式技能速查表.md`、`02-核心原理与机制/03-附属文件与按需加载.md`、`03-模块拆解与组合实战/01-想法澄清组grilling系列.md`、`03-模块拆解与组合实战/03-实现与质量组.md`、`03-模块拆解与组合实战/04-架构与设计组.md`、`03-模块拆解与组合实战/05-知识沉淀组.md`、`03-模块拆解与组合实战/06-辅助工具组.md`、`04-进阶定制与工程化/04-已知缺陷与规避汇总.md`、`appendix/术语直白表.md` |
| `skills/engineering/to-spec/`、`to-tickets/`、`triage/`、`wayfinder/` | `01-快速上手/02-跑通一条最小工作流.md`、`01-快速上手/03-27个正式技能速查表.md`、`02-核心原理与机制/05-项目接入机制三层间接引用.md`、`03-模块拆解与组合实战/02-任务流水线组从想法到工单.md`、`04-进阶定制与工程化/04-已知缺陷与规避汇总.md` |
| `skills/engineering/implement/`、`implement-spec/`、`tdd/` | `01-快速上手/03-27个正式技能速查表.md`、`03-模块拆解与组合实战/02-任务流水线组从想法到工单.md`、`03-模块拆解与组合实战/03-实现与质量组.md`、`04-进阶定制与工程化/04-已知缺陷与规避汇总.md` |
| `skills/engineering/improve-codebase-architecture/`、`prototype/` | `03-模块拆解与组合实战/04-架构与设计组.md`、`04-进阶定制与工程化/04-已知缺陷与规避汇总.md`、`appendix/术语直白表.md` |
| `skills/engineering/setup-matt-pocock-skills/`、`retro/` | `01-快速上手/02-跑通一条最小工作流.md`、`02-核心原理与机制/05-项目接入机制三层间接引用.md`、`03-模块拆解与组合实战/02-任务流水线组从想法到工单.md`、`03-模块拆解与组合实战/05-知识沉淀组.md`、`04-进阶定制与工程化/04-已知缺陷与规避汇总.md` |
| `skills/engineering/pr/`、`wizard/`、`research/` | `03-模块拆解与组合实战/05-知识沉淀组.md`、`03-模块拆解与组合实战/06-辅助工具组.md`、`04-进阶定制与工程化/04-已知缺陷与规避汇总.md` |
| `skills/productivity/grilling/`、`grill-me/` | `01-快速上手/01-第一次调用技能.md`、`03-模块拆解与组合实战/01-想法澄清组grilling系列.md`、`04-进阶定制与工程化/04-已知缺陷与规避汇总.md`、`appendix/术语直白表.md` |
| `skills/productivity/writing-for-agents/` | `02-核心原理与机制/03-附属文件与按需加载.md`、`03-模块拆解与组合实战/05-知识沉淀组.md`、`04-进阶定制与工程化/01-编写你自己的技能.md` |
| `skills/productivity/teach/`、`handoff/`、`to-questionnaire/`、`wait-what/` | `03-模块拆解与组合实战/05-知识沉淀组.md`、`04-进阶定制与工程化/04-已知缺陷与规避汇总.md` |
| `skills/misc/git-guardrails-claude-code/` | `00-入门准备/05-安装验证与排错.md`、`03-模块拆解与组合实战/07-在建与冻结技能.md`、`04-进阶定制与工程化/03-hook实战git-guardrails.md` |
| `skills/misc/` 其余技能、`skills/deprecated/` | `00-入门准备/01-这套技能库是什么.md`、`01-快速上手/03-27个正式技能速查表.md`、`03-模块拆解与组合实战/07-在建与冻结技能.md` |
| `skills/in-progress/` | `01-快速上手/03-27个正式技能速查表.md`、`03-模块拆解与组合实战/07-在建与冻结技能.md`、`appendix/术语直白表.md` |
| `docs/engineering/`、`docs/productivity/`、`docs/agents/` | `02-核心原理与机制/06-文档层与技能层分工.md`、`03-模块拆解与组合实战/` 对应技能组各章、`04-进阶定制与工程化/04-已知缺陷与规避汇总.md` |
| 任意 `SKILL.md` 的 frontmatter（`name`、`description`、`disable-model-invocation`、`argument-hint`、`metadata.credits`） | `01-快速上手/03-27个正式技能速查表.md`、`02-核心原理与机制/01-技能文件结构与发现机制.md`、`02-核心原理与机制/02-触发与调用机制.md` |
| 任意 `agents/openai.yaml`（`policy.allow_implicit_invocation`、`interface` 块） | `01-快速上手/03-27个正式技能速查表.md`、`02-核心原理与机制/01-技能文件结构与发现机制.md`、`02-核心原理与机制/02-触发与调用机制.md`、`04-进阶定制与工程化/01-编写你自己的技能.md` |

映射表用法：变动文件命中左列哪一行，就复查右列对应章节；右列章节只改受影响的部分，不动无关内容。变动只涉及错别字修正或纯排版时，可以判定教程无需更新，但要把这个判断记进 `workspace/state/decisions.md`。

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
