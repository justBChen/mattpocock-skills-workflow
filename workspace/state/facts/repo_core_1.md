# repo_core_1 事实笔记：仓库顶层核心文件（AGENTS/README/GLOSSARY/SCOPE/CONTRIBUTING/CHANGELOG/package.json、.agents 全部、.claude-plugin 两个清单）

分析对象仓库根目录：`workspace/output/mattpocock-skills-zh`（下文所有相对路径都以它为根）。
本笔记只记录在源码文件里实际读到的内容，每条都注明出处。

## 一、模块定位与入口

### 1.1 仓库定位（README.md）

- README.md 的标题是「给认真做工程的人的技能集」。开头有一段出处说明：本仓库是上游英文仓库 mattpocock/skills（MIT 协议）的简体中文迁移版，中文版仓库为 justBChen/mattpocock-skills-zh，「下文所有安装命令里的仓库标识都已改为中文版仓库地址」（出处：`README.md` 第 15 行）。
- 自我定位原话：「这是我每天用来做真正工程工作的代理技能（agent skills），不是凭感觉让 AI 随手生成代码用的。」（出处：`README.md`）
- 与框架式方法的区别：README.md 点名 GSD、BMAD、Spec-Kit 这类框架「试图靠接管流程来帮忙。但这样做的同时，它们拿走了你的控制权」。这套技能的设计目标是「小、容易改、能组合。它们能配合任何模型使用」。（出处：`README.md`）
- README.md 的「为什么会有这些技能」一节给出四个失败模式和对应修复（教程入门层可直接引用，出处均为 `README.md`）：
  1. 代理没做出我想要的东西：修复办法是拷问会话（grilling session，让代理就你要构建的东西逐条向你详细提问），用 `/grill-me`（非编码场景）或 `/grill-with-docs`（编码场景，附带更多功能）。
  2. 代理太啰嗦：修复办法是一套共享语言（ubiquitous language，团队和代码共用同一套领域词汇），内置在 `/grill-with-docs` 里，同时把难以解释的决定写进 ADR（架构决策记录）。附带好处：变量函数文件命名一致、代理在代码库里找路更容易、思考消耗的 token 更少。
  3. 代码跑不起来：修复办法是常规反馈回路（静态类型、浏览器访问、自动化测试），核心是红绿重构循环，对应 `/tdd` 技能；调试对应 `/diagnosing-bugs` 技能。
  4. 做出了一团大泥球：修复办法是真正关心代码设计，`/to-spec` 在生成规格文档之前先追问要动哪些模块，`/improve-codebase-architecture` 扫描代码库找出可以做深的地方，建议每隔几天运行一次，「它的职责是排查和报告，不是替你抢救」。

### 1.2 目录布局与各层作用（AGENTS.md，配合目录实际内容核实）

`skills/` 下按分类目录存放技能，五个分类的作用（出处：`AGENTS.md` 第 1 至 7 行）：

| 分类目录 | 作用（AGENTS.md 原话大意） | 是否正式发布 |
| --- | --- | --- |
| `skills/engineering/` | 日常编码工作 | 是 |
| `skills/productivity/` | 日常的非编码流程工具 | 是 |
| `skills/misc/` | 保留但很少使用，不对外发布 | 否 |
| `skills/in-progress/` | 测试版：有意公开以收集反馈，但不随插件发布 | 否 |
| `skills/deprecated/` | 已不再使用 | 否 |

各层关系（出处：`AGENTS.md`）：

- 「正式发布」的两个分类目录（`engineering/`、`productivity/`）下的每个技能，必须同时出现在两处：顶层 `README.md` 的一条记录，以及 `.claude-plugin/plugin.json` 的 `skills` 数组的一个条目。`misc/`、`in-progress/`、`deprecated/` 下的技能在这两处都不得出现。（`AGENTS.md` 第 9 行）
- 每个分类目录自带一个 `README.md`，列出该目录全部技能并各配一行说明；正式发布目录的 README 和顶层 README 把条目分成「用户调用」与「模型调用」两组，非正式发布目录（`misc/`、`in-progress/`）用一个平铺列表。（`AGENTS.md` 第 15 行）
- `docs/` 层：正式发布技能各有一个面向人的文档页，位于 `docs/<bucket>/<skill-name>.md`，docs 目录树与 `skills/` 下两个正式发布分类目录一一对应。发布后的 URL 一律是 `https://aihero.dev/skills-<skill-name>`，与所属分类无关。非正式发布目录的技能没有文档页；唯一例外是正式发布后被整个移除的技能，页面保留并标记为已归档。（`AGENTS.md` 第 17 行，`.agents/writing-docs.md` 第 3、7 行）
- `.claude-plugin/` 层：`marketplace.json` 是本仓库自带的插件市场清单，`plugin.json` 是插件本体清单。除 Claude Code 之外的每个代理工具都从这个市场清单安装以获得自动更新，Claude Code 使用官方市场 `claude-plugins-official`。改动任一清单文件之后，运行 `claude plugin validate . --strict` 校验。（`AGENTS.md` 第 11 行）
- `.agents/` 层：存放给在本仓库干活的代理看的写作与维护规范，共 5 个文件：`install-block.md`（标准安装块）、`invocation.md`（调用方式规则）、`writing-docs.md`（文档页写作规范）、`adr/0001-explicit-setup-pointer-only-for-hard-dependencies.md`、`adr/0002-ship-as-a-claude-code-plugin.md`（两份架构决策记录）。
- `.out-of-scope/` 层：每个文件记录一个被拒绝的概念和拒绝原因，提 issue 之前先读它们。（`SCOPE.md` 第 22 行）。`SCOPE.md` 列出 8 个文件；目录实际存在 11 个文件，多出的 3 个是 `doc-landing-flow.md`、`grilling-question-metadata.md`、`lazy-load-writing-for-agents.md`（用目录列举核实，`SCOPE.md` 未列出这三个）。
- `scripts/` 层：实际存在 4 个脚本（目录列举核实）：`link-skills.sh`、`list-skills.sh`、`sync-plugin-version.mjs`、`check-frontmatter.mjs`。其中 `link-skills.sh` 的作用写在 `AGENTS.md` 第 23 行：把除 `deprecated/` 和 `misc/` 之外的每个技能重新链接进本地宿主环境（harness，指加载技能的 AI 工具本地目录）的技能目录（`~/.claude/skills`、`~/.agents/skills`），每个条目都是指向本仓库的符号链接，所以 `git pull` 之后已安装的技能自动保持最新；新增、移除或重命名技能后要重新运行。另外两个 `.mjs` 脚本的作用见本笔记 3.9 节（出处：`package.json` 和脚本文件头部注释）。
- 根目录 `AGENTS.md` 本身：按 `CHANGELOG.md` 1.2.0 节的记载，「增加 `AGENTS.md` 作为 `CLAUDE.md` 的符号链接，让 Codex 读到同一份仓库说明」，即它是给代理读的仓库总规则文件。

### 1.3 顶层入口文件一句话职责

| 文件 | 职责 | 出处 |
| --- | --- | --- |
| `README.md` | 对外入口：出处说明、五条安装路线、设置步骤、四个失败模式、全部 27 个正式技能的分组列表 | `README.md` 全文 |
| `AGENTS.md` | 给代理的仓库总规则：分类目录制度、README 与 plugin.json 双登记、安装命令单一来源、文档页制度、调用方式制度、禁破折号、子代理全新上下文 | `AGENTS.md` 全文 |
| `GLOSSARY.md` | 本仓库自己的领域词汇表（Issue tracker、Issue、Decision ticket、Triage role 四个术语加关系加已解决的歧义） | `GLOSSARY.md` 全文 |
| `SCOPE.md` | issue 收录标准与已拒绝概念清单 | `SCOPE.md` 全文 |
| `CONTRIBUTING.md` | 每类请求去哪里提、AI 写 issue 的规矩 | `CONTRIBUTING.md` 全文 |
| `CHANGELOG.md` | 由 changesets 生成的版本变更记录，现有 1.0.0 至 1.3.2 共 9 个版本小节 | `CHANGELOG.md` 全文 |
| `package.json` | 版本号权威来源（1.3.2）、四个 npm scripts、devDependencies | `package.json` 全文 |

