# 事实笔记：skills/in-progress（在建技能批次）

批次 id：skills_inprogress。
分析仓库根目录：`workspace/output/mattpocock-skills-zh`。下文所有相对路径都从这个根目录算起。

---

## 第一部分：模块定位与入口

### 1.1 目录定位（skills/in-progress/README.md）

- 目录标题是「进行中（In Progress）」，自我定位为 Beta 阶段（测试版）。原文（skills/in-progress/README.md 第 5 行）：「Beta 阶段。这些技能是有意公开的：拿去用，坏了什么告诉我。在它们毕业进入稳定分组之前，它们不进插件、不进顶层 README，没有文档页面，并且可能不打招呼就变更或消失。」
- 插件不携带这批技能；想装某一个要单独安装（skills/in-progress/README.md 第 7 至 11 行），命令原文：

```bash
npx skills@latest add justBChen/mattpocock-skills-zh --skill=<name>
```

- README.md 用一个平铺列表列出全部 9 个技能，每个技能一行说明并链接到它的 `SKILL.md`（skills/in-progress/README.md 第 13 至 21 行）。
- 仓库级规则佐证（AGENTS.md 第 6 行）：「`in-progress/`：测试版：有意公开以收集反馈，但不随插件发布」。
- 本地链接脚本的注释佐证（scripts/link-skills.sh 第 18 至 24 行，英文注释原文大意）：链接脚本跳过 `deprecated/` 和 `misc/`，但 `in-progress/` 仍然会被链接进本地技能目录，因为它有意公开、想收集反馈，本地安装正是反馈回路运行的地方。AGENTS.md 第 23 行给出脚本用法：运行 `scripts/link-skills.sh` 会把除 `deprecated/` 和 `misc/` 之外的每个技能符号链接进 `~/.claude/skills` 和 `~/.agents/skills`。

### 1.2 本批 9 个技能与文件清单

| 技能目录 | 文件 | 调用方式 |
| --- | --- | --- |
| skills/in-progress/claude-handoff/ | SKILL.md、agents/openai.yaml | 用户手动调用（frontmatter 有 `disable-model-invocation: true`） |
| skills/in-progress/ea/ | SKILL.md、agents/openai.yaml | 用户手动调用 |
| skills/in-progress/loop-me/ | SKILL.md、agents/openai.yaml | 用户手动调用 |
| skills/in-progress/perfect-docs/ | SKILL.md、examples.md、guides.md、learn.md、links.md、reference.md、style.md、agents/openai.yaml | 模型可调用（frontmatter 没有 `disable-model-invocation` 字段，是本批唯一） |
| skills/in-progress/setup-ts-deep-modules/ | SKILL.md、dependency-cruiser.config.cjs、agents/openai.yaml | 用户手动调用 |
| skills/in-progress/software-factory/ | SKILL.md、EXAMPLE-TASKS.md、GIT-HOSTS.md、OBSERVABILITY-PLATFORMS.md、RUNNERS.md、TICKET-TRACKERS.md | 用户手动调用；本批唯一没有 agents/openai.yaml 的技能 |
| skills/in-progress/writing-beats/ | SKILL.md、agents/openai.yaml | 用户手动调用 |
| skills/in-progress/writing-fragments/ | SKILL.md、agents/openai.yaml | 用户手动调用 |
| skills/in-progress/writing-shape/ | SKILL.md、agents/openai.yaml | 用户手动调用 |

（文件清单来自对 skills/in-progress/ 目录的实际枚举；调用方式来自各 SKILL.md 的 frontmatter。）

### 1.3 各技能 frontmatter 原文

- claude-handoff（skills/in-progress/claude-handoff/SKILL.md 第 1 至 6 行）：`name: claude-handoff`；`description: 把当前对话交接给一个全新的后台代理，让它立即接手工作。`；`argument-hint: "下一个会话将用于做什么？"`；`disable-model-invocation: true`。
- ea（skills/in-progress/ea/SKILL.md 第 1 至 5 行）：`name: ea`；`description: "你的行政助理：把任何事交给它，它会记住学到的东西，你永远不用管理它的上下文。"`；`disable-model-invocation: true`。
- loop-me（skills/in-progress/loop-me/SKILL.md 第 1 至 6 行）：`name: loop-me`；`description: 在当前工作区内，就我想构建的工作流的规格文档对我进行连环追问。`；`disable-model-invocation: true`；`argument-hint: "要设计的工作流；什么都不填则先去找出一个"`。
- perfect-docs（skills/in-progress/perfect-docs/SKILL.md 第 1 至 4 行）：`name: perfect-docs`；description 原文：「库文档站点的目标状态：快速开始（quick start）、Learn、Guides 与 Reference，每条事实只有一个归属地，概念按学习图顺序讲解，每个代码示例都对照源码校验，每个导出都有覆盖，严格的交叉链接，每个迁移过的 URL 都有重定向。适用场景：编写、重构或审查文档站点，决定某篇文档该放在哪里，或添加让文档与代码保持一致的检查。」没有 `disable-model-invocation` 字段。
- setup-ts-deep-modules（skills/in-progress/setup-ts-deep-modules/SKILL.md 第 1 至 5 行）：`name: setup-ts-deep-modules`；`description: 在 TypeScript 仓库里接入 dependency-cruiser，让每个包成为深模块：实现代码藏在子文件夹里，只能通过入口文件访问。由用户手动调用。`；`disable-model-invocation: true`。
- software-factory（skills/in-progress/software-factory/SKILL.md 第 1 至 5 行）：`name: software-factory`；`description: "设计软件工厂时共用的语言：它跑哪些任务、接入哪些服务。"`；`disable-model-invocation: true`。
- writing-beats（skills/in-progress/writing-beats/SKILL.md 第 1 至 5 行）：`name: writing-beats`；`description: 写作的利用（exploit）阶段：把原始素材组装成由节拍（beat）组成的行文路线，在每个节拍依赖某个术语之前先把它铺垫好。`；`disable-model-invocation: true`。
- writing-fragments（skills/in-progress/writing-fragments/SKILL.md 第 1 至 5 行）：`name: writing-fragments`；`description: "写作的探索（explore）阶段：开采原始片段，先不定结构。"`；`disable-model-invocation: true`。
- writing-shape（skills/in-progress/writing-shape/SKILL.md 第 1 至 5 行）：`name: writing-shape`；`description: "写作的利用（exploit）阶段：把原始素材逐段组织成一篇文章。"`；`disable-model-invocation: true`。

### 1.4 「在建」分类的进入与毕业规则

- 毕业去向：README.md 第 5 行说「在它们毕业进入稳定分组之前」，稳定分组就是 `engineering/` 和 `productivity/` 两个正式发布分类目录（AGENTS.md 第 3 至 4 行、第 9 行）。
- 毕业后的变化有实例可查：wizard 技能曾在 `in-progress/`，v1.2 起移入 `engineering/`，随插件发布、不需要单独安装，毕业没有改变它的行为（docs/engineering/wizard.md 第 81 至 83 行）。
- 正式发布目录的硬性要求（AGENTS.md 第 9 行）：`engineering/` 或 `productivity/` 下的每个技能必须在顶层 `README.md` 里有一条记录，并且在 `.claude-plugin/plugin.json` 的 `skills` 数组里有一个条目；`misc/`、`in-progress/`、`deprecated/` 下的技能在这两处都不得出现。实测 `.claude-plugin/plugin.json`（版本 1.3.2）的 `skills` 数组只列出 engineering 和 productivity 下的 27 个技能路径，没有任何 `./skills/in-progress/` 条目。
- 文档页规则（AGENTS.md 第 17 行）：只有 `engineering/` 和 `productivity/` 下的技能有面向人的文档页 `docs/<bucket>/<skill-name>.md`；非正式发布目录（`misc/`、`in-progress/`、`deprecated/`）下的技能没有文档页。实测 docs/ 目录里没有 in-progress 相关页面。
- README 分组规则（AGENTS.md 第 15 行）：正式发布目录的 README 和顶层 README 把条目分成「用户调用」与「模型调用」两组；非正式发布目录（`misc/`、`in-progress/`）的 README 用一个平铺列表。skills/in-progress/README.md 实际就是平铺列表。
- 评判标准（SCOPE.md 第 16 行）：`engineering/`、`productivity/`、`in-progress/` 三类按同一标准评判 issue，改动大小不影响评判。SCOPE.md 第 18 行：不再接受新技能提案，能用现有技能组合出来的行为就不新建技能。仓库里没有找到单独定义「怎样才算够格毕业」的量化标准文件，README.md 只给出毕业前的四条限制（不进插件、不进顶层 README、没有文档页面、可能不打招呼就变更或消失）。

---

## 第二部分：具体用法

### 2.1 安装与调用

