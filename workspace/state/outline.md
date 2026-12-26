# 教程目录规划（outline）

目标仓库：`workspace/output/mattpocock-skills-tutorial/`
读者画像：有 C++ 开发经验（熟悉命令行、Git、文本配置、脚本执行、模块化拆分），不默认熟悉 TypeScript/Node 生态与 AI 编程工具社区行话。
写作基准：`workflow/STYLE_RULES.md` 六条硬性规则；事实来源：`workspace/state/facts/` 九份笔记；所有机制描述必须与 `workspace/output/mattpocock-skills-zh` 真实文件一致并注明出处路径。
译名统一（全教程强制）：agent=智能体（首次出现括号注英文）、smart zone=聪明区、loop=循环；引用中文版原文时保留原文写法。

## 第一层：README.md（教程总入口）

- README.md：教程定位、读者画像、五层学习路径导航（每层一句话说明学完能做什么）、全套目录树、教程与中文版技能仓（justBChen/mattpocock-skills-zh）及上游（mattpocock/skills，MIT 协议）的关系、事实基准提交号。
- 依赖笔记：repo_core_1。

## 第二层：00-入门准备/（5 章，含安装实操，必须覆盖 Claude Code、Codex、GitHub Copilot、Gemini CLI）

1. 01-这套技能库是什么.md：上游 mattpocock/skills 的来源与定位；中文版 justBChen/mattpocock-skills-zh；27 个正式技能（工程 20 加效率 7）解决什么问题；skills 下 engineering、productivity、misc、in-progress、deprecated 五个分类目录；"技能"的定义（一个目录加一份 SKILL.md 指令文件）。依赖笔记：repo_core_1、repo_core_2。
2. 02-预备知识与环境.md：需要的环境（命令行、Git、Node.js 与 npx、至少一个 AI 编程工具）；核心概念直白解释：agent（智能体）、skill（技能）、frontmatter（Markdown 文件头部两条三横线之间的 YAML 配置块）、hook（钩子，工具在特定时机自动执行的脚本）、slash command（斜杠命令）、subagent（子智能体）；用户调用与模型调用两种触发方式的初步概念。依赖笔记：repo_core_1、repo_core_2。
3. 03-安装到ClaudeCode.md：完整实操。路线：先 `claude plugin marketplace add justBChen/mattpocock-skills-zh`，再 `claude plugin install mattpocock-skills@mattpocock`（市场名 mattpocock 取自仓库自带 .claude-plugin/marketplace.json 的 name 字段；官方市场只收录英文原版，所以必须加中文版市场）；安装后验证方法；开发者本地方式 scripts/link-skills.sh（链接到 ~/.claude/skills 与 ~/.agents/skills，排除 deprecated 与 misc，保留 in-progress）；单技能安装格式 `npx skills@latest add justBChen/mattpocock-skills-zh --skill=<name>`。依赖笔记：repo_core_1、repo_core_2、skills_misc。
4. 04-安装到Codex、Copilot与GeminiCLI.md：中文版 README.md 五条安装路线中其余四条的完整命令与前提条件（Codex、GitHub Copilot 含 settings JSON 的 repo 字段、Gemini CLI、skills.sh 通用方式）；misc 三个技能只能走 skills.sh 单技能格式的原因（不在 plugin.json 的 skills 数组）；以中文版 README 的命令为准的说明（.agents/install-block.md 仍保留上游标识，属已知不一致）。依赖笔记：repo_core_1、skills_misc。
5. 05-安装验证与排错.md：确认安装成功的检查方法；常见故障与原因：frontmatter 值含"冒号加空格"未加引号导致安装器静默跳过（CHANGELOG #905 事故与 check-frontmatter.mjs 的由来）、git-guardrails 缺 jq 时放行（#898）、link-skills.sh 的自链接保护；更新与卸载方式；版本同步链（package.json 1.3.2 经 npm run version 同步 plugin.json 与 marketplace.json）。依赖笔记：repo_core_1、repo_core_2、skills_misc。

## 第三层：01-快速上手/（3 章）

1. 01-第一次调用技能.md：两种调用方式的实际体验：用户调用（斜杠命令，frontmatter 带 disable-model-invocation: true）与模型调用（description 匹配场景时自动触发）；用最简单的单行委派技能 grill-me 做第一个例子；调用话术与预期输出。依赖笔记：repo_core_1、skills_productivity。
2. 02-跑通一条最小工作流.md：用一个小需求走完主链前半段：grill-with-docs（连环追问澄清）然后 to-spec（生成规格）然后 to-tickets（拆分工单）；每步的命令、产出物位置、产出物内容示例；本地工单路径 .scratch/<feature-slug>/issues/<NN>-<slug>.md。依赖笔记：skills_engineering_d、skills_engineering_a、skills_productivity。
3. 03-27个正式技能速查表.md：全部正式技能一览表：名称、一句话用途、调用命令、调用方式（用户/模型）、所属目录、附属文件；按 engineering 与 productivity 分两张表；in-progress 与 misc 的安装差异提示。依赖笔记：全部九份。