### 1.4 正式技能全集（README.md 参考一节，与 plugin.json 对账一致）

`README.md` 「参考」一节先给出划分维度：「**用户调用**的技能只有你亲手输入命令才能触发（例如 `/grill-me`），职责是编排调度。**模型调用**的技能既可以由你调用，代理也可以在任务匹配时自动使用；可复用的严谨做法沉淀在这类技能里。用户调用的技能可以调用模型调用的技能，但绝不能调用另一个用户调用的技能。」

- 工程类用户调用 11 个：ask-matt（路由技能，覆盖全部用户可用技能）、grill-with-docs、triage、improve-codebase-architecture、setup-matt-pocock-skills、to-spec、to-tickets、implement、implement-spec、wayfinder、retro。
- 工程类模型调用 9 个：prototype、diagnosing-bugs、research、tdd、domain-modeling、codebase-design、code-review、pr、wizard。
- 效率类用户调用 5 个：grill-me、handoff、teach、to-questionnaire、wait-what。
- 效率类模型调用 2 个：grilling（是 grill-me、grill-with-docs、triage、wayfinder、improve-codebase-architecture 背后可复用的访谈基础组件）、writing-for-agents。

合计 27 个，与 `.claude-plugin/plugin.json` 的 `skills` 数组条目数（20 个 engineering 加 7 个 productivity）一致，也与 `.agents/install-block.md` 第 76 行「完整的正式发布技能集（27 个技能，2026-10-07 验证）」和 `ADR 0002` 2026-10-07 更新里「Copilot CLI 读取同样的清单文件，报告 Installed 27 skills」相互印证。

`AGENTS.md` 第 21 行还规定：`ask-matt` 是路由技能，每当新增、重命名、移除某个用户可用技能或改变它在流程中的位置时，都要重读并更新 `ask-matt` 的 `SKILL.md`，「一张漏掉新技能、或仍指向旧技能的路由地图就是在说假话」。

## 二、具体用法

### 2.1 README.md 的五条安装路线（中文版命令，原样摘录）

总前提（`README.md` 「安装（30 秒完成）」一节原话）：「插件方式会自己更新。skills.sh 则是把可编辑的文件复制进你的项目，由你手动更新。每个代理工具只选一种方式，因为两种都装会让每个技能装出两份。」

路线 1，Claude Code（`README.md`）：

```bash
claude plugin marketplace add justBChen/mattpocock-skills-zh
claude plugin install mattpocock-skills@mattpocock
```

说明文字：「从本中文版仓库自带的插件市场清单安装，默认自动更新。」

路线 2，Codex（`README.md`）：

```bash
codex plugin marketplace add justBChen/mattpocock-skills-zh
codex plugin add mattpocock-skills@mattpocock
```

说明文字：「启动时自动更新。」

路线 3，GitHub Copilot（CLI 和 VS Code）（`README.md`）：

```bash
copilot plugin marketplace add justBChen/mattpocock-skills-zh
copilot plugin install mattpocock-skills@mattpocock
```

「然后一次性把下面的内容加进 `~/.copilot/settings.json`」：

```json
{
  "extraKnownMarketplaces": {
    "mattpocock": { "source": { "source": "github", "repo": "justBChen/mattpocock-skills-zh" }, "autoUpdate": true }
  }
}
```

「在 VS Code 里运行 **Chat: Install Plugin From Source**，输入 `https://github.com/justBChen/mattpocock-skills-zh`。它每天自动更新。」

路线 4，Gemini CLI（手动更新）（`README.md`）：

```bash
gemini skills install https://github.com/justBChen/mattpocock-skills-zh.git --path skills/engineering
gemini skills install https://github.com/justBChen/mattpocock-skills-zh.git --path skills/productivity
```

「更新时重新运行这两条命令。」

路线 5，其他任何代理工具或需要可编辑文件（skills.sh，手动更新）（`README.md`）：

```bash
npx skills@latest add justBChen/mattpocock-skills-zh -a <agent>  # cursor, opencode, devin, windsurf, amp, pi; omit -a to choose
```

「安装器询问要装哪些技能时，记得包含 `setup-matt-pocock-skills`。更新时运行 `npx skills@latest update`；要拿到新增的技能，重新运行 `add`。」固定到某个提交时点的写法：

```bash
npx skills@1.10.1 add https://github.com/justBChen/mattpocock-skills-zh/tree/<full-sha>/skills/engineering/domain-modeling --copy
```

「`skills-lock.json` 会记录它来自哪个提交。」

### 2.2 安装后的设置步骤（README.md）

`README.md` 第 110 至 118 行，步骤 2「运行 `/setup-matt-pocock-skills`」：在你的代理工具里，每个仓库运行一次。它会：

- 询问你想用哪个问题跟踪器（GitHub、GitLab、本地文件，或你描述的其他任何方式）
- 询问你分诊（triage，指给问题单分类定级）工单时打哪些标签（`/triage` 技能会用到标签）
- 询问你想把创建出来的文档保存到哪里

步骤 3：「完成，可以直接开始用了。」

### 2.3 `.agents/install-block.md`：canonical-block 是什么、在哪里被复用

- canonical-block（标准块）是 `install-block.md` 里用 `<canonical-block name="...">` 标签包起来的一段安装说明，每条路线一个，共 6 个，name 分别是：`claude-code`、`codex`、`copilot`、`gemini`、`other-agents`、`skills-sh-one-skill`。
- 复用规则（`install-block.md` 第 3 行）：「一套安装说明，一种措辞。`README.md`、`.changeset/*` 和 `docs/` 下的每个页面都必须原样使用**本文件**的内容，不得另写一套。要改先改这里，再同步到各处。」`AGENTS.md` 第 11 行同样规定「安装命令一律从 `.agents/install-block.md` 原样复制」。
- 但同文件第 103 行又规定：「`docs/` 下的页面不使用这个安装块，因为 ai-hero 站点会在页面正文上方渲染安装组件」；单独提到某一个技能的地方用单技能安装格式（即 `skills-sh-one-skill` 块）。`.agents/writing-docs.md` 第 19 行与之一致：「页面不写任何安装命令」，安装措辞是站点的事。
- `install-block.md` 里的 canonical-block 保留的是上游英文仓库标识 `mattpocock/skills`，未随中文迁移改写；而中文版 `README.md` 的命令已全部改为 `justBChen/mattpocock-skills-zh`（`README.md` 出处说明自述）。两处的 Claude Code 路线也不一致：canonical-block 写的是 `claude plugin install mattpocock-skills@claude-plugins-official`（从官方市场装，不需要先加市场），中文版 README 写的是先 `marketplace add justBChen/mattpocock-skills-zh` 再 `install mattpocock-skills@mattpocock`（从中文版仓库自带市场装）。教程写作时需要说明这个差异。
- `install-block.md` 的 canonical-block 原文（上游标识，供对照）：
  - claude-code 块：`claude plugin install mattpocock-skills@claude-plugins-official`，「默认自动更新」。
  - codex 块：`codex plugin marketplace add mattpocock/skills` 加 `codex plugin add mattpocock-skills@mattpocock`，「启动时自动更新」。
  - copilot 块：`copilot plugin marketplace add mattpocock/skills` 加 `copilot plugin install mattpocock-skills@mattpocock`，外加 `~/.copilot/settings.json` 的 `extraKnownMarketplaces` 配置（repo 为 `mattpocock/skills`）和 VS Code 的 Chat: Install Plugin From Source 方式（输入 `https://github.com/mattpocock/skills`）。
  - gemini 块：两条 `gemini skills install https://github.com/mattpocock/skills.git --path skills/engineering`（另一条为 `skills/productivity`），「更新时重新运行这两条命令」。
  - other-agents 块：`npx skills@latest add mattpocock/skills -a <agent>`，注释列出 cursor、opencode、devin、windsurf、amp、pi，「omit -a to choose」。
  - skills-sh-one-skill 块（单技能安装格式）：