- 单独安装某个在建技能（skills/in-progress/README.md 第 9 至 11 行）：

```bash
npx skills@latest add justBChen/mattpocock-skills-zh --skill=<name>
```

- 本地开发式安装：在仓库里运行 `scripts/link-skills.sh`，它把包括 in-progress 在内的技能符号链接到 `~/.claude/skills` 和 `~/.agents/skills`（AGENTS.md 第 23 行，scripts/link-skills.sh 第 16 至 24 行）。
- 本批 9 个技能里 8 个带 `disable-model-invocation: true`，只能由用户手动触发（例如在 Claude Code 里用斜杠命令调用技能名）；唯一例外是 perfect-docs，模型也能自动触发（skills/in-progress/perfect-docs/SKILL.md frontmatter 没有该字段）。（勘误：原文误写 10 个技能里 9 个带，2026-12-26 按仓库实测修正：skills/in-progress/ 下 9 个技能目录，grep 实测 8 个 SKILL.md 带该键。）
- 两个技能带 `argument-hint`（调用时提示用户可传的参数）：claude-handoff 是「下一个会话将用于做什么？」，loop-me 是「要设计的工作流；什么都不填则先去找出一个」。

### 2.2 claude-handoff 用法（skills/in-progress/claude-handoff/SKILL.md）

- 用途：把当前对话交接给一个全新的后台代理（background agent，不在前台占用当前会话、在后台运行的代理），让它立即接手。
- 动作序列：为当前对话写一份交接摘要，保存到用户操作系统的临时目录，然后启动后台代理，把摘要作为它的初始提示词注入。命令原文（SKILL.md 第 8 行）：

```bash
claude --bg --name "<descriptive name>" -- "$(cat <summary file>)"
```

- 以文件方式传入提示词的原因：避免 shell 执行摘要里的反引号或展开其中的 `$`（SKILL.md 第 8 行）。
- 后台代理在当前工作目录启动并立即返回；用户用 `claude agents` 命令管理它（SKILL.md 第 8 行）。
- 必须始终传 `-n`/`--name` 并配一个有描述性的名字，例如 `--name "Fix login bug"`；这个名字显示在任务列表、会话选择器和终端标题里（SKILL.md 第 10 行）。
- 摘要内容要求（SKILL.md 第 12 至 18 行）：包含一个「建议技能」（suggested skills）小节，写明下一个代理应当用 Skill 工具调用哪些技能；不重复其他产物（规格文档、计划、ADR、issue、提交、diff）里已有的内容，用路径或 URL 引用；删节任何敏感信息（API key、密码、个人身份信息），因为摘要会成为代理的提示词；如果用户调用时传了参数，把参数当作对下一个会话重点的描述，按它裁剪摘要。

### 2.3 ea 用法（skills/in-progress/ea/SKILL.md）

- 用途：用户的行政助理。用户把工作交给它，从不管理它的上下文；它靠委派子代理保持上下文干净，靠 wiki 留存记忆；决定权始终留在用户手里（SKILL.md 第 7 行）。
- 委派用法（SKILL.md 第 9 至 17 行）：每个任务的实际工作交给一个用全新上下文窗口启动的后台子代理（subagent，独立启动的下级代理）；主会话只留对话（向用户提问、做访谈、汇报进展）。给子代理下任务说明用「上下文指针（context pointer）」：指向 wiki 页面、调研笔记、提交、issue、文件，不重打一遍内容，再加上目标、已被排除的方案和范围。子代理汇报后先说结论和用户必须拍板的事。任务明显会反复出现时，主动提出建周期任务。
- 现成流程（SKILL.md 第 19 至 24 行）：要运行的流程放在并排安装的其他技能里，读它们的 `SKILL.md`（路径相对本技能目录）照着做。复盘用 `../retro/SKILL.md`，对子代理会话大约每五次抽一次，优先选出过问题的会话，复盘最后一步改为 EA 自己拍板跟进哪些候选项；大块工作用 `../to-spec/SKILL.md` 写规格文档、`../to-tickets/SKILL.md` 拆工单、发布到 issue 跟踪器，然后用 `../implement-spec/SKILL.md` 实施。（这三个被引用的技能都在正式目录 skills/engineering/ 下，实测存在。）
- 记忆用法（SKILL.md 第 26 至 47 行）：记忆存在一个 wiki（由互相链接的 markdown 页面组成的文件夹）里；先找用户或其他代理已在维护的共享 wiki 并遵循其约定，完全没有时才和用户商定位置。结构：`index.md` 列出每个页面（一个链接加一行摘要，按类别分组），其余每页只讲一件事，源材料绝不复制进来只引用。三个操作：收录（Ingest，学到有长期价值的东西时更新它牵动的每个页面和索引）、查询（Query，做决定或写任务说明前先读 `index.md` 和它指向的页面）、巡检（Lint，隔一段时间委派一次检查，找矛盾、孤立页面、缺失链接、被推翻的说法）。写历史不写现状：每条论断写日期，涉及代码的注明在哪个提交上成立并带仓库名，绝不裸写「目前」「现在」；有变化时新增带日期论断并把旧论断标记为已被取代，旧论断原样保留。
- 摩擦处理（SKILL.md 第 49 至 55 行）：任务遇到摩擦（绕路方案、重试、被卡住的步骤）后问一次「怎样能让它更容易」，答案是对工作环境的改动就向用户提出，同意后委派执行；回报最高的三类改动是受约束的接口（窄 API、lint 规则、编码规范）、数据来源（日志、测试数据库、可截图的浏览器）、修原因不修绕路方案。

### 2.4 loop-me 用法（skills/in-progress/loop-me/SKILL.md）

- 用途：在当前工作区运行一场有状态的 `/grilling`（连环追问）会话，唯一产出是工作流（workflow）规格文档（SKILL.md 第 8 行）。追问纪律：不停歇、一轮问题接一轮问题、每个问题附一个推荐答案。
- 循环视角（SKILL.md 第 10 至 14 行）：循环（loop）是用户生活里反复出现的模式（职业、一周、早晨、重复活动）；工作流是一个循环的规格文档落地后的产物。用这个视角找出值得写规格文档的循环，并主动提出用户自己没注意到的循环。工作流文件放在 `workflows/*.md`，是唯一权威来源。
- 词汇（SKILL.md 第 16 至 23 行，只在需要时用，绝不当核对清单，不强制任何结构）：触发器（Trigger，每次运行由什么启动：事件 event 或时间表 schedule，事件触发通常更高效）；检查点（Checkpoint，人在回路中的节点，请用户核实或决定）；右推（Push right，把检查点尽量往后推，让用户只被问一次、问得晚、问时一切已备好）；简报（Brief，检查点向用户呈现的紧凑可决策摘要，绝不是原始输出）。
- 完成定义（SKILL.md 第 25 至 27 行）：当实施代理不用问任何问题就能构建这个工作流时，规格文档才算完成；只要还剩一个问题就没有任何东西算完成。
- 工作区（SKILL.md 第 29 至 32 行）：`workflows/*.md` 每个工作流一份规格文档；`NOTES.md` 存关于用户世界、工具、信息渠道及其自有称呼的原始笔记，为空或太少时先采访用户的世界再写规格文档，模糊词一冒头就打磨成规范词记录在案。

### 2.5 perfect-docs 用法（skills/in-progress/perfect-docs/SKILL.md 及 6 个主题文件）

- 用途：给出库文档站点的目标状态，用它度量一个文档站点：每个差距都是一条发现，每次改动都应让站点向目标靠近；适用于任何语言、任何文档工具（SKILL.md 第 8 行）。适用场景（frontmatter description）：编写、重构或审查文档站点，决定某篇文档该放在哪里，或添加让文档与代码保持一致的检查。
- 使用方式：SKILL.md 是总纲；工作涉及某个区域时读对应主题文件（SKILL.md 第 45 至 54 行）：
  - `learn.md`：如何把学习图变成阅读顺序、广度与深度、问题先行的主线、旁注。
  - `guides.md`：如何选 Guide 主题，以及一篇 Guide 的形态。
  - `reference.md`：一个条目的形态，以及覆盖率检查。
  - `examples.md`：精简示例、折叠，以及示例检查。
  - `links.md`：交叉链接规则、链接检查、URL 清单与重定向。
  - `style.md`：文字风格、术语表用词，以及风格评审。
- 五个自动检查在 CI（持续集成，代码提交后自动运行的构建与检查流水线）里运行，违规就让构建失败（SKILL.md 第 56 至 64 行）：示例检查（每个代码块由项目的编译器或类型检查器对照当前源码校验）、覆盖检查（每个公开导出都有条目、每个条目都对应公开导出）、交叉链接检查、链接检查（每个内部链接和锚点都能解析）、重定向检查（每个离开 URL 清单的页面或锚点都有重定向或别名）。机器判断不了的部分（阅读顺序、开篇问题、文字本身）由 style.md 的风格评审负责（SKILL.md 第 66 行）。