## 第四层：02-核心原理与机制/（6 章）

1. 01-技能文件结构与发现机制.md：SKILL.md 的完整结构（frontmatter 字段逐个讲：name、description、disable-model-invocation、metadata.credits、argument-hint）；目录扫描与技能发现；agents/openai.yaml 的结构与字段（interface 块、policy 块的 allow_implicit_invocation）；两侧开关必须同步的规则（.agents/invocation.md 第 10 行）。依赖笔记：repo_core_1、skills_engineering_a。
2. 02-触发与调用机制.md：用户调用与模型调用的完整规则（.agents/invocation.md）；description 如何决定模型何时自动触发；disable-model-invocation: true 的 11 个工程技能与 9 个可模型调用技能的分布；单行委派模式（grill-with-docs、triage、wayfinder、improve-codebase-architecture 都委派其他技能）。依赖笔记：repo_core_1、skills_engineering_a、skills_engineering_b、skills_productivity。
3. 03-附属文件与按需加载.md：主 SKILL.md 保持精简、附属文件按需引用的机制；实例拆解：PHASE-BOUNDARIES.md（五问决策树）、DEEPENING.md（依赖四分类）、DESIGN-IT-TWICE.md（3 个以上并行子智能体出接口方案）、ADR-FORMAT.md、GLOSSARY-FORMAT.md、hitl-loop.template.sh（step/capture 两函数、KEY=VALUE 回传）、tdd 的 tests.md 与 mocking.md、teach 的三个 FORMAT 文件。依赖笔记：skills_engineering_a、skills_engineering_c、skills_productivity。
4. 04-插件打包与分发机制.md：.claude-plugin/marketplace.json 与 plugin.json 逐字段含义；skills 数组 27 条与正式技能的关系；版本同步链与 sync-plugin-version.mjs；ADR 0002（以 Claude Code 插件形式发布、Codex 推迟及三段更新）；ADR 0001（硬依赖才在 setup 里显式指路）。依赖笔记：repo_core_1、repo_core_2。
5. 05-项目接入机制三层间接引用.md：setup-matt-pocock-skills 的五步流程（探索、A/B/C 三部分提问、草稿确认、写入、收尾）；产出 docs/agents/issue-tracker.md、domain.md、triage-labels.md 与 CLAUDE.md 或 AGENTS.md 里的英文 ## Agent skills 块；三层间接引用设计：技能文件全仓库一致、仓库差异只在 docs/agents/、CLAUDE.md 只放一行指针；wayfinder 写死路径导致缺陷的教训（CHANGELOG.md:321）；三份 issue-tracker 模板（GitHub、GitLab、本地）的固定三节接口。依赖笔记：skills_engineering_c。
6. 06-文档层与技能层分工.md：docs/engineering 与 docs/productivity 是给人的文档页（.agents/writing-docs.md 的模板与 14 条完成标准），SKILL.md 是给代理执行的；docs 页装对照表、已知缺陷与 issue 编号、绝无步骤复述；冲突时以 SKILL.md 为准（docs/engineering/ask-matt.md 第 91 行）；实读对照实例一篇。依赖笔记：repo_core_1、skills_engineering_a、skills_productivity。

## 第五层：03-模块拆解与组合实战/（7 章）