```bash
npx skills@latest add mattpocock/skills --skill=<name>
```

```bash
npx skills@latest update <name>
```

- 「托管安装优先」规则（`install-block.md` 第 7 行）：把能自动更新的安装方式放在最前；只有当某个代理工具没有这类安装方式时才退回 skills.sh 并标注「手动更新」；只有当用户不用运行任何命令就能获得更新时才可以称托管路线；永远不承诺「即时」更新。
- 各工具自动更新能力表（`install-block.md` 第 11 至 18 行，原表照录）：

| 代理工具 | 路线 | 自动更新？ |
| ------------- | -------------------------------- | ---------------------------------------------------------------- |
| Claude Code   | `@claude-plugins-official`       | 会，默认开启 |
| Codex         | `@mattpocock` 市场               | 会，启动时更新，默认开启 |
| Copilot CLI   | `@mattpocock` 市场               | 会，需一次性设置 `autoUpdate: true` |
| VS Code       | Chat: Install Plugin From Source | 会，每天更新，默认开启 |
| Gemini CLI    | `gemini skills install`（复制文件） | 不会。Gemini 扩展需要扁平的 `skills/<name>/` 目录布局 |
| 其他所有工具 | skills.sh                        | 不会。运行 `npx skills update`，新技能要重新运行 `add` |

  表下注明信息来源（2026-10-08）：Codex `core-plugins/src/manager.rs`、Copilot cli-config-dir-reference 文档、VS Code `pluginAutoUpdate.ts`、Gemini `skillLoader.ts`。「还没有人用 Auggie、Droid、Qwen、Goose 对本仓库做过实测，所以在有人实测之前，它们继续走 skills.sh。」
- 其他前提条件与告诫（`install-block.md`）：
  - Copilot 要用市场方式安装，「不要用 `copilot plugin install mattpocock/skills`。Copilot 已废弃从仓库直接安装的方式，而且直接安装无法自动更新。`extraKnownMarketplaces` 条目遵循官方文档的格式，但还没有人实际运行过。」（第 51 行）
  - Gemini「不读取 `.claude-plugin`，而且 `--path` 一次只接受一个分类目录」（第 76 行）。
  - skills.sh 路线：「优先用 skills.sh，而不是各代理工具自己的仓库安装器（例如 `amp skill add` 或 `pi install git:…`），因为那些安装器会把 `misc/` 和 `in-progress/` 也一起装进来。`npx skills update` 会跳过 `add` 之后上游新增的技能，所以这个安装块告诉用户要重新运行 `add`。」（第 91 行）「`skills@latest` 是所有地方统一使用的固定写法。」（第 117 行）
  - 两种路线互斥（第 121 行）：「插件是托管的只读技能包，你订阅使用。skills.sh 写出的文件归你所有、由你编辑。两种方式同时安装会让每个技能装出两份：所以永远告诉用户只选一种。」

### 2.4 维护与开发命令

- 校验插件清单：`claude plugin validate . --strict`，在改动 `.claude-plugin/marketplace.json` 或 `plugin.json` 之后运行（`AGENTS.md` 第 11 行）。
- 本地链接技能：`scripts/link-skills.sh`，作用与重跑时机见 1.2 节（`AGENTS.md` 第 23 行）。
- npm scripts 四条，见 3.9 节（`package.json`）。

## 三、内部机制

### 3.1 `.claude-plugin/plugin.json` 逐字段含义（插件本体清单）

实际内容（版本 1.3.2）：

- `name`：`"mattpocock-skills"`，插件名。安装命令 `mattpocock-skills@mattpocock` 里 @ 前面的部分就是它。
- `version`：`"1.3.2"`，插件版本。`ADR 0002` 「该决定确立的不变式」一节写明：「`.claude-plugin/plugin.json` 的 `version` 跟随 `package.json` 的版本：发版时两个版本号一起提升。Claude 用插件的 `version` 决定已安装用户何时看到更新。」`.agents/install-block.md` 第 9 行也写明：托管路线「只在 `plugin.json` 里的 `version` 变化时才重新安装」。
- `description`：中文插件描述（连环追问、spec 与 ticket 流程、TDD、代码评审、领域建模等）。
- `author`：`name` 为 Matt Pocock，`url` 为 `https://www.aihero.dev`。
- `homepage`：`https://www.aihero.dev/s/skills-newsletter`（邮件列表订阅页）。
- `repository`：`https://github.com/mattpocock/skills`。注意：中文版没有改这个字段，仍指向上游英文仓库（实际内容核实）。
- `license`：`MIT`。
- `keywords`：engineering、skills、tdd、code-review、grilling、domain-modeling、productivity。
- `skills`：显式技能目录路径的数组，共 27 条（20 条 `./skills/engineering/...` 加 7 条 `./skills/productivity/...`）。`ADR 0002` 写明这个字段的设计原因：「Claude Code：`.claude-plugin/plugin.json` 的 `skills` 字段接受**显式技能目录路径的数组**。我们逐个列出正式发布的技能，毫无歧义地排除其余全部」。

### 3.2 `.claude-plugin/marketplace.json` 逐字段含义（仓库自带的市场清单）

实际内容（版本 1.3.2）：

- `name`：`"mattpocock"`，市场名。安装命令 `mattpocock-skills@mattpocock` 里 @ 后面的部分就是它。
- `owner`：`name` 为 Matt Pocock，`url` 为 `https://www.aihero.dev`。
- `description`：中文市场描述。
- `plugins`：数组，只有一个条目，即本仓库自己：
  - `name`：`"mattpocock-skills"`。
  - `source`：`"./"`，插件来源指向仓库根目录本身。`ADR 0002` 的说法是「加上 `.claude-plugin/marketplace.json`，让仓库自身成为一个单插件市场」。
  - `version`：`"1.3.2"`。
  - `description`、`category`（`"engineering"`）、`keywords`。
- 顶层没有 `version` 字段；`ADR 0002` 2026-10-08 更新里「`marketplace.json` 没有 `version` 字段，所以不存在跑偏的可能」指的是顶层。条目级的 `plugins[0].version` 由 `scripts/sync-plugin-version.mjs` 与 `package.json` 同步（脚本头部注释写明：「Copies package.json's version into .claude-plugin/plugin.json and into the plugin's entry in .claude-plugin/marketplace.json」）。
- 这个清单什么时候被用：`AGENTS.md` 第 11 行，「除 Claude Code 之外的每个代理工具都从这个清单安装以获得自动更新，而 Claude Code 使用 `claude-plugins-official`」。`ADR 0002` 2026-08-05 更新进一步说明：官方市场条目「直接读取 `.claude-plugin/plugin.json`，所以它不依赖 `.claude-plugin/marketplace.json`。该文件仅保留作直接从仓库安装的后备方案（未发布的提交，或分支仓库）」。

### 3.3 版本同步与发布链条