### 2.6 setup-ts-deep-modules 用法（skills/in-progress/setup-ts-deep-modules/SKILL.md）

- 用途：在 TypeScript 仓库里安装 dependency-cruiser（一个检查模块依赖关系的工具）并写入规则，让每个包成为深模块（deep module，小接口后面藏着大量行为的模块）：入口点成为唯一访问路径，然后验证规则确实会报错（SKILL.md 第 9 行）。相关词汇（深模块、接口、接缝、深度）要求通过 Skill 工具调用 `codebase-design` 技能并全程使用它的术语（SKILL.md 第 11 行）。
- 强制的目录结构（SKILL.md 第 15 至 22 行，代码块原文）：

```
src/packages/
  <name>/
    index.ts        ← an entry point (public). Import this from outside.
    client.ts       ← another entry point. Packages may expose SEVERAL.
    lib/            ← implementation: hidden from outside, free to import each other.
    tests/          ← co-located tests + fixtures (a subfolder, so private).
```

  （注：这个目录结构代码块在中文版里保留了英文注释原文。）
- 七个步骤，每步带完成标志（SKILL.md 第 37 至 95 行）：
  1. 探测环境：包管理器按锁文件判断（有 `pnpm-lock.yaml` 用 pnpm，有 `yarn.lock` 用 yarn，有 `bun.lockb` 用 bun，都没有用 npm）；包根目录（存在 `src/` 就用 `src/packages`，否则用 `packages`，仓库已有明显不同约定先和用户确认）；已有 `.dependency-cruiser.*` 配置时不要覆盖，把四条规则合并进去并告知用户添加了什么。
  2. 用探测到的包管理器把 `dependency-cruiser` 安装为 devDependency（开发依赖，只在开发期用、不进生产包的依赖）。
  3. 把技能目录里的 `dependency-cruiser.config.cjs` 复制到仓库根目录，命名为 `.dependency-cruiser.cjs`，把 `PACKAGES_ROOT` 设为第 1 步探测到的包根目录；规则基于路径深度、与文件扩展名无关，其他地方不需要改动。
  4. 接入检查命令：添加 `lint:boundaries` 脚本，内容是 `depcruise <packages-root>`（或 `depcruise src`）；把它并入仓库已经会跑类型检查的总检查命令（例如 `check`、`ci` 或 `validate` 脚本）；不要改动 `tsconfig`，不要添加路径别名；没有总检查脚本就只加 `lint:boundaries` 并提醒用户加进 CI。
  5. 搭建会提交进仓库的示例包 `<packages-root>/example/`：`index.ts` 是入口点，导出的函数内部转调一个内部文件；`lib/impl.ts` 是子文件夹里的内部文件，外部无法直接访问；`tests/example.test.ts` 只 import `../index` 并对公开函数做断言。告诉用户这是起步模板，可复制可删除。
  6. 验证规则确实会报错（整个技能的完成标准）：运行 `lint:boundaries` 在干净示例上必须通过；在 `tests/example.test.ts` 里临时加一条深层 import（例如 `import { thing } from "../lib/impl"`），再运行必须以 `tests-through-entrypoints` 规则失败；撤销后再运行必须通过。第 2 步没失败说明规则没接对，必须修好再结束；运行结果显示检查了 0 个模块说明 dependency-cruiser 解析不了项目的 TypeScript 版本，用 `npx depcruise --info` 查看支持的版本范围。
  7. 把约定写进文档：在 `<packages-root>/README.md` 写目录结构、「只能通过包的入口点（根目录文件）import」、如何运行 `lint:boundaries`，明确写出不鼓励桶文件；然后在仓库的 agent 指令文件（有 `CLAUDE.md` 用它，否则用 `AGENTS.md`，都没有就新建 `AGENTS.md`）里加一行上下文指引指向它，示例原文：`Packages are deep modules: see [src/packages/README.md](./src/packages/README.md) before adding or importing one.`
- 注意事项（SKILL.md 第 97 至 103 行）：配置里的 `$1` 反向引用（dependency-cruiser 的分组匹配）是「包可以访问自己的内部、外部不行」的实现关键，不要拆成每包一条规则；公开还是私有由路径深度决定，任何子文件夹都私有，新建文件夹永远不用改配置；包是扁平的（根目录下只有一层包，包内部可嵌套任意深，包里面不能再放包）；配置文件用 `.cjs` 扩展名，这样即使 `package.json` 声明了 `"type": "module"`，配置里的 `module.exports` 也能正常工作。

### 2.7 software-factory 用法（skills/in-progress/software-factory/SKILL.md）

- 用途：提供设计「软件工厂」（software factory，一套 agent 系统，把工单、PR 和定时计划变成已合并的代码，部署在用户选定的远程基础设施上）时使用的共享语言。讨论或在白板上梳理工厂设计时只用这些术语；用户用了「避免使用」列表里的词时，要说出对应的规范术语（SKILL.md 第 7 行）。
- README.md 第 19 行注明它「配合一场 grilling（连环追问）会话一起调用」，即用户手动调用后按追问方式做设计。
- 设计流程（SKILL.md 第 48 至 98 行）：
  1. 一份设计由两半组成：服务（每个服务是一个槽位，用一个产品来填）和任务（任务的运行推动工作在服务之间流转）。
  2. 从用户的问题出发而不是从工厂出发（没人分诊的工单、等待自动评审的 PR、需要迁移的更严格自动检查、没人看的缺陷报告）；用户说出某个问题或不知道该建什么时，阅读 EXAMPLE-TASKS.md。
  3. 慢慢起步：每个触发事件都是加速器，刹车有三种（自动检查：类型检查、lint、测试这类确定性门槛；自动评审：单独一次运行，不带成见地对照代码库标准和对应工单阅读差异 diff；人工评审：合并前由人读 PR，人工评审抓到的问题沉淀为新的自动检查和更严格的自动评审）。一次只加一个自动触发事件，先限流（每十条缺陷报告处理一条、定时时钟每天一次），每个 PR 都过人工评审，赢得信任再放开，每个运行循环交给人之前最多重试几次。
  4. 填满每个槽位：一个产品可以填多个槽位，一台服务器可以承载多个服务；SKILL.md 第 68 至 75 行给出三种设计并排对比表（全在 GitHub、Linear 工单、自建工单系统），逐个槽位列出各自用什么产品。用户为某个槽位挑产品时，先读该槽位的调研文档建立整体认识，再自行调研当前可选项；四份调研文档是 TICKET-TRACKERS.md、GIT-HOSTS.md、RUNNERS.md、OBSERVABILITY-PLATFORMS.md。原则：服务买现成的，任务自己建；优先选择现成的工单系统。
  5. 逐个追问每个任务，回答五个问题：什么触发它？它做什么、读写哪些服务？它接下来触发什么？人在哪个环节重新介入？靠什么防止两次运行做同一份工作？对每个工单来源另答一问：靠什么防止它把同一张工单提交两次？
  6. 完成标准：每个槽位都填上产品名（可观测性平台可以是明确决定的空缺），且每个任务和每个工单来源对上述每个问题都有答案。

### 2.8 writing 三技能用法（关系与分工见 3.4 节）

- writing-fragments（skills/in-progress/writing-fragments/SKILL.md）：探索阶段。开展一场以产出片段为目标的连续追问，围绕用户想写的东西不停采访；对话任何一方产出片段时就追加到同一个 markdown 文件。用户没给路径就问一次并整场会话记住。从用户说的第一句话开始收集，包括最初的提示词。第一次写入时在文件顶部放一个 H1 暂定标题，除此之外什么都不加（不加元数据、目录、日期）。
- writing-beats（skills/in-progress/writing-beats/SKILL.md）：利用阶段，自选路线写法。五步循环（SKILL.md 第 14 至 19 行）：先和用户敲定读者的前置知识；从原始素材写出 2 到 3 个候选起始节拍给用户选（写入文章文件之前先展示，并预告选择会解锁哪些后续节拍）；选定后只把这一个节拍写进文章文件，写完就停；从磁盘重新读文章文件，再给出 2 到 3 个候选下一节拍；重复直到文章自然收尾。
- writing-shape（skills/in-progress/writing-shape/SKILL.md）：利用阶段，逐段成文写法。六步循环（SKILL.md 第 20 至 26 行）：完整读一遍素材堆；和用户敲定前置知识；起草 2 到 3 个候选开头（各对应不同主旨或切入角度，全部展示，用户选一个或拼混合版）；逐段生长（问「基于这个开头，读者接下来需要听到什么」，从素材堆取料，下一个内容块只能依赖已铺垫概念，每个格式选择都要有意为之、说得出理由）；边推进边追加到文章文件，不攒着一起写；重复直到用户说完成。原始素材文件对本技能只读，不许编辑。