1. 01-想法澄清组grilling系列.md：grilling 是唯一提问原语（问答规则、每轮问题数、停止条件）；grill-me 与 grill-with-docs 两个单行入口的差别（后者带 docs 与 GLOSSARY 上下文）；与 domain-modeling 的配合；只装入口不装 grilling 会静默失效的坑；grilling-question-metadata、question-limits、native-question-tool 三个范围外决策的背景。依赖笔记：skills_productivity、skills_engineering_a、repo_core_2。
2. 02-任务流水线组从想法到工单.md：主链全图：grill-with-docs 然后 to-spec 然后 to-tickets 然后 implement 然后 code-review 然后 retro；wayfinder 多会话规划车道（地图五节模板、wayfinder:map 标签、经 /to-spec #<map_issue> 汇入主链）；triage 平行车道（AGENT-BRIEF.md、OUT-OF-SCOPE.md、五状态标签）；两条车道在 ready-for-agent 汇合；gh 命令与本地工单两种落地方式。依赖笔记：skills_engineering_d、skills_engineering_c。
3. 03-实现与质量组.md：implement（按工单实现、不关工单的坑、并行 git 事故）与 implement-spec（四小时评审循环、worktree 撞车）的分工；tdd 三文件（SKILL.md 判断规则、tests.md 好坏测试示例、mocking.md 边界与依赖注入）；红绿循环与"重构不属于该循环"的正文口径（#589）；code-review 的评审流程。依赖笔记：skills_engineering_b、skills_engineering_c、skills_engineering_a。
4. 04-架构与设计组.md：codebase-design（DEEPENING.md 依赖四分类、DESIGN-IT-TWICE.md 并行子智能体出方案）；improve-codebase-architecture（HTML-REPORT.md 报告骨架、CDN 离线坏页的坑）；prototype（LOGIC.md 与 UI.md 两条分支、一次性原型定位）。依赖笔记：skills_engineering_a、skills_engineering_b。
5. 05-知识沉淀组.md：domain-modeling（ADR-FORMAT.md、GLOSSARY-FORMAT.md、种子模板机制）；research（嵌套代理缺陷 #530）；retro；handoff（会话交接文档）；teach（三个 FORMAT 文件、学习记录、已知缺陷 #335、#377、#725）。依赖笔记：skills_engineering_a、skills_engineering_b、skills_productivity。
6. 06-辅助工具组.md：pr（CREDITS.md 署名机制、pr 模板）；wizard（template.sh 235 行逐函数拆解、Stripe 示例、可模型调用、#693）；diagnosing-bugs（hitl-loop.template.sh、脱敏段与 docs 页矛盾提醒）；ask-matt（PHASE-BOUNDARIES.md 五问决策树）；resolving-merge-conflicts 归档说明（v1.3.0 移除、无技能目录、文档保留）。依赖笔记：skills_engineering_a、skills_engineering_b、skills_engineering_d。
7. 07-在建与冻结技能.md：in-progress 分类的毕业机制（wizard 是毕业实例）；9 个在建技能逐个概览（claude-handoff、ea、loop-me、perfect-docs 六主题文件、setup-ts-deep-modules 与 dependency-cruiser.config.cjs、software-factory 五平台清单、writing 三件套的探索/利用分工）；misc 三个冻结技能（git-guardrails、migrate-to-shoehorn、scaffold-exercises）；deprecated 空目录规则；不进 plugin.json 不进 README 无 docs 页的发布面差别；单技能安装方式。依赖笔记：skills_inprogress、skills_misc。

## 第六层：04-进阶定制与工程化/（4 章）

1. 01-编写你自己的技能.md：writing-for-agents 的 45 条编号写作规则完整讲解（指针、两种负担、信息层级、完成标准、引导词、修剪、调用方式拆分、路由技能）；SKILL-MECHANICS.md 的机制说明；从零建一个技能目录的完整步骤（frontmatter、description 写法、agents/openai.yaml 同步）；check-frontmatter.mjs 本地校验。依赖笔记：skills_productivity、repo_core_2。
2. 02-技能库的工程化配套.md：scripts 四脚本逐个讲（check-frontmatter.mjs、link-skills.sh、list-skills.sh、sync-plugin-version.mjs）；package.json 四条 npm scripts；CONTRIBUTING.md 分流表；SCOPE.md 两条收录标准；.out-of-scope/ 11 个范围决策逐个概括；.agents/adr/ 两个 ADR；.github/ISSUE_TEMPLATE 三文件（bug.yml 六必填、idea.yml 双门槛、config.yml 禁空白）。依赖笔记：repo_core_1、repo_core_2。
3. 03-hook实战git-guardrails.md：Claude Code 的 PreToolUse hook 机制（matcher "Bash"）；配置写入 .claude/settings.json 或 ~/.claude/settings.json；block-dangerous-git.sh 25 行逐行拆解（jq 取 .tool_input.command、9 条 DANGEROUS_PATTERNS、命中 exit 2 并打 BLOCKED、否则 exit 0）；"$CLAUDE_PROJECT_DIR" 用法；安装步骤（复制脚本到 .claude/hooks/ 并 chmod +x）；已知缺陷 #301（git 全局选项绕过）与 #898（缺 jq 放行）。依赖笔记：skills_misc。
4. 04-已知缺陷与规避汇总.md：中文版内部不一致 8 处（最关键三处：wayfinder 英文节名引用、setup 标签创建矛盾 #616、tdd 描述口径 #589）与规避方法；上游已知 issue 汇总表（#139、#297、#301、#335、#377、#513、#530、#554、#589、#616、#693、#725、#898、#905 等，每条：现象、状态、规避）；docs/engineering/diagnosing-bugs.md 与 SKILL.md 的脱敏矛盾；译名并存说明。依赖笔记：skills_engineering_a、skills_engineering_b、skills_engineering_c、skills_engineering_d、skills_productivity、skills_misc、repo_core_2。

## 附录：appendix/术语直白表.md

- 汇总九份笔记的术语直白清单与 GLOSSARY.md 全部条目，去重合并，按主题分组（仓库结构类、调用机制类、流水线类、写作规范类、工具类）；每条：英文原词、中文统一译名、一句大白话解释、出处文件路径。
- 依赖笔记：全部九份。

## 全局约束

- 每章写完必须通过 `python3 workflow/scripts/check_style.py <文件>` 再交 tutorial-reviewer 审校。
- 正文禁止出现箭头符号与破折号；顺序关系用"然后、接着、接下来"或编号表述。
- 所有命令、路径、字段名必须与中文版仓真实文件一致，逐条可溯源；不确定的内容一律回读源文件核实，严禁猜测编造。
- 章节间互链使用相对路径 Markdown 链接。