把三份文件的记载串起来（出处各自注明）：

1. `package.json` 的 `version` 是权威来源（当前 1.3.2）。
2. Release 工作流运行 `npm run version`（`.agents/install-block.md` 第 9 行），该命令先跑 `changeset version`（消耗 `.changeset/` 里的变更记录、提升 `package.json` 版本、生成 `CHANGELOG.md` 条目），再跑 `node scripts/sync-plugin-version.mjs` 把版本号复制进 `.claude-plugin/plugin.json` 的 `version` 和 `.claude-plugin/marketplace.json` 的 `plugins[0].version`（`package.json` scripts 字段与 `scripts/sync-plugin-version.mjs` 头部注释）。
3. 「所以 chore: version skills 这个 PR 合并后用户就能拿到新版本」（`.agents/install-block.md` 第 9 行）。
4. 托管路线只在 `plugin.json` 的 `version` 变化时才给已安装用户重装（`.agents/install-block.md` 第 9 行；`ADR 0002` 不变式一节）。
5. 对 Claude Code 官方市场还有一个额外延迟因素：市场条目的 `source` 里 sha 是固定住的，「新版本要等这个固定值移动才到达已安装用户，而不是我们打标签的那一刻」（`ADR 0002` 2026-08-05 更新）。

### 3.4 技能触发与调用机制（`.agents/invocation.md`）

- 每个 `SKILL.md` 就是一个技能，区分它们的唯一维度是调用方式，即谁能触发它。
- 用户调用（user-invoked）：只有人输入它的名字才能触发。两处配置同时设：frontmatter（文件头部用 `---` 包围的 YAML 配置区）里设 `disable-model-invocation: true`（Claude Code 侧），`agents/openai.yaml` 里设 `policy.allow_implicit_invocation: false`（Codex 侧）。它的 `description` 是给人看的：一行摘要，供浏览斜杠命令的人阅读，去掉触发词列表。
- 模型调用（model-invoked）：模型或用户都能触发，这是默认情况（frontmatter 不写 `disable-model-invocation`，openai.yaml 不写 `policy` 块）。它的 `description` 是给模型看的，保留丰富的触发措辞（「Use when the user wants…, mentions…, asks for…」这类内容），自动调用靠它触发。这就是技能被模型「发现」的机制：宿主环境把技能的 description 提供给模型，模型据此判断任务是否匹配。判断一个技能是否应保持模型调用的标准是：「模型自主使用它能不能产生价值？」（可复用是把技能拆出来的理由，不是判断标准。）
- 隔离不变式：「每个宿主环境都用自己的机制把用户调用的技能排除在模型的可达范围之外，因此除了人谁也触发不了它：其他技能也不能。用户调用的技能可以调用模型调用的技能，但永远不能触达另一个用户调用的技能。」
- 双宿主同步：每个技能在 `SKILL.md` 旁边带一个 `agents/openai.yaml`，存放 Codex 的界面元数据（`interface.display_name`、`interface.short_description`）和上述 `policy` 配置。「两边要保持同步：一个技能在两个宿主环境里要么都是用户调用，要么都不是。」
- 技能之间的依赖表达规则（「技能之间的依赖」一节）：
  - 用明确的指令「调用 Skill 工具」并指名技能，写法是 `Call the Skill tool with "grilling"`；不用 `../other-skill/FILE.md` 这类跨目录深层引用，也不写裸的 `/skill` 式提法留给模型自行解释。理由：「点名工具才能让它真的被调用：多数宿主环境把技能调用暴露为模型可调用的一个工具，明确写出这一点，命中率高于在正文里丢一个 `/name` 并指望它被当成命令。」去掉开头的斜杠也让措辞不绑定某一家宿主环境的触发语法。
  - 共享的参考文档放在拥有它的技能内部，其他技能通过调用 Skill 工具获取，不跨目录链接。
  - 这条约定只针对指令性内容；只为人列出技能名供挑选的路由正文（`ask-matt`、分类目录的 README）保留 `/skill` 式名称，只当作标签用。
  - Skill 工具一次调用只接受一个技能，需要两个技能就写两次调用，例如 `Call the Skill tool twice, for "grilling" and "domain-modeling"`。
  - 整套约定只在被指名的技能是模型调用时成立。前置条件是用户调用技能时（例如 `setup-matt-pocock-skills`），要写成让人去执行的指令（"tell the user to run `/setup-matt-pocock-skills`"），绝不写成 Skill 工具调用。
- 被动与主动的领域工作：只是读 `GLOSSARY.md` 获取词汇属于一行文字指引，不算使用 `domain-modeling` 技能；只有主动的构建与打磨工作（质疑术语、用边界场景做压力测试、写 ADR、就地更新 `GLOSSARY.md`）才算。

### 3.5 文档写作规范（`.agents/writing-docs.md`，对 docs 层的要求）

- 适用范围与定位：只有 `engineering/` 和 `productivity/` 的正式发布技能有文档页；「文档页不是技能本身，也不是 `SKILL.md` 的副本」。存在理由：这些技能大多是用户调用的，「代理永远不会替你自动触发它们，所以*你自己*就是那个必须记住它们存在、记住何时该用的索引。这份记忆就是**认知负担**。文档页的职责就是减轻它」。全部文档页合起来构成一套分布式的路由，每个页面是其中一个节点。
- 同步时机：正式发布的技能被新增、重命名或改变行为时，创建或重新同步文档页；重命名时文件跟着改名（发布 URL 跟随技能名）；在两个正式分类之间移动时文件跟着移动；从非正式目录移入时获得文档页，反向移动时失去；正式发布后被整个移除的技能，页面保留为已归档页面，「正文保持原样，开头加一段引用块声明（`> **Archived.** ...`），写明它在哪个版本被移除、有没有替代技能，让已发布的 URL 一直可以访问」。
- 硬性格式规则：
  - 所有链接都用绝对地址，绝不用仓库相对路径（页面发布在 aihero.dev 上，相对链接发布后失效）；指向另一个技能用 `https://aihero.dev/skills-<name>`，指向仓库内文件用完整的 github.com 地址。
  - 页面不写 H1 标题，发布后用 URL 短名（slug）作标题。
  - 页面不写任何安装命令：ai-hero 的页面模板会自己在正文上方渲染安装组件（一个复制按钮、单技能命令、整套技能命令和更新说明）；标准措辞存放在 `install-block.md`。
- 页面结构（page-template，小节顺序必须保持）：
  - 固定骨架三节：`## What it does`、`## When to reach for it`、`## Where it fits`，每个页面都有。
  - `## What it does`：一到两段大白话，先一句职责，然后写出定义性约束（让这个技能的行为区别于直觉默认做法的那一条事实），平铺直叙，绝不加 "The defining constraint:" 这类标签式前缀。
  - `## When to reach for it`：两个节拍都必须有。调用方式（用户调用写法："You invoke this by typing `/<name>`, and the agent won't reach for it on its own."；模型调用写法："Type `/<name>`, or the agent reaches for it automatically when a task fits."）；触发边界（索引条目式一句话 "reach for this when …"，容易和相邻技能混淆时补 "for <X> instead, use [<sibling>](https://aihero.dev/skills-<sibling>)"）。
  - `## Prerequisites`：可选，只有技能必须先具备条件才写（它要写入的工作区、事先要完成的设置、仓库特有的工具）；无状态技能整节删掉。
  - 自由发挥的中间小节：一到三个，用技能自己的词汇写，标题自选；唯一不可协商的一条是呈现技能的引导词（leading word，指代表技能核心思想的关键词）或定义性想法。
  - `## Common questions`：读者真正会问的问题，每个问题加粗，答案写在下面几行，不用子标题。动笔前先搜集真实问题，三个来源：个人 wiki（`~/repos/matt/personal-wiki`，不存在时跳过；引用提问者原话不引用 wiki 转述）、本仓库 issue（`gh issue list --repo mattpocock/skills --search "<skill-name>" --state all`）、`CHANGELOG.md`。「数量要对得起证据」，冷门技能一两个甚至没有；按频率排序，最尖锐的放最前；没有值得回答的问题时省略这个标题。
  - `## It's working if`：几条列表项，写明技能正常干活时读者会看到什么；达标线是「读者不用打开 `SKILL.md` 就能核对，信号出现在他自己的工作成果里，或眼前的执行记录里」；特征含糊时省略。
  - `## Where it fits`：必有。三个要素：角色（流程链中的一步、只运行一次的设置、周期性维护、随时可取的独立技能，四选一点名）、邻居（最重要的一两个相邻技能各带一句原因）、总地图（指向 ask-matt，「让这个页面只当一个节点，永远不用自己重画全局关系图」）。