---

## 第三部分：内部机制

### 3.1 「在建」分类与正式技能的系统差别

综合 skills/in-progress/README.md、AGENTS.md、SCOPE.md、.claude-plugin/plugin.json、scripts/link-skills.sh 的实测结果：

1. 目录组织：正式技能放在 `skills/engineering/` 和 `skills/productivity/` 两个分类目录下；在建技能全部平铺在 `skills/in-progress/` 一个目录里（实际目录枚举结果）。
2. 插件排除：`.claude-plugin/plugin.json` 的 `skills` 数组只含 engineering 和 productivity 的 27 个路径，没有任何 in-progress 路径；AGENTS.md 第 9 行明文规定 in-progress 技能不得出现在 plugin.json 和顶层 README。
3. 无文档页：AGENTS.md 第 17 行规定非正式发布目录的技能没有 `docs/<bucket>/<skill-name>.md` 文档页；实测 docs/ 下没有 in-progress 页面。
4. README 形态：in-progress 的 README 是平铺列表，正式目录 README 分「用户调用」「模型调用」两组（AGENTS.md 第 15 行）。
5. 稳定性承诺：在建技能可能不打招呼就变更或消失（skills/in-progress/README.md 第 5 行）；正式技能受 AGENTS.md 的文档同步规则约束（新增、重命名、移除或改行为都要重新同步文档页并更新路由技能 ask-matt，AGENTS.md 第 21 行）。
6. 本地链接：`scripts/link-skills.sh` 跳过 `deprecated/` 和 `misc/`，但会链接 in-progress（scripts/link-skills.sh 第 18 至 24 行注释）。
7. frontmatter 字段层面：`disable-model-invocation: true` 并不是在建技能独有的，正式技能里也有大量带这个字段的（例如 skills/engineering/ask-matt/SKILL.md、skills/productivity/grill-me/SKILL.md 都有）。真正的系统差别是上面第 2、3、4、5 条（不进插件、不进顶层 README、没有文档页、无稳定性承诺）。本批 9 个技能中 8 个是用户调用、1 个（perfect-docs）是模型调用。
8. 用户调用与模型调用在两类文件里的配套规则（AGENTS.md 第 19 行）：用户调用的技能要在 frontmatter 设 `disable-model-invocation: true`，且在 `agents/openai.yaml` 里设 `policy.allow_implicit_invocation: false`，只有人能触发；模型调用的技能模型或用户都能触发。实测本批完全符合：8 个有 `disable-model-invocation: true` 的技能，其 agents/openai.yaml 都带 `policy: allow_implicit_invocation: false`；perfect-docs 的 agents/openai.yaml（skills/in-progress/perfect-docs/agents/openai.yaml）只有 `interface.display_name: "Perfect Docs"` 和 `interface.short_description: "The target state for a docs site"`，没有 policy 段；software-factory 没有 agents/openai.yaml 文件。
9. agents/openai.yaml 的内容形态（本批 8 个文件实测）：只有两块，`interface`（`display_name` 与 `short_description`，两者保留英文原文）和可选的 `policy.allow_implicit_invocation`。这是给 OpenAI 系工具（如 Codex）读的界面与调用策略描述文件。

### 3.2 claude-handoff 机制要点

（skills/in-progress/claude-handoff/SKILL.md）交接的载体是一份摘要文件：先写摘要存到操作系统临时目录，再用 `claude --bg` 启动后台代理并把摘要文件内容作为提示词注入。用 `"$(cat <summary file>)"` 从文件读取，是为了避免 shell 直接执行摘要文本里的反引号或展开 `$` 变量。后台代理在当前工作目录启动、命令立即返回，后续用 `claude agents` 管理。摘要里带「建议技能」小节，让下一个代理知道该用 Skill 工具调什么。

### 3.3 ea 机制要点

（skills/in-progress/ea/SKILL.md）两条支柱：委派和记忆。委派解决上下文污染：实际工作全部交给全新上下文窗口的后台子代理，EA 自己的上下文只留用户对话和 wiki；任务说明用上下文指针指向材料而不复制材料。记忆解决跨会话遗忘：只存在上下文里的知识会在压缩（compaction，上下文被清理压缩）时丢失，wiki 是知识通往下个会话的通道；wiki 页每条论断带日期或提交号，只写历史不写现状，旧论断被取代时原样保留并标记。EA 还引用三个正式技能作为现成流程：`../retro/SKILL.md`、`../to-spec/SKILL.md`、`../to-tickets/SKILL.md`、`../implement-spec/SKILL.md`，路径相对本技能目录，即从 skills/in-progress/ea/ 指向 skills/engineering/ 下的对应技能（实测这四个技能目录都存在于 skills/engineering/）。

### 3.4 writing 三技能的关系与分工

- 阶段划分：writing-fragments 的 frontmatter 自述是「写作的探索（explore）阶段：开采原始片段，先不定结构」；writing-beats 和 writing-shape 的 frontmatter 都自述是「写作的利用（exploit）阶段」。writing-fragments 正文明确（SKILL.md 第 9 行）：确定结构属于利用（exploit），是另一个技能的工作，强加阶段划分、大纲或文章结构不在本技能范围内。
- 流水线关系：writing-fragments 的产出是一个 markdown 素材文件（片段之间用水平分隔线 `\n---\n` 隔开，正文不加标题不加标签，除添加顺序外不排任何顺序，见 SKILL.md 第 44 至 69 行的文件格式示例）。writing-beats 和 writing-shape 都以「一个存放原始素材的 markdown 文件」为输入（两个 SKILL.md 的 what-to-do 第一句）。writing-shape 明说输入可以是排列整齐的片段清单、一大片无结构文字或一份对话记录，格式无所谓（SKILL.md 第 9 行）。
- 利用阶段的两条并列路线：writing-beats 用节拍（beat）走自选路线，一次写一个节拍、每步给用户 2 到 3 个候选方向（README.md 第 14 行也这样描述：挑一个起始节拍，只写这个节拍，然后转向下一个节拍，直到文章自然收尾）；writing-shape 逐段直线生长，每一步为格式上的选择给出论证（README.md 第 16 行）。两者不是先后关系，是对同一份素材的两种可选加工方式。
- 共享机制一：铺垫（grounding）。writing-beats 和 writing-shape 各有一节几乎相同的「铺垫」定义：每个概念必须先铺垫（读者开读前就知道，或在前面内容里已遇到），内容才能依赖它；计的单位是概念不是词；铺垫方式有两种（前置知识、文中引入）；都要维护一份已铺垫内容清单；调节手段都是权衡哪些设成前置知识、哪些文内铺垫（writing-beats/SKILL.md 第 26 至 38 行，writing-shape/SKILL.md 第 29 至 39 行）。
- 共享机制二：素材堆当采石场。writing-beats：「从原始素材堆里取内容来填每个节拍。可以改写、拆分、重组或直接引用」（SKILL.md 第 53 至 54 行）。writing-shape：「把原始素材当采石场，不当剧本」，片段可拆可并可改写，缺料就明确点出缺口向用户要（SKILL.md 第 54 至 57 行）。
- 共享机制三：写作节奏。三者都要求每次写入前从磁盘重新读文件、保留用户改动、绝不整文件覆盖；writing-fragments 只追加（用户要求时可原位修改某个片段），writing-beats 一次只追加一个节拍，writing-shape 每敲定一个内容块就追加、重写时只原位改那一段（各自 SKILL.md 的「写作节奏」小节）。
- 结束条件差异：writing-beats 的「文章在路线走完时结束，不是在素材堆用完时结束」，多数素材堆会剩下没用上的片段，这没问题（SKILL.md 第 56 至 58 行）；writing-shape 的「何时算完成由用户决定」（SKILL.md 第 26 行）。
- writing-shape 独有的「范围之外」清单（SKILL.md 第 73 至 77 行）：不开采素材堆里没有的新片段、不编辑原始素材文件、不发布、不为特定平台排版、不添加用户没要求的 frontmatter。
- writing-fragments 独有的片段定义（SKILL.md 第 24 至 40 行）：片段是任何有可能活到最终文章里的文字，必须作者自己读得懂，不需要定义术语、不需要让没上下文的读者看懂；举例包括锋利的句子、论断加理由、小场景、半成熟想法、引用、相关观察簇、抱怨坦白妙语，以及最值得拿到的领起词（leading word，一个凝练的比喻或新造词，整篇文章可以挂在它上面；原文举了曳光弹 tracer bullets 和战争迷雾 fog of war 两个命名实例）。
- writing-shape 独有的格式讨论清单（SKILL.md 第 60 至 67 行）：五组取舍要摆到台面上和用户讨论，正文对列表、正文内对提示框（`> [!TIP]`、`> [!NOTE]`）、表格对重复结构（同样字段结构重复 3 次以上用表格）、引用对改写、代码块对行内代码。