- 写作约定：解释为什么，不解释过程，绝不复述 `SKILL.md` 的步骤；绝不点名作者（"Matt says" 之类全部删掉，引用用户可以，保持匿名）；使用技能自己的引导词（seam、deep module、tracer bullet）；AI Coding Dictionary（`https://www.aihero.dev/ai-coding-dictionary`）里有对应词条时就用它的词，并在第一次出现处链接到 `https://www.aihero.dev/ai-coding-dictionary/<slug>`（slug 是术语转小写、非字母数字字符换成连字符），之后不再加链接；分支写成表格或列表，绝不写成段落；页面自身保持低负担。
- 完成标准共 14 条清单（文件末尾「完成标准」一节），包括：页面存在于 `docs/<bucket>/<name>.md`、不带出处归属链接、不自己写安装命令、What it does 写出定义性约束、不点名作者、When to reach for it 写明调用方式和触发边界、Where it fits 点名角色并链接 ask-matt、中间小节呈现引导词、词典术语按词典拼写且仅第一次出现加链接、每个多路分支是表格或列表、真实问题搜集做过且数量相称、It's working if 每条不用打开 SKILL.md 就能核对、各小节按模板顺序、所有链接是绝对地址且能打开。

### 3.6 ADR 0001：只给硬依赖加显式的 `/setup-matt-pocock-skills` 指引

出处：`.agents/adr/0001-explicit-setup-pointer-only-for-hard-dependencies.md`。

- 背景：工程类技能依赖 `/setup-matt-pocock-skills` 生成的每个仓库自己的配置（问题跟踪器、分诊标签词汇、领域文档布局）。有的技能没配置就无法正常工作，有的只是效果打折。
- 决定：把技能分成硬依赖和软依赖两类。
  - 硬依赖（`to-tickets`、`to-spec`、`triage`）：包含一句显式说明 "… should have been provided to you; run `/setup-matt-pocock-skills` if not."。「缺少映射关系时，输出是错的，不只是模糊。」
  - 软依赖（`diagnose`、`tdd`、`improve-codebase-architecture`；注意 ADR 原文写的是 `diagnose`，而 `CHANGELOG.md` 1.0.0 节记载该技能已改名为 `diagnosing-bugs`）：只用含糊的措辞提到「项目的领域词汇表」和「你要改动区域里的 ADR」。「这些文档不存在时，技能照常工作；输出只是没那么精炼。」
- 理由：「这个区分让软依赖技能保持低 token 消耗，也避免把 setup 指引照搬进它并不起作用的地方。」

### 3.7 ADR 0002：以原生 Claude Code 插件发布技能集；推迟原生 Codex 插件

出处：`.agents/adr/0002-ship-as-a-claude-code-plugin.md`。

- 背景：技能一直可以通过 skills.sh 安装（把可编辑的技能文件复制进用户项目，支持 Claude Code、Codex 以及其他遵循 Agent-Skills 标准的宿主环境）；反复出现的请求是开箱即用的分发方式：「把整套技能当作只读、始终最新的包来订阅，而不是自己持有一份可改的副本」。
- 核心约束（分类目录布局与单路径选择的冲突）：正式发布的技能横跨 `engineering/` 和 `productivity/` 两个分类目录，插件必须只暴露它们。
  - Claude Code 的 `.claude-plugin/plugin.json` 的 `skills` 字段接受显式技能目录路径的数组，可以逐个列出并排除其余全部；已端到端验证（`claude plugin validate . --strict` 通过，先 `marketplace add` 再 `install` 能解析出全部正式发布技能）。
  - Codex 的 `.codex-plugin/plugin.json` 的 `skills` 字段当时只接受单个路径字符串（传数组会被拒绝，报 `missing or invalid plugin.json`），在该路径下递归发现 `SKILL.md`。两条绕过路径都被否决：指向 `./skills/` 会把 `deprecated/`、`in-progress/`、`personal/`、`misc/` 也一起发布；建精选扁平目录放符号链接撑不过安装过程，「Codex 把插件目录树复制进自己的缓存时会**丢弃符号链接**，装出来的技能是空的」。
- 决定：立即发布 Claude Code 插件（作为 v1.2 最重要的交付物）；保留 skills.sh 作为通用安装器（Codex 用户不失去安装路径）；推迟原生 Codex 插件，直到在「重构 `skills/` 只留正式发布技能」和「提交生成的扁平副本」之间做出选择，或等 Codex 支持 `skills` 数组、包含清单、安装时保留符号链接。
- 确立的不变式：每个正式发布的技能在 `plugin.json` 的 `skills` 数组里都有一个条目；`plugin.json` 的 `version` 跟随 `package.json` 的版本。
- 三段后续更新：
  - 2026-08-05：`mattpocock-skills` 被 Claude Code 官方市场（配置名 `claude-plugins-official`，来源仓库 `anthropics/claude-plugins-official`）收录，每个 Claude Code 安装默认带有这个市场；`claude plugins install mattpocock-skills` 成为写入文档的安装路线，不需要先 `marketplace add`。官方市场条目直接读仓库 git 地址里的 `.claude-plugin/plugin.json`，`marketplace.json` 仅保留作直接从仓库安装的后备方案。市场条目的 `source` 里 sha 固定，新版本要等固定值移动才到达用户。会话内的 `/plugin install mattpocock-skills` 没有实测（`/plugin` 在无头 `claude -p` 会话里不可用）。
  - 2026-10-07：Codex 约束不再成立。Codex main 分支接受 `skills` 字段的字符串数组，并且在没有 `.codex-plugin/` 时回退读取 `.claude-plugin/`（依据 Codex 源码 `codex-rs/core-plugins/src/manifest.rs`）。Codex 仍然会丢弃符号链接。在 Codex 0.161.0 上从 `@mattpocock` 市场安装会加载正式发布的模型调用技能，`misc/` 和 `in-progress/` 里的一个都不装；Copilot CLI 读取同样的清单文件，报告 "Installed 27 skills"。
  - 2026-10-08：托管安装优先。`@mattpocock` 成为 Codex、Copilot、VS Code 上的首选路线（代价是 Copilot 需要一次性启用配置）；Claude Code 继续用 `claude-plugins-official`（默认自动更新且不需要 `marketplace add`）。版本不变式适用于每条托管路线，由 `npm run version` 运行 `scripts/sync-plugin-version.mjs` 维护。

### 3.8 SCOPE.md 收录标准与 CONTRIBUTING.md 贡献流程

`SCOPE.md`：