### 3.5 perfect-docs 机制要点

（skills/in-progress/perfect-docs/SKILL.md 及主题文件）

- 词汇表（SKILL.md 第 10 至 27 行）：Learn（读者对库的第一段学习旅程）、Quick start（从安装到能跑代码的最短路径，只覆盖一种模式）、Mode（使用库的一种独立方式，例如 CLI 和库 API）、Guide（一个任务一篇，标题按开发者实际搜索的措辞起）、Reference（每个公开导出一个条目，全部手写）、Concept（读者必须在脑中持有的想法，归属地是 Learn 里的一个标题）、Learning graph（概念作节点，B 只有在 A 之后才讲得通时从 A 连边到 B，没有环）、Forward mention（在阅读顺序上早于归属地提到概念，构成学习图里的环）、Home（一条事实唯一存放的地方）、Entry（Reference 里对应一个导出的标题，锚点就是导出名）、Aside（Learn 里的可折叠块，装首次阅读可跳过的内容）、Fold（代码示例中先隐藏、手动展开才显示的行）。SKILL.md 还要求：想说「主题」或「想法」的地方说概念，想说「API 文档」的地方说条目。
- 区块所有权（SKILL.md 第 29 至 43 行的表格）：Learn 拥有「每个概念是什么、为什么存在、按什么顺序学」，向外链接到 Reference（每次提到导出时）；Guides 拥有「一个任务的步骤和选择」，概念链到 Learn、导出链到 Reference；Reference 拥有「每个导出做什么」，链回 Learn 里导出背后的概念。一条事实只住一个归属地，其他页面链接过去最多加一行说明，改一个行为只需在一处编辑，站点不可能自相矛盾。每种模式配一篇快速开始放在导航最前、Learn 之前，采用 Guide 形态。完整性要求：每种模式都有快速开始、每个概念在 Learn 有归属地、每个公开导出在 Reference 有条目；Guides 是额外内容，完整性永远不依赖它。
- learn.md 机制：动笔前先在工作笔记里画学习图（只留笔记，不提交仓库，不做自动检查）；图里不能有环，提前引用就是环，消不掉时只保留概念名加链接并记成一笔以后要还的账。章节排序四规则：相关概念放一起、先讲广度、后讲深度、解锁性概念尽早讲深。第一节点名库解决哪些问题，是整套文档唯一带推销性质的地方。每节按「问题、概念、概念落地、它解锁了什么」四步展开（是展开顺序不是固定模板）。归属位置的标题必须有稳定锚点。
- guides.md 机制：选题来自真实问题（issue、讨论区、聊天记录、搜索词），沿 API 走查想出来的题目应放进 Reference。结构四步：最终结果（一两行）、前提（链接 Learn 章节）、带代码的步骤、完整结果（完整且经过检查的示例，太长用折叠）。快速开始结构相同，但不预设任何 Learn 章节。指南不解释任何概念，全部链接。
- reference.md 机制：Reference 手写、作为站点原生页面，绝不从文档注释自动生成。条目三件套：签名（写成经过检查的代码块，签名一变构建就失败直到条目更新）、它做什么（参数、返回值、抛出的错误）、至少一条指向 Learn 概念的链接。没有对应导出的东西（配置文件、命令行参数、环境变量）也要手写条目。覆盖检查双向进行：从包入口点列出全部公开导出，没条目的失败；列出全部条目，名字不在公开导出里的失败（防止改名或删除留下过期条目）。「公开」指包暴露给用户的部分，检查只读代码的导出，从不读注释。
- examples.md 机制：每个示例只展示它解决的那个问题。不是重点的行（import、准备代码、见过的类型）做折叠不删除，含折叠在内的完整示例正是示例检查要编译的内容。检查方式二选一：就地检查（文档工具提取代码块检查）或从文件引入（代码块是仓库里一个真实已被检查或测试的文件的片段）。检查是硬要求，能运行是加分项，能按 doctest（文档测试，边展示边运行）方式跑起来更受欢迎。唯一跳过检查的是明确标记为非代码的块（shell 命令、程序输出、伪代码），标记必须写在每个块上。
- links.md 机制：交叉链接规则三条（Learn 和 Guides 里凡用行内代码提到公开导出都链接到条目，每一次提到都要链接不只是第一次；Guides 依赖的每个概念链接到 Learn 归属位置；每个条目至少链接一个 Learn 标题）。URL 清单与重定向：仓库里提交一份已发布 URL 清单（含每个页面和每个标题锚点），构建时重新生成，改名会在评审时以差异形式出现；重定向检查对比新旧清单，消失的页面建重定向，消失的锚点在新标题上设别名（服务器无法对 URL 的片段即 `#` 后面部分做重定向），没有新归属的重定向到最近的上级页面；重定向和别名永久保留。
- style.md 机制：文档用简单陈述式英语，短句，每句一个意思；术语用仓库 `GLOSSARY.md` 里的，拼写大小写完全一致，每个术语全部文档里只表达一个含义；推销内容只出现在 Learn 第一节。风格评审由一个 agent（自动执行任务的 AI 程序）对照三个目标（style.md 本身、learn.md 的问题先行结构、SKILL.md 的唯一归属规则）评审每个有改动的页面，每条发现指出行号和违反的规则，负责四类机器查不了的问题：语气含糊或一句两个意思、术语超出词汇表含义或有术语却用同义词、该链接归属地却重抄事实、跳过问题直接开讲或换个排序就能消除的提前引用。
- 中文术语在文件间存在两套译名，引用时需注意：SKILL.md 用「前向提及」（forward mention）和「归属地」（home），learn.md 用「提前引用」（forward mention）和「归属位置」（home），guides.md 与 reference.md 用「归属位置」和「条目」。两处指同一概念。

### 3.6 setup-ts-deep-modules 的 dependency-cruiser.config.cjs 是什么

（skills/in-progress/setup-ts-deep-modules/dependency-cruiser.config.cjs）

- 它是一份 dependency-cruiser 的配置文件模板，全文件英文注释。文件头注释说明：包根目录下每个包都是深模块，公开面是入口点（包根目录的文件），实现放在子文件夹里私有（约定 `lib/` 放实现、`tests/` 放测试，但任何子文件夹都私有），一个包可以暴露多个小入口点（index.ts、client.ts、server.ts），优于一个巨大的桶文件索引；「你唯一需要编辑的就是 PACKAGES_ROOT」。
- 关键常量（第 15 行、第 24 行）：`const PACKAGES_ROOT = "src/packages";` 和 `const PACKAGE_INTERNALS = `^${R}/[^/]+/[^/]+/`;`。PACKAGE_INTERNALS 这个正则匹配「包根之下再深一层」的路径，包的根目录文件不被它匹配，所以根目录文件保持可被外部 import。
- `forbidden` 数组共五条命名规则，级别都是 `error`（第 28 至 74 行）：
  1. `entrypoint-boundary-from-app`：包外代码（from 条件 `pathNot: ^${R}/`）不能 import 任何包的内部（to 条件 `path: PACKAGE_INTERNALS`）。
  2. `entrypoint-boundary-across-packages`：包内非测试文件（from 条件 `path: ^${R}/([^/]+)/` 且 `pathNot: ^${R}/[^/]+/tests/`）访问其他包内部时报错，但 `pathNot: ^${R}/$1/` 放行同包内部互访，这就是「包内自由」的实现，`$1` 是 from 正则捕获的包名。
  3. `tests-through-entrypoints`：测试文件（from 条件 `path: ^${R}/([^/]+)/tests/`）不能 import 任何包的内部，连自己包的也不行，但 `pathNot: ^${R}/$1/tests/` 放行自己 tests/ 里的测试数据。
  4. `tests-folder-is-private`：非测试代码不能 import 任何包 tests/ 里的内容。
  5. `no-circular`：禁止依赖循环（to 条件 `circular: true, viaOnly: { dependencyTypesNot: ["type-only"] }`）。
  - 对应关系说明：SKILL.md 正文说「四条规则」（入口点边界、包内自由、测试走入口点、禁止循环），配置文件里实际是五条命名规则，因为「入口点边界」拆成了 from-app 和 across-packages 两条，「包内自由」通过 across-packages 里的 `$1` 放行实现，另加了一条 tests-folder-is-private。两处数字口径不同，引用时按各自原文。
- 第 76 至 86 行有一段注释掉的分层（Layering）占位规则示例（`ui-may-not-depend-on-billing`），说明分层控制「哪些包可以依赖哪些包」，与接口隐藏（控制「怎么 import」）是两个话题，由仓库自行填写。
- `options` 段（第 88 至 95 行）：`doNotFollow: { path: "node_modules" }`（不跟进 node_modules）、`tsPreCompilationDeps: true`（分析 TypeScript 编译前的依赖）、`tsConfig: { fileName: "tsconfig.json" }`、`enhancedResolveOptions.extensions` 列出 `.ts`、`.tsx`、`.js`、`.jsx`、`.json` 五个扩展名。
- 使用方式：SKILL.md 第 3 步要求把这个文件复制到目标仓库根目录改名 `.dependency-cruiser.cjs`，只改 PACKAGES_ROOT；第 102 行解释 `.cjs` 扩展名保证在 `"type": "module"` 仓库里 `module.exports` 也能工作。

### 3.7 software-factory 术语体系与附属文件

（skills/in-progress/software-factory/SKILL.md 第 9 至 46 行）九个规范术语，每个都带「避免使用」词表：

- 任务（task）：工厂执行的一类工作，定义一次、运行多次（评审、探查、实现、棘轮）；处理对象可以是工单、PR 或整个代码库。避免用 job、workflow、action 指代任务；CI 厂商的 workflow 文件和其中的 job 是任务的接线处，不是任务本身。
- 触发事件（trigger）：启动一次运行的事件（工单系统或 Git 托管平台里的变化、编排器里的定时时钟、另一次运行）。
- 运行（run）：一个任务在一台运行器上的一次执行，从触发到结束当黑盒看待；触发后续运行有三种途径（直接触发、经编排器逻辑、经修改工单系统或 Git 托管平台）；运行永远不等人，直接结束，人之后的修改再触发新运行。避免用 session。
- 运行器（runner）：执行运行的可丢弃机器；运行结束后机器上什么都不保留，一次运行对之前运行的全部记忆只存在于工单系统、Git 托管平台和编排器里。避免用 server、host、box、compute、sandbox。
- 工单系统（ticket tracker）：存放工单的地方，也是工厂与人交互的界面（人提交工单安排工作、在评论里和 agent 对话、修改工单触发运行）。避免用 issue tracker、ticket manager、project board。
- 工单来源（ticket source）：工厂之外会在工单系统里创建工单的任何东西（反馈按钮、监控、错误跟踪系统、收件箱）。避免用 data source、trigger source、intake。
- Git 托管平台（git host）：存放分支、PR 和评审的地方。避免用 code host、forge、repo。
- 编排器（orchestrator）：接收触发事件、在运行器上启动运行、记录哪些运行在排队进行中或已结束的组件。避免用 dispatcher、scheduler、control plane。
- 可观测性平台（observability platform）：运行器把日志、追踪数据和状态发到这里，人由此看到每次运行内部发生了什么；这一项可以空缺；在有内容被写进工单系统或 Git 托管平台之前，运行永远不依据它做决定。避免用 observability、logs、monitoring、dashboard。

五个附属文件各自的作用：

1. EXAMPLE-TASKS.md：按所解决问题分组的示例任务清单，每个任务写明触发事件、一次运行做什么、接下来触发什么；「多数工厂从其中一个任务起步，再逐个串联后续任务长大」。收录的任务：探查任务（核实工单、能复现就复现、归类，从不 push 代码）、实现任务（实现到自动检查全过，开草稿 PR）、自动评审任务、返工任务（只修自动评审点名的问题，失败达上限就打等待人工标签）、拆解任务（把规格 spec 工单拆成带依赖的多张工单）、棘轮任务（每天从例外清单取一个文件修到通过更严格检查，开一个小 PR，清单清空即迁移完成）、修复任务（工厂自身运行失败时把日志提成工单并尝试以 PR 修复，永远过人工评审，自己失败时不触发任何东西以防连环触发）、架构任务（每夜扫描最近改动找重构点提工单，不触发任何东西，由人挑）、复盘任务（每十个已合并 PR 触发一次，阅读 PR、工单、评审记录和运行日志，以 PR 形式提出对工厂自身指令的修改建议）。另有两个工单来源示例：应用内反馈按钮（预打探查标签）、监控（同一问题再次发现时改为在已打开工单下评论，修复合并后问题仍在就重新打开工单）。
2. TICKET-TRACKERS.md：工单系统槽位的调研文档，开头声明「调研时间为 2026-10，不保证信息仍然准确。先用它建立整体认识，再自行调研当前可选项」。六种类型：Git 托管平台自带工单系统（GitHub Issues、GitLab Issues、Forgejo）、agent 原生的开发工单系统（Linear、Jira、Shortcut、YouTrack）、开源开发工单系统（Plane、Huly、OpenProject）、通用工作工具（Notion、Asana、ClickUp、Trello）、仓库原生工单系统（工单以 JSONL 或 Markdown 文件存在仓库里，Beads、Backlog.md，push 是唯一触发事件，外部提单能力最弱）、自建。附「进一步调研」七问（触发事件、路由、会话、身份、原生 agent、外部提单、部署方式）和「长期存在的坑」（GitHub 默认 `GITHUB_TOKEN` 做的修改不会触发新的 workflow 运行，要靠打标签或评论串联下一次运行必须用 GitHub App 令牌；有些原生 agent 只读指派时刻的工单；agent webhook 要求编排器立刻确认再启动运行；通用工作工具的批量 webhook 到达晚）。
3. GIT-HOSTS.md：Git 托管平台槽位的调研文档，同样标注调研时间 2026-10。六种类型：一体化平台（GitHub、GitLab，一个产品可同时填 Git 托管、工单系统、编排器、运行器四个槽位）、套件型（Bitbucket Cloud 配 Jira、Azure DevOps、AWS CodeCommit，工单事件从第二条事件流到达，编排器要合并两个事件源）、自托管（Forgejo、Gitea、GitLab 自管版、GitHub Enterprise Server）、评审优先与去中心化（Gerrit 补丁集加投票标签，机器人投 `Verified` 票、人投 `Code-Review` 票；Tangled 联邦）、agent 原生（Cursor Origin、GitLab next-gen SCM，截至 2026-10 整个类型还早期）、面向运行的 Git 存储（Cloudflare Artifacts、Pierre code.storage，无 PR 无评审，只填半个槽位）。附五问调研清单和坑（`GITHUB_TOKEN` 掐断串联、门槛功能往往要付费套餐、速率限制按身份计且机器人类型改变限额、套件型意味着两条事件流）。
4. RUNNERS.md：运行器槽位的调研文档，标注调研时间 2026-10。核心区分维度是「agent 循环（agent 反复接收任务、调用工具、读取结果、决定下一步的循环）归谁、机器归谁」，五种类型对照表：CI 运行器（自己的循环跑在 CI job 里，GitHub Actions、GitLab hosted runners、Actions Runner Controller，还能填编排器和可观测性平台槽位）、微虚拟机 API（microVM，一次 SDK 调用约一秒创建隔离微虚拟机，编排器每次运行创建一台结束销毁，E2B、Daytona、Modal Sandboxes、Vercel Sandbox）、捆绑 agent 平台（厂商的循环加厂商的机器，Claude Code cloud、Claude Managed Agents、Codex cloud、Copilot coding agent，承担编排器大部分职责，会话记录视图填可观测性平台）、自带工作机（bring-your-own worker，厂商的循环、用户自己的机器，工作机主动向厂商轮询认领运行）、自己的 VPS 或容器（`docker run --rm`、`ttlSecondsAfterFinished: 0` 的 Kubernetes Job、Fly Machines、Hetzner Cloud）。运行器按运行逐个选择：评审运行用便宜的 CI 运行器、实现运行用微虚拟机是正常设计。跨运行记忆保存在工单系统、Git 托管平台和编排器里，提供商的持久化功能只当缓存用。附六问调研清单、答案去哪找、最容易过时的信息。
5. OBSERVABILITY-PLATFORMS.md：可观测性平台槽位的调研文档，标注调研时间 2026-10，帮助填槽位或明确决定让它空缺。类型按「人需要看到一次运行内部的什么」划分。先列五种接入方式（hook）：执行框架自带 OTel（agent 执行框架 harness 自己导出 OpenTelemetry；Claude Code 和 Claude Agent SDK 接受 `CLAUDE_CODE_ENABLE_TELEMETRY=1` 加 `OTEL_*` 环境变量；Codex CLI 用 `config.toml` 里的 `[otel]` 配置块）、平台推送、SDK 封装、hook 插件（Claude Code 的 hook 在每次 Stop 事件读会话记录发送，Langfuse 插件）、网关（模型 base URL 指向记录日志的代理，零改动但只能看到模型调用）。OpenTelemetry 是通用传输格式，GenAI 语义约定还在定型中。四种类型：类型 1 空缺（运行器或编排器自带展示够用，多数工厂从这里起步）、类型 2 LLM 与 agent 追踪平台（每次运行呈现为模型调用和工具调用的树，Langfuse、Arize Phoenix、LangSmith、Braintrust；span 很多，预算按每次运行估算）、类型 3 通用 APM 与日志后端（已有的日志指标追踪体系加 agent 视图，Datadog、Grafana Cloud、Honeycomb、SigNoz；Agent SDK 会传递 `TRACEPARENT` 让运行嵌套在调用方追踪里）、类型 4 带请求日志的 LLM 网关（LiteLLM Proxy、Portkey；管花费上限和密钥库，日志是顺带的）。附五问调研清单。当运行需要针对平台发现的问题采取行动时，把平台做成工单来源。