- 定位：「本仓库是我每天使用的技能集合。它是精心筛选过的：欢迎提想法，但每个想法都按下面的标准评判。issue 只用于跟踪对技能的修改。疑问和讨论请去 GitHub Discussions。」
- 一个想法或反馈 issue 只有同时满足两条才会保持开放：
  1. 观察到的失败：描述真实会话里出过的具体问题（你运行了什么、技能做了什么、你期望什么）；假想式的改进（「如果能……就更好了」）不满足。
  2. 符合理念：不与 `.out-of-scope/` 里的任何文件或过去的拒绝决定相抵触，也不是配置选项、不是针对特定宿主环境的分支、不是迁就某一个人工作流的小改动；这些东西应该放进你自己的 `CLAUDE.md` / `AGENTS.md`，或者放进一个分支仓库（skills.sh 给你的就是可编辑的副本）。
- 「改动大小不影响评判：一个词的修复和一次重写面对同样的标准。表情回应和 +1 评论不算数。」
- 按分类目录：`engineering/`、`productivity/`、`in-progress/` 按标准评判；`misc/` 已冻结、不维护，所有 issue 一律关闭（见 `.out-of-scope/frozen-misc-skills.md`）；新技能不再接受提案和贡献，「如果这个行为能用现有技能组合出来，就不新建技能」（见 `.out-of-scope/new-skills.md`）。
- 已决定的事项：`.out-of-scope/` 下每个文件记录一个被拒绝的概念和拒绝原因，列出 8 个：frozen-misc-skills、harness-name-collisions、mainstream-issue-trackers-only、native-question-tool、new-skills、question-limits、setup-skill-verify-mode、subagent-recursion。
- 无法明确判断的 issue：追问一轮并打 `needs-info` 标签；提交者 14 天内不回复就关闭；被拒绝的 issue 以 "not planned" 状态关闭。
- 分诊相关：`AGENTS.md` 「代理技能」一节写明「判断 issue 时以 `SCOPE.md` 为准」，「标准角色名保持原样不译。见 `docs/agents/triage-labels.md`」。

`CONTRIBUTING.md`：

- 总规则：每个 issue 都按 `SCOPE.md` 里的标准评判。
- 请求分流表（原表照录）：某个技能的 bug 提 Bug issue；对现有技能的修改提想法或反馈 issue；疑问或「我该怎么……」去讨论区问答分类；新技能的点子或想捐赠技能去讨论区想法分类；对其他宿主环境或问题跟踪器的支持，先读 `.out-of-scope/` 再去讨论区想法分类。（表内链接都指向上游 mattpocock/skills 仓库的 issue 模板和讨论区。）
- 「拉取请求只对协作者开放，所以请改为在 issue 里描述你的修法。」
- 用 AI 写的 issue 的规矩（issue 用你的名义发布，由你负责）：一个 issue 只讲一个问题；短（一屏放不下就删减）；复现步骤放最前；不要粘贴规格文档（不要贴完整提案、计划或重写好的 `SKILL.md`，怎么修由维护者设计）；不要提你自己项目的 issue（代理把你自己项目的规格或工单提到这里说明它找错了仓库，请在你自己的项目里运行 `/setup-matt-pocock-skills`）。

### 3.9 package.json 的 scripts 字段各命令的作用

`package.json` 其他关键字段：`name` 为 mattpocock-skills，`version` 为 1.3.2，`private: true`（不作为 npm 包发布），`license` 为 MIT，`repository.url` 指向上游 mattpocock/skills，devDependencies 有 `@changesets/changelog-github`、`@changesets/cli`、`yaml` 三项，`packageManager` 为 npm@10.9.4。

scripts 四条：

- `changeset`：运行 `changeset` 命令（来自 devDependencies 里的 `@changesets/cli`），为一次改动创建变更记录文件，存放在 `.changeset/` 目录（`.agents/install-block.md` 第 3 行提到 `.changeset/*` 是安装措辞的复用位置之一）。
- `version`：`changeset version && node scripts/sync-plugin-version.mjs`。前半步消耗变更记录、提升 `package.json` 版本号并生成 `CHANGELOG.md` 条目；后半步把新版本号复制进 `.claude-plugin/plugin.json` 的 `version` 和 `.claude-plugin/marketplace.json` 的 `plugins[0].version`（`scripts/sync-plugin-version.mjs` 头部注释原文："Copies package.json's version into .claude-plugin/plugin.json and into the plugin's entry in .claude-plugin/marketplace.json. Runs as part of `npm run version`, immediately after `changeset version`."）。Release 工作流运行的就是这条（`.agents/install-block.md` 第 9 行）。
- `check-plugin-version`：`node scripts/sync-plugin-version.mjs --check`。检查模式：不改任何文件，任一版本号与 `package.json` 不一致就以退出码 1 结束（脚本头部注释："With --check it changes nothing and exits 1 if any version differs."）。
- `check-frontmatter`：`node scripts/check-frontmatter.mjs`。递归找出 `skills/` 下所有 `SKILL.md`，用 `yaml` 解析器（脚本注释说明这正是 skills 安装器用的解析器）以严格模式解析每个文件的 frontmatter；报三类错：没有 frontmatter 块、YAML 解析出错、`name` 或 `description` 缺失或不是非空字符串（`scripts/check-frontmatter.mjs` 源码）。它防的事故在 `CHANGELOG.md` 1.3.0 节有记载：未加引号的「冒号加空格」让 frontmatter 成为无效 YAML，导致 skills.sh 在发现阶段跳过全部六个技能。

### 3.10 AGENTS.md 的其余全仓硬规则

- 禁破折号：「本仓库的全部书面文字（`SKILL.md` 文件、文档、`README.md`、`CHANGELOG.md`、ADR、变更集、代码注释）都禁止使用破折号。凡是想写破折号的句子，改用逗号、冒号、句号、括号或连词重写，按句子实际需要选择；绝不做机械的字符替换。」（`AGENTS.md` 第 25 行；`CHANGELOG.md` 1.3.0 节记载了这次全仓清除）
- 子代理规则：「每个派发子代理（subagent，由技能派生出来独立干活的代理）的技能都写明：要用全新的上下文窗口启动子代理。有些宿主环境（比如 Codex）默认分叉父对话，而分叉会继承父对话的上下文，这正是子代理本来要摆脱的东西。」（`AGENTS.md` 第 27 行；`CHANGELOG.md` 1.3.2 节记载了给 8 个技能补写这条）
- 顶层 README 的技能条目必须把技能名链接到对应的 `SKILL.md`（`AGENTS.md` 第 13 行）。

### 3.11 GLOSSARY.md 全部术语条目（教程附录可直接引用）

出处：`GLOSSARY.md`。文件开头一句定位：「一组由 Claude Code 加载的代理技能（agent skills，即斜杠命令和行为约定）。技能按分类目录存放，由 `/setup-matt-pocock-skills` 生成的每个仓库自己的配置来使用。」

「语言」一节四个术语：

1. **Issue tracker**（问题跟踪器）：托管一个仓库全部 issue（问题单）的工具：GitHub Issues、Linear、本地的 `.scratch/` markdown 约定，或其他类似工具。`to-tickets`、`to-spec`、`triage` 等技能通过它读写。避免使用：backlog manager、backlog backend、issue host。
2. **Issue**（问题单）：Issue tracker 里一条被跟踪的工作单元：一个 bug、一项任务、一份规格文档，或 `to-tickets` 切出的一个分片。避免使用：ticket（只在引用把工单叫作 ticket 的外部系统时可用，或用于指 Decision ticket）。
3. **Decision ticket**（决策工单）：`wayfinder` 的工作单元：`wayfinder:map` 下的一个子 Issue，装着一个问题，解决它的结果是一个决策，而不是一段要执行的开发工作。正是 decision（决策）这个限定词把它和实施工单区分开；`wayfinder` 先引入这个术语，之后就用 "ticket"。
4. **Triage role**（分诊角色）：分诊（triage，指给问题单分类定级）时打在 Issue 上的标准状态机标签（例如 `needs-triage`、`ready-for-afk`）。每个角色通过 `docs/agents/triage-labels.md` 映射到 Issue tracker 里真实的标签字符串。