### 3.8 loop-me 机制要点

（skills/in-progress/loop-me/SKILL.md）它不是一个独立追问实现，而是给通用的 `/grilling` 会话（正式技能 skills/productivity/grilling/SKILL.md，实测存在）套上特定词汇和目标：grilling 提供追问纪律，loop-me 提供循环视角（loop 与 workflow 的关系）、四个设计词汇（触发器、检查点、右推、简报）、完成定义（实施代理零提问可构建）和文件布局（`workflows/*.md` 加 `NOTES.md`）。状态是「有状态的」：跨多个会话连环追问，用当前目录作为工作区（skills/in-progress/README.md 第 13 行）。

---

## 第四部分：原始术语直白清单

以下术语全部摘自本批源文件，每条给出英文原词、中文译名（按源文件写法）和一句大白话解释，并标注出处。

| 原词 | 源文件译名 | 直白解释 | 出处 |
| --- | --- | --- | --- |
| in-progress | 进行中 | 技能仓库里的测试版分类目录，技能有意公开收集反馈，但不进插件、不进顶层 README、没有文档页 | skills/in-progress/README.md |
| Beta | Beta 阶段 | 测试版：功能可能变、可能消失，不承诺稳定 | skills/in-progress/README.md 第 5 行 |
| disable-model-invocation | （配置键名，未译） | SKILL.md frontmatter 里的开关，设为 true 时模型不能自动触发这个技能，只有用户手动能调 | skills/in-progress/claude-handoff/SKILL.md 第 5 行 |
| argument-hint | （配置键名，未译） | frontmatter 里给用户看的参数提示文字，告诉用户调用时可以传什么 | skills/in-progress/claude-handoff/SKILL.md 第 4 行 |
| policy.allow_implicit_invocation | （配置键名，未译） | agents/openai.yaml 里的策略开关，false 表示禁止隐式（模型自动）调用，与 frontmatter 的 disable-model-invocation 配套 | skills/in-progress/ea/agents/openai.yaml |
| background agent | 后台代理 | 不在前台会话里、在后台运行的代理；用 `claude --bg` 启动，`claude agents` 管理 | skills/in-progress/claude-handoff/SKILL.md 第 3、8 行 |
| suggested skills | 建议技能 | 交接摘要里的一个小节，写明下一个代理应当用 Skill 工具调用哪些技能 | skills/in-progress/claude-handoff/SKILL.md 第 12 行 |
| EA (executive assistant) | 行政助理 | ea 技能扮演的角色：接活、委派、记忆，决定权留给用户 | skills/in-progress/ea/SKILL.md 第 7 行 |
| subagent | 子代理 | 独立启动的下级代理，用全新上下文窗口干活 | skills/in-progress/ea/SKILL.md 第 7 行 |
| context pointer | 上下文指针 | 给子代理的任务说明方式：指向 wiki 页面、笔记、提交、issue、文件的路径，不复制内容 | skills/in-progress/ea/SKILL.md 第 13 行 |
| compaction | 压缩 | 上下文被清理压缩；只存在上下文里的知识会在这时丢失 | skills/in-progress/ea/SKILL.md 第 28 行 |
| wiki | wiki | 由互相链接的 markdown 页面组成的文件夹，比会话活得久，是 EA 的记忆载体 | skills/in-progress/ea/SKILL.md 第 28 行 |
| Ingest / Query / Lint | 收录 / 查询 / 巡检 | wiki 的三个维护操作：写入新知识、决策前先读、定期检查矛盾和孤页 | skills/in-progress/ea/SKILL.md 第 34 至 38 行 |
| friction | 摩擦 | 任务里的绕路方案、重试、被卡住的步骤；出现后要问一次怎样让它更容易 | skills/in-progress/ea/SKILL.md 第 51 行 |
| Retro | 复盘 | 对代理会话做的回顾流程，EA 大约每五次子代理会话抽一次 | skills/in-progress/ea/SKILL.md 第 23 行 |
| grilling | 连环追问 | 不留情面连续提问的会话方式，loop-me 建立在它之上 | skills/in-progress/loop-me/SKILL.md 第 8 行 |
| loop | 循环 | 用户生活里反复出现的模式（职业、一周、早晨、重复活动），可预测所以值得委派 | skills/in-progress/loop-me/SKILL.md 第 12 行 |
| workflow | 工作流 | 一个循环的规格文档落地后的产物；文件放 `workflows/*.md` | skills/in-progress/loop-me/SKILL.md 第 14 行 |
| Trigger | 触发器 | 每次运行由什么启动：事件（event）或时间表（schedule） | skills/in-progress/loop-me/SKILL.md 第 20 行 |
| Checkpoint | 检查点 | 人在回路中的节点，请用户核实或决定 | skills/in-progress/loop-me/SKILL.md 第 21 行 |
| Push right | 右推 | 把检查点尽量往后推，让人只被问一次、问得晚、问时一切已备好 | skills/in-progress/loop-me/SKILL.md 第 22 行 |
| Brief | 简报 | 检查点向用户呈现的紧凑可决策摘要，绝不是原始输出 | skills/in-progress/loop-me/SKILL.md 第 23 行 |
| Learn | Learn（保留英文） | 文档站三区块之一：读者对库的第一段学习旅程，按学习图顺序讲概念 | skills/in-progress/perfect-docs/SKILL.md 第 14 行 |
| Quick start | 快速开始 | 从安装到能跑代码的最短路径，只覆盖一种使用模式 | skills/in-progress/perfect-docs/SKILL.md 第 15 行 |
| Mode | 模式 | 使用库的一种独立方式，例如 CLI 和库 API | skills/in-progress/perfect-docs/SKILL.md 第 16 行 |
| Guide | 指南 | 一个任务一篇的文档，标题按开发者实际搜索的措辞起 | skills/in-progress/perfect-docs/SKILL.md 第 17 行 |
| Reference | Reference（保留英文，reference.md 里译「参考部分」） | 每个公开导出一个条目的手写文档区块 | skills/in-progress/perfect-docs/SKILL.md 第 18 行 |
| Concept | 概念 | 读者要使用库就必须在脑中持有的一个想法 | skills/in-progress/perfect-docs/SKILL.md 第 19 行 |
| Learning graph | 学习图 | 概念作节点、先后依赖作边的无环图，决定讲解顺序 | skills/in-progress/perfect-docs/SKILL.md 第 20 行 |
| Forward mention | 前向提及（learn.md 里译「提前引用」） | 在阅读顺序上早于归属地提到概念，构成学习图里的环 | skills/in-progress/perfect-docs/SKILL.md 第 21 行 |
| Home | 归属地（learn.md、guides.md 里译「归属位置」） | 一条事实唯一存放的地方，其他所有地方链接到它 | skills/in-progress/perfect-docs/SKILL.md 第 22 行 |
| Entry | 条目 | Reference 里对应一个导出的标题，锚点就是导出名 | skills/in-progress/perfect-docs/SKILL.md 第 23 行 |
| Aside | 旁注 | Learn 里默认收起的可折叠块，装首次阅读可跳过的深入内容 | skills/in-progress/perfect-docs/SKILL.md 第 24 行 |
| Fold | 折叠 | 代码示例里先隐藏、读者手动展开才显示的行 | skills/in-progress/perfect-docs/SKILL.md 第 25 行 |
| doctest | 文档测试 | 边展示边运行的示例检查方式，能这样跑的示例更受欢迎 | skills/in-progress/perfect-docs/examples.md 第 18 行 |
| CI | 持续集成 | 代码提交后自动运行构建与检查的流水线，五个自动检查都跑在这里 | skills/in-progress/perfect-docs/SKILL.md 第 58 行 |
| deep module | 深模块 | 小接口后面藏着大量行为的模块 | skills/in-progress/setup-ts-deep-modules/SKILL.md 第 9 行 |
| entry point | 入口点 | 包根目录下的文件，是包的公开面，外部只能 import 它们 | skills/in-progress/setup-ts-deep-modules/SKILL.md 第 9 行 |
| barrel file | 桶文件 | 把整棵子树重新导出的巨大 index 文件，本技能不鼓励 | skills/in-progress/setup-ts-deep-modules/SKILL.md 第 33 行 |
| dependency-cruiser | （工具名，未译） | 检查模块依赖关系的工具，配置文件里用 forbidden 规则把违规 import 报成 error | skills/in-progress/setup-ts-deep-modules/SKILL.md 第 9 行 |
| devDependency | 开发依赖 | 只在开发期使用、不进生产包的依赖 | skills/in-progress/setup-ts-deep-modules/SKILL.md 第 49 行 |
| PACKAGES_ROOT | （配置常量名，未译） | 配置文件里唯一需要编辑的常量，指定包根目录 | skills/in-progress/setup-ts-deep-modules/dependency-cruiser.config.cjs 第 15 行 |
| $1 反向引用 | $1 反向引用 | dependency-cruiser 的分组匹配：from 正则捕获包名，to 条件用它放行同包访问 | skills/in-progress/setup-ts-deep-modules/SKILL.md 第 99 行 |
| lint:boundaries | （脚本名，未译） | 本技能添加的检查脚本，内容是 `depcruise <packages-root>` | skills/in-progress/setup-ts-deep-modules/SKILL.md 第 61 行 |
| software factory | 软件工厂 | 一套 agent 系统：把工单、PR 和定时计划变成已合并的代码 | skills/in-progress/software-factory/SKILL.md 第 7 行 |
| task | 任务 | 工厂执行的一类工作，定义一次、运行多次 | skills/in-progress/software-factory/SKILL.md 第 11 行 |
| trigger | 触发事件 | 启动一次运行的事件 | skills/in-progress/software-factory/SKILL.md 第 15 行 |
| run | 运行 | 一个任务在一台运行器上的一次执行，永远不等人 | skills/in-progress/software-factory/SKILL.md 第 18 行 |
| runner | 运行器 | 执行运行的可丢弃机器，运行结束什么都不保留 | skills/in-progress/software-factory/SKILL.md 第 22 行 |
| ticket tracker | 工单系统 | 存放工单的地方，也是工厂与人交互的界面 | skills/in-progress/software-factory/SKILL.md 第 28 行 |
| ticket source | 工单来源 | 工厂之外会在工单系统里创建工单的东西（反馈按钮、监控等） | skills/in-progress/software-factory/SKILL.md 第 32 行 |
| git host | Git 托管平台 | 存放分支、PR 和评审的地方 | skills/in-progress/software-factory/SKILL.md 第 36 行 |
| orchestrator | 编排器 | 接收触发事件、在运行器上启动运行、记录运行状态的组件 | skills/in-progress/software-factory/SKILL.md 第 40 行 |
| observability platform | 可观测性平台 | 运行器发送日志、追踪数据和状态的地方，这个槽位可以空缺 | skills/in-progress/software-factory/SKILL.md 第 44 行 |
| ratchet（棘轮任务） | 棘轮 | 每天从例外清单取一个文件修到通过更严格检查的任务，清单只会缩短不会变长 | skills/in-progress/software-factory/EXAMPLE-TASKS.md 第 46 至 51 行 |
| spec | 规格 | 描述一项工作的文档，拆解任务把它拆成多张带依赖的工单 | skills/in-progress/software-factory/EXAMPLE-TASKS.md 第 36 行 |
| diff | 差异 | 代码改动的对比内容，自动评审阅读的对象 | skills/in-progress/software-factory/SKILL.md 第 59 行 |
| webhook | （未译，GIT-HOSTS.md 里注「事件回调」） | 事件发生时向外发送的 HTTP 通知，编排器靠它接收触发事件 | skills/in-progress/software-factory/GIT-HOSTS.md 第 9 行 |
| microVM | 微虚拟机 | 一次 SDK 调用约一秒创建的隔离小虚拟机，厂商称沙箱 | skills/in-progress/software-factory/RUNNERS.md 第 31 行 |
| agent 循环 | agent 循环 | agent 反复接收任务、调用工具、读取结果、决定下一步的循环 | skills/in-progress/software-factory/RUNNERS.md 第 5 行 |
| harness | 执行框架 | 承载 agent 循环的程序 | skills/in-progress/software-factory/OBSERVABILITY-PLATFORMS.md 第 11 行 |
| OpenTelemetry / OTLP | （标准名，未译） | 通用的追踪数据传输格式，执行框架自带 OTel 和平台推送都能落到支持 OTLP 的后端 | skills/in-progress/software-factory/OBSERVABILITY-PLATFORMS.md 第 17 行 |
| span | span（注：追踪数据里的一个时间区段） | 每次模型调用和每次工具调用在追踪数据里成为一个 span | skills/in-progress/software-factory/OBSERVABILITY-PLATFORMS.md 第 5 行 |
| APM | （缩写，未译） | 通用应用性能监控体系：覆盖所有服务的日志、指标、分布式追踪 | skills/in-progress/software-factory/OBSERVABILITY-PLATFORMS.md 第 41 行 |
| GITHUB_TOKEN | （变量名，未译） | GitHub Actions 内置令牌；用它做的修改不会触发新的 workflow 运行，串联要改用 GitHub App 令牌 | skills/in-progress/software-factory/TICKET-TRACKERS.md 第 82 行 |
| MCP server | 模型上下文协议服务 | agent 通过它编辑仓库里的工单文件 | skills/in-progress/software-factory/TICKET-TRACKERS.md 第 53 行 |
| explore | 探索 | 写作第一阶段：扩大可写范围、开采原始片段、不定结构 | skills/in-progress/writing-fragments/SKILL.md 第 3、9 行 |
| exploit | 利用 | 写作第二阶段：探索已结束、素材堆已固定，选结构并开采内容填满 | skills/in-progress/writing-beats/SKILL.md 第 3、9 行 |
| fragment | 片段 | 任何有可能活到最终文章里的文字，作者自己读得懂即可 | skills/in-progress/writing-fragments/SKILL.md 第 25 行 |
| leading word | 领起词 | 一个凝练的比喻或新造词，整篇文章可以挂在它上面 | skills/in-progress/writing-fragments/SKILL.md 第 36 行 |
| tracer bullets | 曳光弹 | 领起词的原文举例之一：用一个词命名一整套模式 | skills/in-progress/writing-fragments/SKILL.md 第 36 行 |
| fog of war | 战争迷雾 | 领起词的原文举例之二 | skills/in-progress/writing-fragments/SKILL.md 第 36 行 |
| beat | 节拍 | 行文路线上的一个动作：设场景、落实观点、提问题、插题外话或转角度，只做一件事然后停下 | skills/in-progress/writing-beats/SKILL.md 第 42 行 |
| grounded / grounding | 已铺垫 / 铺垫 | 概念在读者开读前已知，或已被前面内容建立；未铺垫的概念不能被依赖 | skills/in-progress/writing-beats/SKILL.md 第 27 行 |
| 前置知识 | 前置知识 | 第一个节拍之前由读者自带、开头就固定下来的已铺垫概念 | skills/in-progress/writing-beats/SKILL.md 第 31 行 |