「关系」一节三条：一个 Issue tracker 装着许多 Issue；一个 Issue 同一时间只带一个 Triage role；一个 Decision ticket 就是一个 Issue（`wayfinder:map` 的子 issue）。

「已标记的歧义」一节两条："backlog" 以前既指托管 issue 的工具又指工具里的工作总量，已解决：工具统一叫 Issue tracker，"backlog" 不再作为领域术语使用；"backlog backend" 与 "backlog manager" 已合并为 Issue tracker。

### 3.12 CHANGELOG.md 版本演进脉络（概括）

`CHANGELOG.md` 由 changesets 生成，现有 9 个版本小节，从新到旧：1.3.2、1.3.1、1.3.0、1.2.3、1.2.2、1.2.0、1.1.0、1.0.1、1.0.0（没有 1.2.1 小节）。

- 1.0.0（Major）：搭起当前体系骨架。新增 `ask-matt` 路由技能；新增共享设计类技能 `codebase-design` 和 `domain-modeling`，并把 `improve-codebase-architecture`、`tdd`、`grill-with-docs` 改接到它们上面；移除 `caveman` 和 `zoom-out`；`diagnose` 改名 `diagnosing-bugs`；`writing-great-skills` 取代 `write-a-skill`；`grilling` 公开为模型调用技能；新增 `resolving-merge-conflicts`；把技能分类从 Commands / Skills 改名为 User-invoked / Model-invoked（用户调用与模型调用）并新增 `docs/invocation.md` 定义这个划分。
- 1.0.1（Patch）：`teach` 技能改为优先复用 `./assets/` 里的组件。
- 1.1.0（Minor）：`ask-matt` 路由补全五个缺失技能；`review` 改名 `code-review` 并从 `in-progress/` 升入 `engineering/`，Standards 轴获得 Fowler 坏味道基线（约 12 个高信号条目内联进 `SKILL.md`）；`grilling` 加确认关卡、把事实与决策分开；新增 `research` 技能；规划类技能统一：`to-prd` 改名 `to-spec`，`to-plan` 与 `to-issues` 合并为 `to-tickets`；`decision-mapping` 改名 `wayfinder` 并升入 `engineering/`（引入决策工单、前沿、战争迷雾、HITL/AFK 工单分类、`task` 第四种工单类型、原生阻塞关联）；`tdd` 重塑为纯参考型技能（引入 seam 引导词，删掉重构阶段）；`triage` 扩展为能分诊外部拉取请求。
- 1.2.0（Minor）：双宿主环境支持：每个 `SKILL.md` 旁边加 `agents/openai.yaml`（Codex 界面元数据与 policy），`AGENTS.md` 作为 `CLAUDE.md` 的符号链接加入；技能集以原生 Claude Code 插件发布并列入官方市场（`claude plugins install mattpocock-skills`，不需要先加市场）；`to-questionnaire`、`wizard` 从 `in-progress/` 升级为正式技能；`prototype` 围绕「单个可分享的 HTML 文件」和「原型是一手来源」重塑（原型保存在一次性分支 `prototype/<name>` 上）；新增 `wait-what`；`writing-great-skills` 改名 `writing-for-agents`（破坏性变更，旧名无别名）并改为模型调用；`improve-codebase-architecture` 加 YAGNI 范围过滤（读最近约 20 条提交信息，把探索偏向活跃开发路径）；从仓库移除六个技能（`ubiquitous-language`、`design-an-interface`、`qa`、`request-refactor-plan`、`edit-article`、`obsidian-vault`），`personal/` 分类随之移除，`skills/deprecated/` 保留为空目录。
- 1.2.2（Patch）：让 `writing-for-agents` 在 Codex 里重新变为模型可调用（删掉 openai.yaml 里的 `policy.allow_implicit_invocation: false`），并从 README 的用户调用组移回模型调用组。
- 1.2.3（Patch）：`diagnosing-bugs` 加机密信息脱敏（Redact 小节，写出 `<REDACTED>`）；从三个技能的子代理派发指令中去掉 Claude Code 专有的工具名和代理类型名，让步骤在 Codex 等宿主环境也能照做；`wizard` 模板移除时间预估。
- 1.3.0（Minor）：`implement-spec`、`pr`、`retro` 升级为 Engineering 正式技能；移除 `resolving-merge-conflicts`（文档页保留为已归档）；破坏性变更：全部领域文档约定从 `CONTEXT.md`/`CONTEXT-MAP.md` 改名为 `GLOSSARY.md`/`GLOSSARY-MAP.md`（涉及 11 个技能），旧文件要用 `git mv` 改名。Patch 部分：全仓书面文字删除破折号；跨技能调用统一为明确的「调用 Skill 工具」指令（取代裸 `/skill` 提法，涉及 10 个技能）；随后修复六处违反不变式的调用（技能不能通过 Skill 工具触达用户调用的技能，前置条件改写为让代理转告用户去运行）；给六个技能的 frontmatter `description` 加引号（修复无效 YAML 导致 skills.sh 跳过安装）；`grilling` 轮次之间加水平分隔线；`wait-what` 支持顺 `GLOSSARY-MAP.md` 索引找到正确的词汇表。
- 1.3.1（Patch）：`ask-matt` 删除过时的移交说明（`diagnosing-bugs` 不再移交 `improve-codebase-architecture`），改为修复后引导 `/retro`、复盘发现缺接缝时引导 `/improve-codebase-architecture`。
- 1.3.2（Patch，当前版本）：一批修复，主要条目：`ask-matt` 先读技能的 `SKILL.md` 再介绍用途；`code-review` 搜索仓库规范文件、两个子代理都在前台运行、问题跟踪器按跟踪器文档解析不再硬编码路径；`diagnosing-bugs` 第 5 阶段要求先用 `diff` 对比强制引入的改动与原始副本；`setup-matt-pocock-skills` 的 GitHub 模板禁止把 issue 提到 `mattpocock/skills` 仓库、会创建缺失的分诊标签、先配置 git 远程仓库再生成跟踪器文档、主动提出用 `git mv` 完成 CONTEXT 到 GLOSSARY 的改名；`grilling` 保证回答 "yes" 就是接受推荐答案；`handoff` 明确写出操作系统临时目录位置（`$TMPDIR`、`/tmp`、Windows 的 `%TEMP%`）；`implement` 改为通过 Skill 工具调用 `tdd` 和 `code-review`；`to-tickets` 把每张工单设为源头 issue 的子 issue；`wayfinder` 不再打 `ready-for-agent` 标签等四项修复；`wizard` 模板两批修复；八个派发子代理的技能都写明用全新上下文窗口启动子代理；`teach` 测验答案位置随机化、教学工作区写在运行目录；`tdd` 给每个提议的接缝附一行说明。

## 四、原始术语直白清单

| 术语（原文） | 直白解释 | 出处 |
| --- | --- | --- |
| agent skills（代理技能） | 由 Claude Code 等 AI 工具加载的斜杠命令和行为约定，每个技能是一个带 frontmatter 的 `SKILL.md` 文件 | `GLOSSARY.md`、`README.md` |
| agent（代理） | 加载并运行技能的 AI 工具，例如 Claude Code、Codex、Copilot | `AGENTS.md` 第 11 行 |
| harness（宿主环境） | 运行技能的 AI 工具（与 agent 相近，强调它是技能运行的承载环境） | `AGENTS.md` 第 23 行、`SCOPE.md` 第 10 行 |
| subagent（子代理） | 由技能派生出来独立干活的代理 | `AGENTS.md` 第 27 行 |
| ADR（架构决策记录） | 记录一个难以解释的决定及其理由的文档，本仓库的放在 `.agents/adr/` | `AGENTS.md` 第 11 行、`README.md` |
| frontmatter | 文件头部用 `---` 包围的 YAML 配置区，`SKILL.md` 用它声明 name、description 等 | `.agents/invocation.md` 第 5 行 |
| disable-model-invocation | frontmatter 里的配置键，设为 true 时 Claude Code 禁止模型自动触发该技能 | `.agents/invocation.md`、`AGENTS.md` 第 19 行 |
| policy.allow_implicit_invocation | `agents/openai.yaml` 里的配置键，设为 false 时 Codex 禁止隐式（模型自动）调用该技能 | `.agents/invocation.md` 第 5、10 行 |
| canonical-block（标准块） | `install-block.md` 里用 `<canonical-block name="...">` 标签包住的权威安装说明片段，别处必须原样复制 | `.agents/install-block.md` |
| user-invoked（用户调用） | 只有人输入技能名字才能触发的技能，职责是编排调度 | `.agents/invocation.md`、`README.md` |
| model-invoked（模型调用） | 模型或用户都能触发的技能，description 里保留触发措辞供模型自动匹配 | `.agents/invocation.md`、`README.md` |
| Skill 工具 | 多数宿主环境暴露给模型的一个工具，技能正文用 `Call the Skill tool with "名字"` 明确调用另一个技能 | `.agents/invocation.md` 第 16 行 |
| triage（分诊） | 给问题单分类定级 | `README.md` 第 115 行、`GLOSSARY.md` |
| Issue tracker（问题跟踪器） | 托管一个仓库全部 issue 的工具：GitHub Issues、Linear、本地 `.scratch/` markdown 约定等 | `GLOSSARY.md` |
| Issue（问题单） | Issue tracker 里一条被跟踪的工作单元 | `GLOSSARY.md` |
| Decision ticket（决策工单） | `wayfinder` 的工作单元，装着一个问题，解决结果是一个决策而不是一段开发工作 | `GLOSSARY.md` |
| Triage role（分诊角色） | 分诊时打在 Issue 上的标准状态机标签，例如 `needs-triage`、`ready-for-afk` | `GLOSSARY.md` |
| grilling session（拷问会话） | 让代理就你要构建的东西逐条向你详细提问的会话 | `README.md` 第 132 行 |
| ubiquitous language（通用语言） | 开发者和代理共用的一套领域词汇，出自 Eric Evans 的 Domain-Driven-Design | `README.md` 第 143 行 |
| spec（规格文档） | 把当前对话归纳成的需求规格文档，由 `/to-spec` 产出并发布到问题跟踪器 | `README.md` 第 235 行 |
| tracer-bullet（曳光弹工单） | 贯通全流程的小工单，`/to-tickets` 把计划拆成一组这样的工单 | `README.md` 第 236 行 |
| seam（接缝） | 约定好可以插入测试的位置 | `README.md` 第 237 行、`.agents/writing-docs.md` |
| frontier（就绪前沿） | 依赖已满足、可以开工的那批工单 | `README.md` 第 238 行 |
| deep module（深模块） | 用一个小接口提供大量功能的模块，出自 John Ousterhout 的 A Philosophy Of Software Design | `README.md` 第 202 行、`.agents/writing-docs.md` |
| leading word（引导词） | 代表技能核心思想的关键词，例如 seam、deep module、tracer bullet | `.agents/writing-docs.md` 第 42、76 行 |
| slug（URL 短名） | 发布页面 URL 里代表技能名的那一小段，文档页用它作标题 | `.agents/writing-docs.md` 第 11 行 |
| Agent-Skills 标准 | skills.sh 安装器遵循的技能格式标准，Claude Code、Codex 等宿主环境都支持 | `.agents/adr/0002-ship-as-a-claude-code-plugin.md` 第 3 行 |
| claude-plugins-official | Claude Code 默认自带的官方插件市场，配置名，来源仓库 anthropics/claude-plugins-official | `.agents/adr/0002-ship-as-a-claude-code-plugin.md` 2026-08-05 更新 |
| @mattpocock 市场 | 本仓库自带的插件市场（`.claude-plugin/marketplace.json`），Codex、Copilot、VS Code 从它安装 | `.agents/install-block.md`、`AGENTS.md` 第 11 行 |
| skills.sh | 通用技能安装器（`npx skills@latest add ...`），把可编辑的技能文件复制进项目，手动更新 | `README.md`、`.agents/install-block.md` |
| changeset（变更记录） | `@changesets/cli` 工具的一条变更记录文件，存放在 `.changeset/` 目录，发版时被 `changeset version` 消耗并写进 `CHANGELOG.md` | `package.json`、`.agents/install-block.md` 第 3 行 |
| HITL | human in the loop，人在回路：这类工单只能通过实时交流解决（grilling、prototype） | `CHANGELOG.md` 1.1.0 节 |
| AFK | 代理独立完成的工单（research；task 两者皆可），无人值守 | `CHANGELOG.md` 1.1.0 节 |
| worktree（工作树） | git 允许同一仓库同时检出多个目录的机制 | `CHANGELOG.md` 1.3.0 节 |
| primary source（一手来源） | 直接产生结论的原始材料，例如官方文档、源码、标准规范、第一方 API | `CHANGELOG.md` 1.2.0 节 |
| YAGNI | You Aren't Gonna Need It，你不会需要它：不做用不上的功能 | `CHANGELOG.md` 1.2.0 节 |
| expand-contract（扩张收缩） | 先在旧形式旁边加出新形式，分批迁移调用点，最后删掉旧形式的大范围重构切分法 | `CHANGELOG.md` 1.1.0 节 |
| blast radius（影响范围） | 一个机械性改动波及的调用点范围 | `CHANGELOG.md` 1.1.0 节 |
| no-op（无实效语句） | 对模型行为没有实际影响的语句 | `CHANGELOG.md` 1.0.0 节 |
| ask-matt（路由技能） | 记录每个用户可用技能以及它们之间关系的技能，是覆盖全部技能的路由地图 | `AGENTS.md` 第 21 行、`README.md` |
| setup-matt-pocock-skills | 只运行一次的设置技能：配置问题跟踪器、分诊标签、文档保存位置，每个仓库运行一次 | `README.md` 第 110 至 116 行 |

## 五、写教程时需要注意的三处中文版与上游不一致（均为实际观察，不是猜测）

1. `.agents/install-block.md` 的六个 canonical-block 仍是上游仓库标识 `mattpocock/skills`，而 `README.md` 的五条安装命令已改为 `justBChen/mattpocock-skills-zh`（`README.md` 出处说明自述只改了「下文所有安装命令」）。
2. Claude Code 路线两处写法不同：`README.md`（中文版）是先 `claude plugin marketplace add justBChen/mattpocock-skills-zh` 再 `claude plugin install mattpocock-skills@mattpocock`；`install-block.md` 的 claude-code 块是 `claude plugin install mattpocock-skills@claude-plugins-official`（官方市场指向的是上游英文仓库，中文版从官方市场装不到）。
3. `.claude-plugin/plugin.json` 的 `repository` 字段和 `package.json` 的 `repository.url` 仍指向 `https://github.com/mattpocock/skills`；`CONTRIBUTING.md` 的分流链接、`GLOSSARY.md` 无链接但 `SCOPE.md` 的讨论区链接也都指向上游仓库。