---

## 可直接进教程的素材汇总

1. 安装命令（skills/in-progress/README.md 第 10 行）：`npx skills@latest add justBChen/mattpocock-skills-zh --skill=<name>`。
2. 本地符号链接安装（AGENTS.md 第 23 行）：运行 `scripts/link-skills.sh`，in-progress 技能也会被链接进 `~/.claude/skills` 和 `~/.agents/skills`。
3. claude-handoff 核心命令（skills/in-progress/claude-handoff/SKILL.md 第 8 行）：`claude --bg --name "<descriptive name>" -- "$(cat <summary file>)"`；管理命令 `claude agents`。
4. setup-ts-deep-modules 核心命令（SKILL.md 第 61、87 行）：`depcruise <packages-root>`（做成 `lint:boundaries` 脚本）、`npx depcruise --info`（查支持的 TypeScript 版本范围）；配置文件复制后改名 `.dependency-cruiser.cjs`。
5. 「在建与正式的差别」教学点：同一个 frontmatter 字段体系（name、description、disable-model-invocation、argument-hint），差别不在字段而在发布面（plugin.json、顶层 README、docs 页面三处排除，AGENTS.md 第 9、17 行），以及 wizard 的毕业实例（docs/engineering/wizard.md 第 81 至 83 行）。
6. 写作流水线教学点：writing-fragments（探索，产出片段文件）与 writing-beats、writing-shape（利用，两条并列路线）共享 grounding 机制和「写前重读磁盘、只追加不覆盖」的写作节奏。
7. software-factory 教学点：九术语各带「避免使用」词表的规范化命名做法，以及「服务买现成、任务自己建」「慢慢起步、先刹车后加速」两条设计原则（SKILL.md 第 55 至 84 行）。
8. perfect-docs 教学点：「一条事实只住一个归属地」的所有权表格（SKILL.md 第 33 至 37 行）和五个 CI 自动检查（SKILL.md 第 60 至 64 行）。
