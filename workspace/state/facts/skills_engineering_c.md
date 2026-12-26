# 事实笔记：skills_engineering_c（retro、setup-matt-pocock-skills、tdd）

路径根：本文件里所有源码路径都相对于 `/home/chenbing/git/mattpocock-skills-workflow/workspace/output/mattpocock-skills-zh/`。
本批覆盖 3 个技能目录加 3 篇文档页，共 13 个技能文件：

- `skills/engineering/retro/SKILL.md`、`skills/engineering/retro/agents/openai.yaml`
- `skills/engineering/setup-matt-pocock-skills/SKILL.md`、`domain.md`、`issue-tracker-github.md`、`issue-tracker-gitlab.md`、`issue-tracker-local.md`、`triage-labels.md`、`agents/openai.yaml`
- `skills/engineering/tdd/SKILL.md`、`mocking.md`、`tests.md`、`agents/openai.yaml`
- `docs/engineering/retro.md`、`docs/engineering/setup-matt-pocock-skills.md`、`docs/engineering/tdd.md`

（文件清单来自 `skills/engineering/retro/`、`skills/engineering/setup-matt-pocock-skills/`、`skills/engineering/tdd/` 三个目录的实际内容，目录下没有别的文件。）

---

## 一、模块定位与入口

### 1.1 三个技能的 frontmatter 原文

`skills/engineering/retro/SKILL.md` 第 1 到 5 行：

```yaml
---
name: retro
description: "对一次编码会话做复盘。"
disable-model-invocation: true
---
```

`skills/engineering/setup-matt-pocock-skills/SKILL.md` 第 1 到 5 行：

```yaml
---
name: setup-matt-pocock-skills
description: "为本仓库配置工程技能所需的设置：确定 issue 跟踪器、triage 标签词汇表和领域文档布局。在首次使用其他工程技能之前运行一次。"
disable-model-invocation: true
---
```

`skills/engineering/tdd/SKILL.md` 第 1 到 4 行：

```yaml
---
name: tdd
description: 测试驱动开发。当用户想以先写测试的方式做功能或修 bug、提到"红-绿-重构"（red-green-refactor）、或想写集成测试时使用。
---
```

### 1.2 谁能触发：三个技能的触发权限对比

依据 `skills/engineering/retro/SKILL.md:4`、`skills/engineering/setup-matt-pocock-skills/SKILL.md:4`、`skills/engineering/tdd/SKILL.md:1-4`：

- `retro` 和 `setup-matt-pocock-skills` 带 `disable-model-invocation: true`，只有人输入斜杠命令才能触发，模型不能自己调，别的技能也不能通过 Skill 工具调它们。
- `tdd` 的 frontmatter 里没有 `disable-model-invocation`，所以模型在任务匹配时可以自动使用它。
- 这条规则的权威说明在 `.agents/invocation.md:5-6`：用户调用的技能在 frontmatter 设 `disable-model-invocation: true`（Claude Code）并在 `agents/openai.yaml` 设 `policy.allow_implicit_invocation: false`（Codex）；模型调用的技能两处都不写。
- 用户调用技能的 `description` 是给人看的一行摘要；模型调用技能的 `description` 是给模型看的，要保留触发措辞。见 `.agents/invocation.md:5-6`。这解释了为什么 `retro` 的 description 只有一句"对一次编码会话做复盘。"，而 `tdd` 的 description 里写着"当用户想…、提到…、或想…时使用"。
- 别的技能想让用户跑 setup 时，只能写成"让用户运行 `/setup-matt-pocock-skills`"，不能写成 Skill 工具调用。规则见 `.agents/invocation.md:22`，实例见 `skills/engineering/triage/SKILL.md:43`、`skills/engineering/to-spec/SKILL.md:9`、`skills/engineering/to-tickets/SKILL.md:11`、`skills/engineering/wayfinder/SKILL.md:25`、`skills/engineering/code-review/SKILL.md:13`、`skills/engineering/implement-spec/SKILL.md:9`。

### 1.3 agents/openai.yaml 原文

`skills/engineering/retro/agents/openai.yaml` 全文：

```yaml
interface:
  display_name: "Retro"
  short_description: "Conduct a retrospective on a coding session."
policy:
  allow_implicit_invocation: false
```

`skills/engineering/setup-matt-pocock-skills/agents/openai.yaml` 全文：

```yaml
interface:
  display_name: "Setup Matt Pocock Skills"
  short_description: "Configure a repo for the skills"
policy:
  allow_implicit_invocation: false
```

`skills/engineering/tdd/agents/openai.yaml` 全文（注意没有 `policy` 块）：

```yaml
interface:
  display_name: "TDD"
  short_description: "Test-driven red-green-refactor"
```

这个文件的作用（`.agents/invocation.md:10`）：存放 Codex 侧的界面元数据，`interface.display_name` 和 `interface.short_description` 供技能选择器显示，`policy.allow_implicit_invocation: false` 与 `disable-model-invocation: true` 配对。两个宿主环境的取值必须同步。本批三个技能两处取值一致。这三份 yaml 的正文仍是英文，中文版没有翻译它们（原生配置键名与取值）。

### 1.4 三篇文档页的定位

`.agents/writing-docs.md:3` 规定：`engineering/` 和 `productivity/` 下每个技能都有一篇面向人的文档页，放在 `docs/<bucket>/<skill-name>.md`，发布地址是 `https://aihero.dev/skills-<skill-name>`；文档页不是技能本身，也不是 `SKILL.md` 的副本。本批三篇分别是 `docs/engineering/retro.md`、`docs/engineering/setup-matt-pocock-skills.md`、`docs/engineering/tdd.md`。
`.agents/writing-docs.md:11` 规定文档页不写 H1 标题，所以三篇都以 `## 它的功能` 开头。
`.agents/writing-docs.md:19` 规定文档页里不写任何安装命令，安装措辞由站点组件渲染。所以教程里的安装步骤只能取自 `README.md`，不能取自 `docs/engineering/`。

---

## 二、具体用法

### 2.1 setup-matt-pocock-skills：什么时候跑、跑几次

- 调用方式：人输入 `/setup-matt-pocock-skills`（`docs/engineering/setup-matt-pocock-skills.md:11`）。
- 频率：每个仓库一次，在第一次使用任何其他工程技能之前（`skills/engineering/setup-matt-pocock-skills/SKILL.md:3`、`docs/engineering/setup-matt-pocock-skills.md:13`）。
- 可以中途补跑：技能会读已有内容，早先的工作不会丢（`docs/engineering/setup-matt-pocock-skills.md:13`）。
- 没跑过的症状：`triage`、`to-spec`、`to-tickets`、`wayfinder` 开始猜 issue 放在哪，或套用跟踪器里不存在的标签（`docs/engineering/setup-matt-pocock-skills.md:13`）。
- 它是提示词驱动的技能，不是确定性脚本；顺序是先探索、再汇报发现、和用户确认、然后写入（`skills/engineering/setup-matt-pocock-skills/SKILL.md:15`）。

### 2.2 setup-matt-pocock-skills 的五步执行流程

以下逐步列出"时机、读什么、做什么、产出什么"，全部出自 `skills/engineering/setup-matt-pocock-skills/SKILL.md`。

第 1 步 探索（`SKILL.md:19-30`）。时机是技能刚被调用。读的东西与对应判断：

- `git remote -v` 和 `.git/config`：判断是不是 GitHub 仓库、是哪一个（第 23 行）。
- 仓库根目录的 `AGENTS.md` 和 `CLAUDE.md`：是否存在，其中一个里是否已有 `## Agent skills` 小节（第 24 行）。
- 根目录的 `GLOSSARY.md`、`GLOSSARY-MAP.md`，以及旧命名 `CONTEXT.md`、`CONTEXT-MAP.md`。旧命名文件存在且内容是领域术语表时，主动提出用 `git mv` 改名成 `GLOSSARY` 命名，并在 `docs/agents/domain.md` 里改写这些名字（第 25 行）。
- `docs/adr/` 和任何 `src/*/docs/adr/` 目录（第 26 行）。
- `docs/agents/`：本技能之前的输出是否已存在（第 27 行）。
- `.scratch/`：存在就说明本地 Markdown issue 跟踪器的惯例已经在使用（第 28 行）。
- `triage` 技能是否安装（旁边有 `triage` 技能文件夹，或可用技能列表里有 `triage`）。这决定 B 部分跑不跑（第 29 行）。
- DDD 意义上的限界上下文（bounded context，一套领域术语和规则适用的边界）有几个，绝大多数仓库只有一个（第 30 行）。

第 2 步 汇报发现并提问（`SKILL.md:32-63`）。先总结哪些已存在、哪些缺失，然后按 A、B、C 三个部分依次过，一个部分一个回答再过下一个。每部分先给推荐答案让用户一个词就能接受；探索阶段已能确定的直接跳过（`triage` 没装跳过 B，只有一个限界上下文跳过 C）。

- A 部分 Issue 跟踪器（第 38 到 51 行）。默认立场：技能为 GitHub 设计；某个 `git remote` 指向 GitHub 就提议 GitHub，指向 GitLab（`gitlab.com` 或自建实例）就提议 GitLab，其余情况给四个选项：GitHub（`gh` CLI）、GitLab（`glab` CLI）、本地 Markdown（issue 以文件形式存在 `.scratch/<feature>/` 下）、其他（Jira、Linear 等，用户用一段话描述工作流，技能记录为自由格式文字）。选择写进 `docs/agents/issue-tracker.md`。
- A 部分的连通性硬要求（第 51 行）：选了 GitHub 或 GitLab 但没有任何 `git remote` 指向该主机时，先向用户要仓库 URL 并接好线（需要时先 `git init`，再 `git remote add origin <url>`）；完成标志是在本目录运行 `gh repo view` 或 `glab repo view` 能打印出项目信息，打印不出来就停下并告诉用户缺什么。
- B 部分 Triage 标签词汇表（第 53 到 59 行）。`triage` 没装整段跳过。装了只问一句："要保留默认的 triage 标签吗？（推荐：**是**）"。默认值是五个标准角色，标签字符串与角色名相同：`needs-triage`、`needs-info`、`ready-for-agent`、`ready-for-human`、`wontfix`。回答是就原样写入；用户说不要（例如跟踪器已用 `bug:triage` 对应 `needs-triage`）才收集替换名，目的是让 `triage` 使用已有标签而不是建出重复标签。
- C 部分 领域文档（第 61 到 63 行）。默认单上下文：根目录一个 `GLOSSARY.md` 加 `docs/adr/`，直接写入不问。只有探索发现多个限界上下文时才提供多上下文方案（根目录一个 `GLOSSARY-MAP.md` 指向每个上下文各自的 `GLOSSARY.md`），然后确认要哪种布局。

第 3 步 确认并允许修改（`SKILL.md:65-72`）。给用户看草稿，包含要加进 `CLAUDE.md` 或 `AGENTS.md` 的 `## Agent skills` 块，以及 `docs/agents/issue-tracker.md`、`docs/agents/domain.md`、`docs/agents/triage-labels.md` 的内容（最后一个只在 `triage` 装了的时候有）。写入之前允许用户修改。

第 4 步 写入（`SKILL.md:74-118`）。

- 选文件的规则：`CLAUDE.md` 存在就编辑它；否则 `AGENTS.md` 存在就编辑它；两个都不存在就问用户要建哪个，不替他们选（第 78 到 80 行）。`CLAUDE.md` 已存在时绝不新建 `AGENTS.md`，反之亦然（第 82 行）。选定文件里已有 `## Agent skills` 块时就地更新内容，不追加重复块，不覆盖用户对周边小节的修改（第 84 行）。
- 写入 `CLAUDE.md` 或 `AGENTS.md` 的块内容原文（第 88 到 102 行，中文仓里这一块保持英文）：

```markdown
## Agent skills

### Issue tracker

[one-line summary of where issues are tracked]. See `docs/agents/issue-tracker.md`.

### Triage labels

[one-line summary of the label vocabulary]. See `docs/agents/triage-labels.md`.

### Domain docs

[one-line summary of layout: "single-context" or "multi-context"]. See `docs/agents/domain.md`.
```

- GitLab 场景下，`### Issue tracker` 的摘要末尾加一句："用 `pr` 技能编写合并请求（MR）描述。"（第 104 行）
- 只有 `triage` 装了、B 部分跑过，才写 `### Triage labels` 子块和 `docs/agents/triage-labels.md`，没装时两者都省略（第 106 行）。
- B 部分在 GitHub 或 GitLab 上跑过时，为跟踪器缺少的每个已配置标签执行创建（`gh label create` 或 `glab label create`）（第 108 行）。
- 以本技能文件夹里的种子模板为起点写入各文档文件（第 110 到 116 行）：`issue-tracker-github.md` 对应 GitHub 跟踪器，`issue-tracker-gitlab.md` 对应 GitLab 跟踪器，`issue-tracker-local.md` 对应本地 Markdown 跟踪器，`triage-labels.md` 是标签映射（仅当 `triage` 已安装），`domain.md` 是领域文档消费规则加布局。
- "其他"类跟踪器不用模板，根据用户的描述从零写 `docs/agents/issue-tracker.md`（第 118 行）。

第 5 步 完成（`SKILL.md:120-122`）。告诉用户配置完成，并提一句：以后可以直接编辑 `docs/agents/*.md`，只有想更换 issue 跟踪器或从头再来时才需要重跑本技能。

产出物汇总（`docs/engineering/setup-matt-pocock-skills.md:17-26`）：`docs/agents/issue-tracker.md`、`docs/agents/domain.md`、`docs/agents/triage-labels.md`（仅当 `triage` 已安装）、`CLAUDE.md` 和 `AGENTS.md` 里已存在那一个的 `## Agent skills` 区块。全部作为 markdown 提交，没有用户级或全局模式，配置住在仓库里。

### 2.3 retro 的四步执行流程

出自 `skills/engineering/retro/SKILL.md:9-25`：

1. 用 Skill 工具调用 `writing-for-agents`，拿到编写引导文件（steering file，用来引导代理行为的文件）的风格指南（第 11 行）。被调技能实际位置是 `skills/productivity/writing-for-agents/SKILL.md`。
2. 读用户指定的那次会话的一手资料，可能要在本机会话日志里搜索；用户没指定时默认复盘当前这次（第 13 行）。
3. 在七类里寻找改进候选项（第 15 到 23 行），每类都带"_适用时机_"：
   - 导航（会话花了很长时间才找到一条信息）：加导航指针。
   - 自动检查（代理犯的错本可被自动检查拦住，或仓库完全没有防护栏）：先读仓库自己的检查命令（`package.json` 或构建工具里的 `lint`、`check` 脚本，以及 CI 工作流），这样"检查已存在但没接上线或悄悄坏了"才会成为发现，而不是重复造一个。仓库没有任何防护栏（guardrail，自动拦错的机制；既没有 pre-commit 钩子，也没有跑 lint、类型检查、测试命令的 CI 任务）本身就是一条发现。
   - 编码规范（评审代理漏掉了一个错误）：先给违规分类。机械性违规（固定语法模式、被禁用的 API、import 写法、文件位置规则）一律配确定性检查，没有例外：在仓库自己的 lint 工具里加自定义规则、加 pre-commit 钩子、或加 CI 任务，在仓库语言和现有防护栏条件下选成本最低的那种。默认做检查而不是写规则。`CODING_STANDARDS.md` 只留给真正需要判断力的条目（跨文件一致性、"和周边风格一致"、任何防护栏都替代不了的东西）。
   - 全局 AGENTS.md（AGENTS.md 文件特别大，仓库里的或用户全局范围的）：把引导指令挪进编码规范或自动检查。
   - 工具开销（代理发出了昂贵的工具调用）：找昂贵但可简化的工具调用，找特别费 token 的自定义工具（CLI、MCP）。
   - 无效指令（引导文件又大又乱）：找不会改变代理行为的指令。
   - 信息获取（代理当时拿不到一条关键信息）：把开发服务器的日志分流保存（tee），给第三方服务开只读访问。
4. 按严重程度排序，把候选项呈现给用户（第 25 行）。

retro 的边界（`docs/engineering/retro.md:5`）：它改的是环境不是代码，而且只提建议，用户挑中一个候选之前什么都不会变。`docs/engineering/retro.md:35` 补充：它不亲手编辑任何东西，也不自动安装钩子，没有演练模式。
不该用 retro 的场景（`docs/engineering/retro.md:11`）：想要的是对这次会话产出代码的评判时，改用 `code-review`。顺畅的会话教不了多少东西，发现都来自费劲的那些。

### 2.4 tdd 的使用流程

出自 `skills/engineering/tdd/SKILL.md`：

- 定位（第 8 行）：TDD 就是先红后绿的循环（先写一个失败的测试，再写代码让它通过）。本技能是让这个循环产出值得保留的测试的参考资料，每一节在每一轮循环里都适用，要在循环之前和循环之中查阅，不要事后再看。
- 探索代码库时读 `GLOSSARY.md`（如果存在），让测试名和接口用词与项目的领域语言一致，并遵守要动区域里的 ADR（架构决策记录）（第 10 行）。
- 接缝（seam，进行测试的公开边界，在这个接口上能观察行为而不用伸到内部）规则（第 20 到 24 行）：只在事先约定的接缝上写测试；写任何测试之前先把要测的接缝写下来和用户确认；未经确认的接缝上不写测试；要问"公开接口是什么？我们该测哪些接缝？"，每个提议的接缝配一行说明它能拦住什么、会漏掉什么。
- 接口形状存疑时（模块该多深、接缝该放在哪、接口该暴露什么），用 Skill 工具调用 `codebase-design` 拿词汇表；它是 module、interface、depth、seam、adapter、leverage、locality 这些词的共同出处，是一份供查阅的参考，不是一场要跑的会话（第 26 行）。被调技能位置：`skills/engineering/codebase-design/SKILL.md`。
- 循环规则（第 36 到 39 行）：先红后绿，先写失败的测试然后只写刚好让它通过的代码，不预写未来的测试、不加投机性功能；一次一个切片，每轮循环是一个接缝、一个测试、一份最小实现；重构不属于这个循环，它属于评审阶段（见 `code-review` 技能）。
- 什么时候用（`docs/engineering/tdd.md:9-19`）：输入 `/tdd`，或任务匹配时代理自动使用。适合有一个具体行为要构建、有输入和可观察的输出、想要扛得住重构的测试。行为本身还没定下来去 `to-spec`；问题其实是接口形状去 `codebase-design`；有规格或工单想让整个构建替你跑去 `implement`；配置、接线、胶水代码、类型标注、纯 CRUD 转发这里没有一个合适。

### 2.5 可直接进教程的素材

- 安装命令（`README.md:95`）：`npx skills@latest add justBChen/mattpocock-skills-zh -a <agent>`，注释原文是 `# cursor, opencode, devin, windsurf, amp, pi; omit -a to choose`。`README.md:98` 特别提醒：安装器询问要装哪些技能时，记得包含 `setup-matt-pocock-skills`；更新时运行 `npx skills@latest update`，要拿到新增技能重新运行 `add`。同样的提醒也在 `.agents/install-block.md:99`。
- 固定某个提交时点的安装（`README.md:103`）：`npx skills@1.10.1 add https://github.com/justBChen/mattpocock-skills-zh/tree/<full-sha>/skills/engineering/domain-modeling --copy`，`skills-lock.json` 会记录它来自哪个提交（`README.md:106`）。
- 安装后的第 2 步就是运行 `/setup-matt-pocock-skills`（`README.md:110-117`），它询问三件事：用哪个问题跟踪器（GitHub、GitLab、本地文件，或你描述的其他任何方式）、分诊工单时打哪些标签（`/triage` 技能会用到标签）、想把创建出来的文档保存到哪里。第 3 步是"完成，可以直接开始用了"（`README.md:118`）。
- GitHub 跟踪器常用命令原文（`skills/engineering/setup-matt-pocock-skills/issue-tracker-github.md`）：
  - 创建：`gh issue create --title "..." --body "..."`，多行正文用 heredoc（第 7 行）。
  - 读取：`gh issue view <number> --json number,title,body,labels,comments`（第 8 行）。
  - 列出：`gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'`（第 9 行）。
  - 子 issue：`gh issue create --parent <parent> ...`，或事后 `gh issue edit <parent> --add-sub-issue <child>`，需要 `gh` 2.94 及以上（第 10 行）。
  - 阻塞边：`gh issue create --blocked-by <n>,<n> ...` 或 `gh issue edit <child> --add-blocked-by <blocker>`，需要 `gh` 2.94 及以上（第 11 行）。
  - 统计未关闭阻塞方：`gh api repos/<owner>/<repo>/issues/<n> --jq .issue_dependencies_summary.blocked_by`，0 表示可以开工（第 12 行）。
  - 评论、标签、关闭：`gh issue comment <number> --body "..."`、`gh issue edit <number> --add-label "..."`、`gh issue close <number>`（第 13 到 15 行）。关闭前要先发评论，因为对已关闭的 issue `gh issue close --comment` 会丢掉评论但仍返回退出码 0（第 15 行）。
  - 建 issue 前的安全检查：只能往用户自己的仓库建 issue，绝不往 `mattpocock/skills` 建；fork（派生仓库）里 `gh` 可能默认指向上游父仓库，所以每次会话第一次执行 `gh issue create` 之前用 `gh repo view --json nameWithOwner` 检查目标仓库（第 19 行）。
- GitLab 跟踪器常用命令原文（`skills/engineering/setup-matt-pocock-skills/issue-tracker-gitlab.md`）：创建 `glab issue create --title "..." --description "..."`（第 7 行）；读取 `glab issue view <number> --comments`，机器可读加 `-F json`（第 8 行）；列出 `glab issue list -O json`（第 9 行）；评论 `glab issue note <number> --message "..."`，GitLab 把评论叫 note（第 10 行）；标签 `glab issue update <number> --label "..."` 与 `--unlabel "..."`（第 11 行）；关闭 `glab issue close <number>`，它不接受关闭说明所以先发 note（第 12 行）；合并请求把 `gh pr ...` 里的 `pr` 换成 `mr`，把 `comment --body` 换成 `note create --message`（第 13 行）。
- 本地 Markdown 跟踪器的文件约定原文（`skills/engineering/setup-matt-pocock-skills/issue-tracker-local.md:7-11`）：一个功能一个目录 `.scratch/<feature-slug>/`；规格说明是 `.scratch/<feature-slug>/spec.md`；实现 issue 一张票一个文件放在 `.scratch/<feature-slug>/issues/<NN>-<slug>.md`，编号从 `01` 开始，绝不把所有票合进一个文件；triage 状态记录在每个 issue 文件靠顶部的一行 `Status:` 里；评论和对话历史追加到文件底部的 `## Comments` 标题下。
- tdd 的示例代码可直接引用：好测试与坏测试的对照在 `skills/engineering/tdd/tests.md:7-15`（`test("user can checkout with valid cart", ...)`）和 `tests.md:29-36`（`test("checkout calls paymentService.process", ...)`）；同义反复对照在 `tests.md:63-77`；依赖注入对照在 `skills/engineering/tdd/mocking.md:24-35`；SDK 风格接口对照在 `mocking.md:41-53`。这些代码块里的注释是英文原文。
- 正常工作的表现清单可当验收标准：`docs/engineering/tdd.md:79-84`、`docs/engineering/setup-matt-pocock-skills.md:86-90`、`docs/engineering/retro.md:63-66`。

---

## 三、内部机制

### 3.1 setup 如何把整个技能库接入一个项目

核心机制是"仓库级配置文件加一行指针"，分三层：

第一层，技能文件本身在所有仓库里完全一样，仓库之间唯一有差异的是 `docs/agents/` 下的 markdown（`docs/engineering/setup-matt-pocock-skills.md:5`）。下游技能在运行时读 `docs/agents/issue-tracker.md`，照上面写的做，所以整套技能不绑定 GitHub，换跟踪器不需要改技能文件（`docs/engineering/setup-matt-pocock-skills.md:5`）。验收标准里明确写：技能文件本身没有任何变化，如果 setup 改了一个 `SKILL.md` 说明出了问题（`docs/engineering/setup-matt-pocock-skills.md:90`）。

第二层，`CLAUDE.md` 或 `AGENTS.md` 里的 `## Agent skills` 块只放一行摘要加文件路径指针，块内容原文见本笔记 2.2 第 4 步（`skills/engineering/setup-matt-pocock-skills/SKILL.md:88-102`）。这个块之所以有效，是因为 `CLAUDE.md` 和 `AGENTS.md` 会被推进在这个仓库里工作的每个代理的上下文窗口（`skills/engineering/retro/SKILL.md:41`）。

第三层，下游技能通过这个指针解析跟踪器文档位置，不写死路径。`CHANGELOG.md:321` 记录了原因：`to-issues`、`to-prd`、`triage` 从不写死路径，它们通过 setup 写进 `CLAUDE.md` 或 `AGENTS.md` 的 `### Issue tracker` 块来解析跟踪器，该块指向跟踪器文档的实际位置；`wayfinder` 曾经钉死字面路径 `docs/agents/issue-tracker.md`，于是在把代理文档放在别处的仓库里悄悄退回本地 markdown 跟踪器，现在改成通过同一个指引解析文档位置，并按名称读取其中的 "Wayfinding operations" 一节。`docs/engineering/wayfinder.md:25` 也写明：wayfinder 通过 `CLAUDE.md` 或 `AGENTS.md` 里的指针找到那份文档，不是靠固定路径，没配跟踪器时退回本地 markdown 文件。

种子模板机制：三个跟踪器模板加标签映射加领域规则共 5 个文件，物理上放在技能目录里（`skills/engineering/setup-matt-pocock-skills/` 下），运行时以它们为起点写入 `docs/agents/`（`skills/engineering/setup-matt-pocock-skills/SKILL.md:110-116`）。`.out-of-scope/mainstream-issue-trackers-only.md:3-7` 确认：setup 只为三种跟踪器提供一等支持，每种对应技能目录下的一个种子模板，分别是 `issue-tracker-github.md`（通过 `gh`）、`issue-tracker-gitlab.md`（通过 `glab`）、`issue-tracker-local.md`（`.scratch/` 下的文件）。给其他跟踪器加一等后端被明确列为收录范围之外（`.out-of-scope/mainstream-issue-trackers-only.md:9-17`），理由是每加一个后端就把一套命令行接口形态硬编码进技能，形成永久维护面；其他跟踪器一律走 Other 选项，用一段话描述工作流写进 `docs/agents/issue-tracker.md`，那个文件归用户所有。

不做校验模式：`.out-of-scope/setup-skill-verify-mode.md:3-9` 记录本项目不会为 setup 增加专门的校验或检查模式；预期工作流是直接叫它核验当前设置，因为技能由提示词驱动，使用者可以把它限定为只做一遍核查（"不要重写任何文件，只把我现有的文件对照当前种子模板检查，报告不一致的地方"）。这条可以直接进教程的进阶定制章节。

### 3.2 三个 issue-tracker 模板分别定义了什么

三份模板共有的小节结构：`## 约定`（本地模板没有这一节，改为直接列约定）、`## 当技能说"发布到 issue 跟踪器"时`、`## 当技能说"取回相关工单"时`、`## 寻路操作`。前两个小节是给下游技能的固定接口：`to-spec`、`to-tickets`、`triage`、`implement` 这些技能在正文里说"发布到 issue 跟踪器"或"取回相关工单"，具体动作由这里的两小节回答。

`issue-tracker-github.md`（GitHub，51 行）定义：

- 开头声明（第 3 行）：本仓库的 issue 和规格说明以 GitHub issue 形式存在，所有操作使用 `gh` CLI。
- `## 约定`（第 5 到 19 行）：创建、读取、列出、父子 issue、阻塞关系、统计未关闭阻塞方、评论、加去标签、关闭共 9 条命令约定；仓库信息从 `git remote -v` 推断，在克隆目录里运行时 `gh` 会自动做这件事（第 17 行）；只能往用户自己的仓库建 issue 的安全检查（第 19 行）。
- 阻塞关系用 GitHub 的原生 issue 依赖，这是标准的、界面上可见的表示方式；旧版 `gh` 的退路是 `gh api --method POST repos/<owner>/<repo>/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`，其中 `<blocker-db-id>` 是阻塞方的数字数据库 id（用 `gh api repos/<owner>/<repo>/issues/<n> --jq .id` 取，不是 `#number` 也不是 `node_id`）；依赖功能不可用时退回在子 issue 正文顶部写一行 `Blocked by: #<n>, #<n>`（第 11 行）。
- `## 把 Pull Request 当作 triage 入口`（第 21 到 31 行）：开关原文是"**把 PR 当作请求入口：否。**"，注释说明改成 `yes` 后 `/triage` 会读这个开关（第 23 行）。设为 `yes` 时 PR 走和 issue 相同的标签与状态流程，用 `gh pr view`、`gh pr diff`、`gh pr comment`、`gh pr edit --add-label`、`gh pr close`；列出待 triage 的外部 PR 用 `gh api --paginate 'repos/{owner}/{repo}/pulls?state=open'` 配合 `--jq` 过滤掉 `author_association` 属于 `OWNER`、`MEMBER`、`COLLABORATOR` 的条目（第 28 行）。GitHub 的 issue 和 PR 共用同一个编号空间，光秃秃的 `#42` 两者皆有可能，先用 `gh pr view 42` 解析，失败再用 `gh issue view 42`（第 31 行）。
- `## 寻路操作`（第 41 到 50 行）：供 `/wayfinder` 使用。地图是一个打了 `wayfinder:map` 标签的 issue，正文承载 Notes、Decisions-so-far、Fog 三部分；子工单是以 GitHub 子 issue 形式挂到地图上的 issue，标签 `wayfinder:<type>`，type 取 `research`、`prototype`、`grilling`、`task`；前沿查询列出地图未关闭子 issue 中没有指派人也没有未关闭阻塞方的那些，按地图顺序排，第一个中选，命令是 `gh api --paginate repos/{owner}/{repo}/issues/<map>/sub_issues --jq '.[] | select(.state == "open" and (.assignees | length) == 0 and .issue_dependencies_summary.blocked_by == 0) | "#\(.number) \(.title)"'`；认领用 `gh issue edit <n> --add-assignee @me`，这是本次会话的第一笔写操作；办结是先 `gh issue comment <n> --body "<answer>"` 再 `gh issue close <n>`，然后在地图的 `## Decisions so far` 标题下加一条上下文指针。

`issue-tracker-gitlab.md`（GitLab，46 行）定义：

- 开头声明（第 3 行）：issue 和规格说明以 GitLab issue 形式存在，所有操作使用 `glab` CLI。
- `## 约定`（第 5 到 15 行）：与 GitHub 模板同构的 7 条，另加一条合并请求说明：GitLab 把 PR 叫 merge request（合并请求，简称 MR），使用 `glab mr create`、`glab mr view`、`glab mr note create`。
- `## 把合并请求当作 triage 入口`（第 17 到 27 行）：开关原文"**把 MR 当作请求入口：否。**"，`/triage` 会读它（第 19 行）。列出待 triage 的外部 MR 用 `glab mr list -O json` 然后只保留作者不是项目成员或所有者的 MR（第 24 行）。与 GitHub 不同，GitLab 的 issue 和 MR 分开编号，所以只要知道维护者指的是哪个入口，`#42` 就没有歧义（第 27 行）。
- `## 寻路操作`（第 37 到 46 行）：地图是打 `wayfinder:map` 标签的 issue，`glab issue create --label wayfinder:map`；带原生 epic 功能的付费档位也可以用 epic 承载地图，打标签的 issue 在任何档位都能用（第 41 行）；子工单在描述顶部写 `Part of #<map>`，用 `glab issue create --linked-issues <map> --link-type relates_to` 建立关联（第 42 行）；阻塞关系用 GitLab 原生阻塞链接，通过 `/blocked_by #<n>` 快捷指令以评论形式发出（`glab issue note <child> --message "/blocked_by #<blocker>"`），原生阻塞链接是 Premium 或 Ultimate 档位功能，免费档退回在描述顶部写 `Blocked by: #<n>, #<n>`（第 43 行）；前沿查询用 `glab api projects/:id/issues/<map>/links` 列出子工单（第 44 行）；认领用 `glab issue update <n> --assignee @me`（第 45 行）。

`issue-tracker-local.md`（本地 Markdown，31 行）定义：

- 开头声明（第 3 行）：issue 和规格说明以 Markdown 文件形式存在 `.scratch/` 里。
- 约定 5 条（第 7 到 11 行，见本笔记 2.5）。
- 发布动作（第 15 行）：在 `.scratch/<feature-slug>/` 下创建一个新文件，目录不存在就先建。取回动作（第 19 行）：读取被引用路径上的文件，用户通常会直接给出路径或 issue 编号。
- `## 寻路操作`（第 21 到 30 行）：地图是 `.scratch/<effort>/map.md`，正文承载 Notes、Decisions-so-far、Fog 三部分；子工单是 `.scratch/<effort>/issues/NN-<slug>.md`，编号从 `01` 开始，一行 `Type:` 记录工单类型（`research`、`prototype`、`grilling`、`task`），一行 `Status:` 记录 `claimed` 或 `resolved`；阻塞关系是靠顶部一行 `Blocked by: NN, NN`，它列出的所有文件都 `resolved` 后这张票解除阻塞；前沿是扫描 `.scratch/<effort>/issues/` 找未办结、未阻塞、未认领的文件，编号最小的中选；认领是把 `Status:` 设为 `claimed` 并保存然后才能开工；办结是在 `## Answer` 标题下追加答案、把 `Status:` 设为 `resolved`、再在 `map.md` 的 `## Decisions so far` 标题下加一条上下文指针。
- 本地模板没有"把 PR 当作请求入口"这一节，也没有任何 CLI 依赖。`docs/engineering/setup-matt-pocock-skills.md:47` 强调：本地 markdown 是一个完整选项不是退路，技能支持没有远程仓库的个人项目；同时提醒用 GitHub 就别用本地 markdown，两者互斥。

PR 开关被谁读：`skills/engineering/triage/SKILL.md:11` 写明"如果本仓库把外部 pull request 也当作请求入口（见 issue 跟踪器配置），分诊同样覆盖它们：PR 是附带了代码的 issue，用同样的角色、同样的状态、同样的状态机"，并要求按跟踪器配置把裸写的 `#42` 解析成 issue 或 PR。`triage/SKILL.md:64` 又规定发现环节只列出外部 PR，跟踪器配置定义了谁算外部。

### 3.3 triage-labels.md 的标签体系

`skills/engineering/setup-matt-pocock-skills/triage-labels.md` 全文只有 16 行，结构是一张三列表加两句说明：

- 第 3 行说明职责：各技能用五个标准 triage 角色来表述，本文件把这些角色映射到本仓库 issue 跟踪器实际使用的标签字符串。
- 表格三列是"mattpocock/skills 中的标签"、"本跟踪器中的标签"、"含义"。默认两列取值完全相同，五行分别是：`needs-triage`（维护者需要评估这个 issue）、`needs-info`（等待报告人补充更多信息）、`ready-for-agent`（规格完整，可交给 AFK 代理，即人不在场时自动运行的代理）、`ready-for-human`（需要人类来实现）、`wontfix`（不会处理）。
- 第 13 行：技能提到某个角色时（例如"打上可交给 AFK 代理的 triage 标签"），使用上表中对应的标签字符串。
- 第 15 行：把"本跟踪器中的标签"一列改成你们实际使用的词汇。

这份文件是映射表不是执行器。`docs/engineering/setup-matt-pocock-skills.md:67-70` 说明：它告诉 `/triage` 你的跟踪器里哪些字符串对应五个标准角色；如果跟踪器已经在用标准名，这份映射就是一张恒等表，没有东西要配，那是预期的常见情况。

映射表只覆盖五个状态角色，不覆盖 `triage` 的另外两个类别角色。`skills/engineering/triage/SKILL.md:26-37` 定义了两类角色：两个类别角色 `bug`（有东西坏了）和 `enhancement`（新功能或改进），五个状态角色与映射表一致；`triage/SKILL.md:41` 要求每个完成分诊的 issue 恰好带一个类别角色和一个状态角色。`docs/engineering/triage.md:78` 因此建议用户自己一次性建好五个状态标签和两个类别标签。

`triage/SKILL.md:45` 定义的状态流转：无标签的 issue 通常先进 `needs-triage`，从那里流向 `needs-info`、`ready-for-agent`、`ready-for-human` 或 `wontfix`；报告人回复后 `needs-info` 回到 `needs-triage`；维护者随时可以覆盖。

### 3.4 domain.md 的领域文档消费规则

`skills/engineering/setup-matt-pocock-skills/domain.md`（52 行）定义的是"工程技能探索代码库时如何使用本仓库的领域文档"，写入目标是 `docs/agents/domain.md`。四节内容：

- `## 探索之前，先读这些`（第 5 到 11 行）：仓库根目录的 `GLOSSARY.md`；或者根目录的 `GLOSSARY-MAP.md`（如果存在），它指向每个上下文各自的 `GLOSSARY.md`，与当前主题相关的每一份都要读；`docs/adr/` 里涉及即将动手区域的 ADR（架构决策记录），多上下文仓库还要查 `src/<context>/docs/adr/` 里上下文范围内的决策。第 11 行是关键行为约束：以上任何文件不存在时默默继续，不要指出它们缺失，不要一上来就建议创建，`/domain-modeling` 技能（经由 `/grill-with-docs` 和 `/improve-codebase-architecture` 触达）会在术语或决策真正敲定时顺手创建它们。
- `## 文件结构`（第 13 到 39 行）：给出单上下文仓库和多上下文仓库两套目录树。单上下文是根目录 `GLOSSARY.md` 加 `docs/adr/`（示例文件名 `0001-event-sourced-orders.md`、`0002-postgres-for-write-model.md`）加 `src/`。多上下文是根目录 `GLOSSARY-MAP.md` 加 `docs/adr/`（系统级决策）加 `src/ordering/GLOSSARY.md` 与 `src/ordering/docs/adr/`（上下文内决策）加 `src/billing/` 同构。这两棵树的注释在源文件里是英文，并且用了箭头符号，教程引用时建议改写。
- `## 使用术语表里的词`（第 41 到 45 行）：当输出要给一个领域概念命名时（issue 标题、重构提案、假设、测试名），使用 `GLOSSARY.md` 里定义的词，不要漂移到术语表明确避开的同义词上。第 45 行给出诊断规则：你需要的概念还不在术语表里，这本身就是信号，要么你在发明项目不用的说法（重新考虑），要么存在真实的缺口（记下来交给 `/domain-modeling`）。
- `## 标出 ADR 冲突`（第 47 到 52 行）：输出和现有 ADR 矛盾时要明确指出，不要悄悄推翻，并给出引用块示例格式：`_与 ADR-0007（事件溯源订单）矛盾，但值得重新讨论，因为……_`。

`tdd` 是这份规则的软消费者：`skills/engineering/tdd/SKILL.md:10` 要求探索代码库时读 `GLOSSARY.md`（如果存在），让测试名和接口用词与项目的领域语言一致，并遵守要动区域里的 ADR。`triage/SKILL.md` 第 70 行附近的收集上下文步骤也要求用项目领域词表探索代码库、遵守该区域的 ADR。

### 3.5 硬依赖与软依赖：哪些技能必须先跑 setup

`.agents/adr/0001-explicit-setup-pointer-only-for-hard-dependencies.md` 是本仓库自己的一条 ADR，把技能分两类：

- 硬依赖（`to-tickets`、`to-spec`、`triage`）：正文包含一句显式说明，原文是 `… should have been provided to you; run /setup-matt-pocock-skills if not.`。缺少映射关系时输出是错的，不只是模糊。
- 软依赖（`diagnose`、`tdd`、`improve-codebase-architecture`）：只用含糊措辞提到"项目的领域词汇表"和"你要改动区域里的 ADR"。这些文档不存在时技能照常工作，输出只是没那么精炼。
- 这个区分的目的（第 10 行）：让软依赖技能保持低 token 消耗，也避免把 setup 指引照搬进它并不起作用的地方。

`docs/engineering/setup-matt-pocock-skills.md:94` 列出 setup 的邻居：`triage` 套用这里写下的标签词汇；`to-spec` 和 `to-tickets` 往这里点名的跟踪器发布内容；`wayfinder` 读同一份跟踪器文件的 "Wayfinding operations" 一节，学会地图和子工单怎么存；`domain-modeling` 之后会往 setup 记录的领域文档布局里填内容，它只在定下一个词或一个决定时才创建 `GLOSSARY.md` 和 ADR，所以设置完之后仓库里没有领域文档是正常的。
`docs/engineering/setup-matt-pocock-skills.md:94` 还写明 setup 的角色是工程流程的一次性设置，是其他一切默认存在的前提，不是链条里的一步。

### 3.6 tdd：mocking.md 与 tests.md 的分工，红绿循环在 SKILL.md 里的表述

三个文件是"主文件加两份参考"的结构，`skills/engineering/tdd/SKILL.md:16` 用一句话把两份参考挂上去：例子见 `tests.md`，mock（测试替身，用假对象顶替真实依赖）的使用准则见 `mocking.md`。

分工：

- `SKILL.md`（39 行）只放判断规则，不放代码：什么是好测试（第 14 行，测试通过公开接口验证行为不验证实现细节，代码可以全改测试不该跟着改，好测试读起来是一份规格说明）、接缝定义与事先约定规则（第 20 到 24 行）、四条反模式（第 30 到 33 行）、三条循环规则（第 37 到 39 行）。
- `tests.md`（78 行）放好坏测试的可执行示例代码，TypeScript。好测试一节给集成风格示例（第 5 到 15 行）和五条特征（第 17 到 24 行）：测的是用户和调用方关心的行为、只用公开 API、内部重构后依然成立、描述做什么不描述怎么做、每个测试一个逻辑断言。坏测试一节给三类反例：绑死实现细节的测试（第 27 到 46 行，含六条危险信号：mock 内部协作者、测私有方法、断言调用次数或顺序、行为没变重构却把测试弄坏、测试名描述怎么做、绕过接口从外部验证）、绕过接口验证的对照示例（第 47 到 61 行，`createUser saves to database` 对 `createUser makes user retrievable`）、同义反复的测试（第 63 到 77 行，`items.reduce(...)` 算出的期望值对字面量 `15`）。
- `mocking.md`（60 行）只管 mock 的边界与让代码容易 mock 的设计手法。该 mock 的四处（第 3 到 8 行）：外部 API（支付、邮件等）、数据库（有时可以，优先用测试库）、时间与随机数、文件系统（有时可以）。不要 mock 的三处（第 10 到 14 行）：你自己的类或模块、内部协作者、任何你控制得了的东西。设计手法两条：使用依赖注入，把外部依赖传进来不要在内部创建（第 20 到 35 行，对照 `processPayment(order, paymentClient)` 与内部 `new StripeClient(process.env.STRIPE_KEY)`）；优先用 SDK 风格接口不用万能 fetch 函数，为每个外部操作建专门的函数（第 37 到 53 行）。SDK 方式的四个后果（第 55 到 59 行）：每个 mock 只返回一种确定的数据形状、测试准备工作里没有条件逻辑、更容易看清一个测试用到了哪些端点、每个端点都有类型安全。
- 两者有交叉但侧重不同：`SKILL.md:32` 的 mock 漂移反模式讲的是 mock 返回值必须有独立事实来源（录制下来的响应、依赖方的文档或类型定义、契约测试），`mocking.md` 讲的是在哪里可以 mock 以及怎么把接口设计成容易 mock，`tests.md:40` 把"mock 内部协作者"列为危险信号。

红绿重构循环在 `SKILL.md` 里的确切表述：

- 第 8 行：TDD 就是先红后绿的循环（先写一个失败的测试，再写代码让它通过）。
- 第 37 行"先红后绿"：先写失败的测试，然后只写刚好让它通过的代码。不要预写未来的测试，不要加投机性的功能。
- 第 38 行"一次一个切片"：每轮循环是一个接缝、一个测试、一份最小实现。
- 第 39 行"重构不属于这个循环"：它属于评审阶段（见 `code-review` 技能），不属于先红后绿的实现循环。
- 第 33 行的横向切片反模式与纵向切片修法：先写完所有测试再写全部实现是横向切片，成批写的测试验证的是想象中的行为，测的是东西的形状不是面向用户的行为，测试对真实变化失去敏感，而且在理解实现之前就把测试结构定死了；改用纵向切片，一个测试然后一份实现如此重复，每个测试都是一颗曳光弹（tracer bullet，先打通一条最小路径、根据结果修正方向的试探）。
- 注意 frontmatter 的 description 里仍然写着"红-绿-重构"（red-green-refactor），而正文已经把重构移出循环。`docs/engineering/tdd.md:49-51` 给出解释：重构那一步在 2026 年 6 月被删掉，因为代理几乎从不执行那一步，也因为评审和实现分成两个会话效果更好；描述没跟着改；触发词与正文不一致这件事记录在 issue #589，还开着，所以 "red-green-refactor" 作为触发本技能的短语继续有效。`docs/engineering/tdd.md:71` 补充：`refactoring.md` 同一时间离开，重构现在是 `code-review` 的事，那个技能带着 Fowler 的坏味道基线；深模块和接口设计的指导内容进了 v1.0 的 `codebase-design`，做了泛化以便多个技能共享一套词汇。`docs/engineering/tdd.md:25` 记录前置条件：`codebase-design` 需要已安装，`tdd` 本身无状态，不写任何自己的文件。

### 3.7 retro 的机制

- 两阶段模型（`skills/engineering/retro/SKILL.md:29-35`）：所有工作都经过实现和评审两个阶段。实现代理的上下文压力最大，负责探索、写代码、调试失败；评审代理的上下文压力最小，收到一份 diff，不需要探索，通常也不需要写代码或调试。结论是执行编码规范应该是评审代理的职责，不是实现代理的。`docs/engineering/retro.md:27` 补一句：新规则永远不进 `AGENTS.md`，因为那个文件不管相不相关都会加载进每个会话的上下文窗口。
- 四类文件的用途（`skills/engineering/retro/SKILL.md:37-44`）：`CLAUDE.md` 和 `AGENTS.md` 会被推进每个代理的上下文窗口，使用要极度克制，通常只放指向其他文件的导航指针；`CODING_STANDARDS.md` 在评审阶段被读取，实现阶段不读，规范文件超过 1000 行时加入指向 docs 目录的导航指针；docs 文档当参考文件用，由其他文件指向它们，写新文档之前先找现有文档；Skills 技能用于文档（因为技能的 description 会进入代理的上下文窗口）和用户手动调用的命令，遵循 `writing-for-agents` 技能里的建议。
- `CODING_STANDARDS.md` 的来源（`docs/engineering/retro.md:53-55`）：没有任何技能附带这个文件，会话第一次发现一条给评审者的判断题规则时 retro 会提出创建它，用户接受之后 `code-review` 会读它。
- 机械性违规与判断题的分界（`docs/engineering/retro.md:29`）：写任何规则之前先给违规分类，机械性违规（禁用的 API、import 的形状、文件位置规则）配一个确定性检查，因为检查能失败而标准文件里的一句话不会失败；只有 linter 没法执行的真正判断题才写成文字；仓库完全没有任何护栏时把这本身作为一项发现报出来。
- 发现落到哪里的对照表在 `docs/engineering/retro.md:17-25`，七行分别对应导航指针、自动化检查、`CODING_STANDARDS.md` 里给评审代理的规则、把 `AGENTS.md` 或 `CLAUDE.md` 里的引导内容挪出去、精简或换掉昂贵工具、删掉引导文件里的空操作、放宽代理的信息访问（把开发服务器日志同时写进一个文件、给某个服务只读权限）。
- 位置（`docs/engineering/retro.md:70-79`）：retro 是主链的最后一步，链条顺序是 grill-with-docs、to-spec、to-tickets、implement、code-review、retro（源文件里用箭头连接，原文见 `docs/engineering/retro.md:73`）。在一次值得学习的构建之后跑它，在同一个会话里或者指向那个会话的日志；构建很顺时可以跳过。`code-review` 是 retro 最常调优的那个评审代理，`writing-for-agents` 为 retro 提议的每个引导文件和技能定下写作风格，retro 开工前先加载它。
- 与 `improve-codebase-architecture` 的区别（`docs/engineering/retro.md:57-59`）：输入不同，后者只需要代码、找的是代码的结构改进，retro 需要一段会话历史、改进的是代理干活的环境不是代码，两个都用，谁也不能替代谁。
- 已承认的弱点（`docs/engineering/retro.md:37-43`）：它不会审计上个月提议的那些 lint 规则、钩子或 CI 任务，修剪检查项仍然是用户自己的事，一条规则在好代码上不停触发就是该删它的信号；每个候选都必须出自会话自己的记录，凡是追溯不到具体时刻的候选要丢弃；严重度排序也当初稿看，因为一个安静但昂贵的错误可能排在一个吵闹但便宜的错误后面。
- 会话过长时的处理（`docs/engineering/retro.md:45-47`）：默认评审当前会话，那是最好的情况因为挣扎还在上下文窗口里；如果会话已经移出高效区，就清空它，然后让一个新的 `/retro` 指向会话日志里的上一个会话。
- retro 不是记忆系统（`docs/engineering/retro.md:51`）：它不存储发生过什么，它改变环境让那个错误没法再发生。往 `CLAUDE.md` 里加一行通常不该做，因为那一行会加载进每个会话、稀释文件里其他所有内容的权重、并随代码变化过时。

### 3.8 docs/engineering 三篇与 SKILL.md 的关系与内容差异

关系由 `.agents/writing-docs.md` 定义：

- `writing-docs.md:3`：文档页面向人，不是技能本身，也不是 `SKILL.md` 的副本。
- `writing-docs.md:5`：这些技能大多是用户调用的，代理永远不会替你自动触发，所以你自己就是那个必须记住它们存在、记住何时该用的索引，这份记忆就是认知负担，文档页的职责是减轻它。
- `writing-docs.md:74`：文档页解释为什么不解释过程，绝不复述 `SKILL.md` 的步骤，也不大段倾倒模板。
- `writing-docs.md:9`：因为页面发布在 aihero.dev 上，所有链接都用绝对地址，指向另一个技能用 `https://aihero.dev/skills-<name>`，指向仓库内文件用完整的 GitHub 地址。这解释了三篇文档里为什么全是外部链接而没有仓库相对链接。
- 固定骨架三节（`writing-docs.md:15`）：`## What it does`、`## When to reach for it`、`## Where it fits`，中文版对应 `## 它的功能`、`## 什么时候用它`、`## 它在体系中的位置`。可选节 `## Prerequisites`（中文版 `## 前置条件`）只写这个技能自己需要的内容。

内容差异逐篇：

- `docs/engineering/retro.md`（82 行）比 `SKILL.md`（45 行）多出的内容：`## 发现落到哪里` 的七行对照表（第 17 到 25 行）、`## 常见问题` 六问（第 31 到 59 行，含"它自己写 lint 规则还是等你点头"、"这会不会永远堆积 lint 规则"、"它会不会为了填满类别编造泛泛的建议"、"我的会话很长现在就跑还是开新的"、"代理反复犯同一个错误我该往 CLAUDE.md 里加一行吗"、"我的配置里提到 CODING_STANDARDS.md 但我没有这个文件"、"它和 improve-codebase-architecture 有什么区别"）、`## 正常工作的表现` 四条（第 63 到 66 行）、`## 它在体系中的位置` 的链条图与邻居说明（第 70 到 81 行）。`SKILL.md` 比文档页多出的内容：第 1 步调用 `writing-for-agents` 的动作、七类改进候选的完整判定条件与"_适用时机_"、`## 参考` 里的两阶段说明与四类文件用途。
- `docs/engineering/setup-matt-pocock-skills.md`（95 行）比 `SKILL.md`（123 行）多出的内容：`## 前置条件` 的产出物表（第 17 到 26 行）、三个决定的汇总表（第 32 到 36 行）、跟踪器选项表（第 40 到 45 行）、`## 常见问题` 七问（第 53 到 82 行，含"我必须用 GitHub 吗"、"更新技能之后我需要重跑它吗"、"它写了 CLAUDE.md 但我用的是 Codex"、"它没有创建我的 triage 标签"、"我能在这里配置其他技能的行为吗"、"我能把配置放在 ~/.claude 里吗"、"用一个技能来配置其他技能不奇怪吗"）、`## 正常工作的表现` 五条（第 86 到 90 行）、`## 它在体系中的位置`（第 94 行）。`SKILL.md` 比文档页多出的内容：五步流程的全部操作细节、探索阶段要读的文件清单、A B C 三部分的提问原文、`## Agent skills` 块的 markdown 原文、五个种子模板的链接。
- `docs/engineering/tdd.md`（95 行）比 `SKILL.md`（39 行）多出的内容：处境分诊表（第 15 到 19 行）、公开缺口说明与 issue #746（第 21 行）、`## 前置条件`（第 25 行）、三个词的展开解释与 2026 年 6 月删掉重构阶段的记录（第 31 到 35 行）、三种反模式对照表（第 39 到 43 行）、`## 常见问题` 六问（第 49 到 75 行，含 issue #589、#607、#129 的编号与"还开着"的状态）、`## 正常工作的表现` 六条（第 79 到 84 行）、`## 它在体系中的位置`（第 88 到 94 行）。`SKILL.md` 比文档页多出的内容：接缝的完整规则与要问的原话、调用 `codebase-design` 拿词汇表的指令、`tests.md` 与 `mocking.md` 的入口链接、四条反模式的完整判定描述。
- 文档页里有 issue 编号、版本历史、用户原话引用、已知缺口；`SKILL.md` 里没有任何 issue 编号和版本历史。教程要讲"为什么这样设计"时取文档页，要讲"具体怎么做"时取 `SKILL.md`。

### 3.9 技能之间的引用与配合关系

- setup 与 triage：setup 的 B 部分只在 `triage` 已安装时才跑（`skills/engineering/setup-matt-pocock-skills/SKILL.md:53`），产出 `docs/agents/triage-labels.md`；`triage` 反过来把五个角色名当规范名，实际标签字符串靠这份映射（`skills/engineering/triage/SKILL.md:43`），映射缺失时告诉用户运行 `/setup-matt-pocock-skills`。GitHub 与 GitLab 模板里的 PR 开关由 `triage` 读取（`issue-tracker-github.md:23`、`issue-tracker-gitlab.md:19`、`triage/SKILL.md:11`）。
- setup 与 wayfinder：三份跟踪器模板各有 `## 寻路操作` 一节，专为 `/wayfinder` 写（`issue-tracker-github.md:41-50`、`issue-tracker-gitlab.md:37-46`、`issue-tracker-local.md:21-30`）。`wayfinder/SKILL.md:25` 说明：地图、子工单、阻塞关系和前沿查询具体存放在哪里因跟踪器而异，要查阅跟踪器文档的 "Wayfinding operations" 一节，如果没有提供任何跟踪器默认使用 local-markdown 跟踪器。`docs/engineering/wayfinder.md:25` 说明 wayfinder 通过 `CLAUDE.md` 或 `AGENTS.md` 里的指针找到那份文档。
- setup 与 to-spec、to-tickets、implement、code-review、implement-spec：`to-spec/SKILL.md:9` 和 `to-tickets/SKILL.md:11` 要求 issue 跟踪器和分诊标签词表已经提供，否则让用户运行 `/setup-matt-pocock-skills`；`to-tickets/SKILL.md:60` 说明怎么发取决于 setup 配置的跟踪器，两种方式下工单内容相同只是阻塞边的形态不同；`code-review/SKILL.md:13` 和 `implement-spec/SKILL.md:9` 也各带一句同样的提示；`implement/SKILL.md:9` 说如果用户传了工单引用就从 issue 跟踪器把它取回来。
- setup 与 domain-modeling、grill-with-docs、improve-codebase-architecture：setup 只记录领域文档布局，不创建 `GLOSSARY.md` 和 ADR；创建由 `/domain-modeling` 在术语或决策真正敲定时完成，触达路径是 `/grill-with-docs` 和 `/improve-codebase-architecture`（`skills/engineering/setup-matt-pocock-skills/domain.md:11`、`docs/engineering/setup-matt-pocock-skills.md:94`）。
- setup 与 pr：GitLab 场景下 `### Issue tracker` 摘要末尾要加一句"用 `pr` 技能编写合并请求（MR）描述。"（`skills/engineering/setup-matt-pocock-skills/SKILL.md:104`）。
- tdd 与 implement：`skills/engineering/implement/SKILL.md:11` 原文是"尽可能在事先商定的接缝处，调用 Skill 工具并传入 "tdd"。"，第 13 行要求定期跑类型检查、定期跑单个测试文件、结束时把完整测试套件跑一遍，第 15 行提交到当前分支，第 17 行调用 `code-review` 评审本次会话里做的全部提交。注意 `implement/SKILL.md:4` 带 `disable-model-invocation: true`，而 `tdd` 没有，所以 implement 可以通过 Skill 工具调 tdd，反过来不行。`docs/engineering/tdd.md:65-67` 明确：`/tdd` 不能替代 `/implement`，`/tdd` 记录的是方法论，`/implement` 是一个简单的工作、反馈、提交循环，是课程里 `/do-work` 的直接替代；课程里单一的 `/do-work` 步骤现在拆到了 `/implement`、`/tdd` 和 `/code-review` 三个技能里；对着一张工单该跑哪个，答案几乎总是 `/implement`。
- tdd 与 to-spec、code-review、codebase-design：`docs/engineering/tdd.md:35` 说明在完整链条里接缝在更早的 `to-spec` 阶段商定，原文引用是"`/tdd` 被告知只在事先商定的测试接缝上工作，`/code-review` 检查是否只用了商定过的测试接缝。"，单独调用时 `tdd` 直接问你。`docs/engineering/tdd.md:94` 说明 `code-review` 事后检查是否只用了商定过的接缝，并接手 `tdd` 不再做的重构；`codebase-design` 是 `tdd` 使用的接缝和深模块词汇的共享来源。
- tdd 的无状态特性：`docs/engineering/tdd.md:25` 写明本技能无状态，不写任何自己的文件。对比之下 setup 是有状态的，它写四个文件。
- retro 与 writing-for-agents、code-review：`skills/engineering/retro/SKILL.md:11` 第 1 步就调用 `writing-for-agents`；`docs/engineering/retro.md:78` 说明 `code-review` 是 retro 最常调优的评审代理，新的编码标准要放到它的标准维度会读到的地方。
- 全局路由：三篇文档页结尾都指向 `ask-matt`（`docs/engineering/retro.md:81`、`docs/engineering/setup-matt-pocock-skills.md:94`、`docs/engineering/tdd.md:94`），拿不准当前处境该用哪个技能时由它在整套技能之上做路由。`skills/engineering/ask-matt/SKILL.md:97` 里 setup 的条目原文是："**`/setup-matt-pocock-skills`**：在跑第一个工程流程之前运行，配置其他技能假定的 issue 跟踪器、分诊标签和文档布局。自定义 issue 跟踪器也支持。"
- `docs/engineering/ask-matt.md:57` 记录了一个已知缺陷：路由器带你走的大部分技能都设置了 `disable-model-invocation: true`，意思是 harness（运行代理的工具环境）不会把它们放进注入代理上下文的技能清单里，代理把那份清单当成全集于是报告这些技能缺失；插件的二十七个技能里有十六个带这个标记；`.claude-plugin/plugin.json` 才是"装了什么"的权威来源。本批三个技能都在 `.claude-plugin/plugin.json` 里注册，例如第 27 行是 `"./skills/engineering/setup-matt-pocock-skills"`。

### 3.10 中文版里已核实的不一致点（教程必须提醒读者）

以下每一条都有两边原文可查，不是推测：

1. 寻路一节的中英名称对不上。`skills/engineering/wayfinder/SKILL.md:25` 让代理"查阅跟踪器文档的 "Wayfinding operations" 一节"，而中文版的三份跟踪器模板里这一节的标题是 `## 寻路操作`（`issue-tracker-github.md:41`、`issue-tracker-gitlab.md:37`、`issue-tracker-local.md:21`）。`docs/engineering/wayfinder.md:25` 和 `CHANGELOG.md:301`、`CHANGELOG.md:321` 也用英文名。后果是：按名称精确匹配小节的代理可能找不到这一节。教程在讲 wayfinder 与 setup 的配合时要说明这两个名字指同一节。
2. 创建标签这件事，`SKILL.md` 与文档页说法相反。`skills/engineering/setup-matt-pocock-skills/SKILL.md:108` 写"B 部分在 GitHub 或 GitLab 上跑过时，为跟踪器缺少的每个已配置标签执行创建（`gh label create` / `glab label create`）"。`docs/engineering/setup-matt-pocock-skills.md:67` 写"它本来就不创建。……它不会运行 `gh label create`"，并说这被不止一次报成缺陷。`docs/engineering/triage.md:78` 也把它列为已知未修复缺陷（#616），建议用户用 `gh label create` 或跟踪器界面自己一次性建好五个状态标签和两个类别标签。教程应说明：代理实际执行的是 `SKILL.md` 的指令，文档页描述的是历史行为加已知缺陷，读者若发现标签没被创建就手工建。
3. `tdd` 的 description 与正文不一致。`skills/engineering/tdd/SKILL.md:3` 的 description 含"红-绿-重构"，第 39 行正文写"重构不属于这个循环"。原因与状态见 `docs/engineering/tdd.md:49-51`（issue #589，还开着）。
4. `setup` 的 description 说"五个标准 triage 角色"（`SKILL.md:3`、`SKILL.md:11`），而 `triage` 实际使用七个标签：五个状态角色加两个类别角色 `bug`、`enhancement`（`skills/engineering/triage/SKILL.md:26-37`）。setup 产出的 `triage-labels.md` 只映射五个状态角色（`skills/engineering/setup-matt-pocock-skills/triage-labels.md:5-11`）。
5. setup 写入 `CLAUDE.md` 或 `AGENTS.md` 的 `## Agent skills` 块正文是英文（`skills/engineering/setup-matt-pocock-skills/SKILL.md:88-102`），中文版没有翻译这块模板。教程展示产出示例时应原样引用，不要改写成中文，否则与实际文件不符。
6. `wayfinder:map` 和 `wayfinder:<type>` 标签不由 setup 创建。`docs/engineering/setup-matt-pocock-skills.md:70` 原文：本技能也不创建 wayfinder 的 `wayfinder:map` 和 `wayfinder:<type>` 标签，而 `gh issue create --label <missing>` 会失败而不是创建标签，在 GitHub 仓库上第一次跑 wayfinder 之前手工建好它们。
7. `CLAUDE.md` 与 Codex 的错配是已知开放缺口。`docs/engineering/setup-matt-pocock-skills.md:63`：文件选择规则检查的是哪个文件存在，不是哪个 harness 在运行；在留着 Claude Code 时代 `CLAUDE.md` 的仓库里，技能会把 `## Agent skills` 区块写进一个 Codex 从不读的文件。两个绕法：手工把区块挪到 `AGENTS.md`，或者把 `AGENTS.md` 当作正本、让 `CLAUDE.md` 只留一行指向它。
8. 更新技能后要不要重跑 setup，两处说法不同。`skills/engineering/setup-matt-pocock-skills/SKILL.md:122` 说只有想更换 issue 跟踪器或从头再来时才需要重跑；`docs/engineering/setup-matt-pocock-skills.md:59` 说 v1.1 之后的直接答案是需要重跑，因为种子模板在版本之间会变，旧版本产出的 `docs/agents/issue-tracker.md` 可能和现在读它的技能对不上，并给出判断标准：如果某个下游技能做的事和文档描述的不一样就重跑 setup。`CHANGELOG.md:15` 和 `docs/engineering/to-tickets.md:65` 各有一次要求用户重跑 setup 刷新模板的实际记录。

---

## 四、原始术语直白清单

以下每条给出源码里的原始写法、出现路径、一句大白话解释。

- `name`：技能标识名，写在 `SKILL.md` 的 frontmatter 里，也是斜杠命令名。本批三个是 `retro`、`setup-matt-pocock-skills`、`tdd`（各自 `SKILL.md:2`）。
- `description`：frontmatter 里的一行说明。用户调用技能时给人看，模型调用技能时给模型看并用于自动触发（`.agents/invocation.md:5-6`）。
- `disable-model-invocation: true`：Claude Code 侧的开关，设了之后只有人输入斜杠命令才能触发这个技能（`.agents/invocation.md:5`）。
- frontmatter：文件头部用 `---` 包围的 YAML 配置区（`.agents/invocation.md:5` 的括号解释原文）。
- `agents/openai.yaml`：每个 `SKILL.md` 旁边的 Codex 界面元数据文件，含 `interface.display_name`、`interface.short_description`，用户调用技能还含 `policy.allow_implicit_invocation: false`（`.agents/invocation.md:10`）。
- `allow_implicit_invocation: false`：Codex 侧与 `disable-model-invocation: true` 配对的开关，让 Codex 把该技能排除在隐式调用之外，显式调用仍然有效（`CHANGELOG.md:138`）。
- steering file（引导文件）：用来引导代理行为的文件（`skills/engineering/retro/SKILL.md:11` 的括号解释原文）。
- guardrail（防护栏）：自动拦错的机制；既没有 pre-commit 钩子，也没有跑 lint、类型检查、测试命令的 CI 任务，就算没有防护栏（`skills/engineering/retro/SKILL.md:18` 的括号解释原文）。
- lint：代码检查（`skills/engineering/retro/SKILL.md:18` 的括号解释原文）。
- pre-commit 钩子：提交前自动运行的检查脚本（`skills/engineering/retro/SKILL.md:18`、`docs/engineering/retro.md:20`）。
- CI 任务：持续集成里跑的自动检查作业（`skills/engineering/retro/SKILL.md:18`）。
- `CODING_STANDARDS.md`：评审阶段被读取、实现阶段不读的编码规范文件；没有任何技能附带它，由 retro 在第一次发现判断题规则时提出创建（`skills/engineering/retro/SKILL.md:42`、`docs/engineering/retro.md:53-55`）。
- `CLAUDE.md` 与 `AGENTS.md`：会被推进在这个仓库里工作的每个代理的上下文窗口的文件，使用要极度克制，通常只放导航指针（`skills/engineering/retro/SKILL.md:41`）。
- 上下文压力：一个代理在当前会话里需要同时持有的信息量。实现代理上下文压力最大，评审代理最小（`skills/engineering/retro/SKILL.md:31-33`）。
- 上下文窗口：代理一次能读到的内容范围（`docs/engineering/retro.md:27`）。
- tee（分流保存）：把开发服务器的日志同时写进一个文件，让代理能读到（`skills/engineering/retro/SKILL.md:23`、`docs/engineering/retro.md:25`）。
- MCP：模型上下文协议，让代理连接外部工具和数据（`docs/engineering/setup-matt-pocock-skills.md:49` 的括号解释原文）。
- harness：运行代理的工具环境（`docs/engineering/setup-matt-pocock-skills.md:63` 的括号解释原文）。
- issue 跟踪器：这个仓库的 issue 存放地，`to-tickets`、`triage`、`to-spec` 这些技能要读写它（`skills/engineering/setup-matt-pocock-skills/SKILL.md:40` 的解释原文）。
- triage（分诊）：给问题单分类定级（`README.md:115` 的括号解释原文），流程定义在 `skills/engineering/triage/SKILL.md`。
- AFK 代理：人不在场时自动运行的代理（`skills/engineering/setup-matt-pocock-skills/triage-labels.md:9` 的括号解释原文；`skills/engineering/triage/SKILL.md:35` 写作"AFK 指无人盯着、自主运行的代理"）。
- bounded context（限界上下文）：一套领域术语和规则适用的边界，绝大多数仓库只有一个（`skills/engineering/setup-matt-pocock-skills/SKILL.md:30` 的括号解释原文）。
- DDD：领域驱动设计（`skills/engineering/setup-matt-pocock-skills/SKILL.md:30`）。
- `GLOSSARY.md`：仓库根目录的领域术语表。1.3.0 之前叫 `CONTEXT.md`（`docs/engineering/domain-modeling.md:61`、`CHANGELOG.md:75`）。
- `GLOSSARY-MAP.md`：多上下文仓库根目录的索引文件，指向每个上下文各自的 `GLOSSARY.md`（`skills/engineering/setup-matt-pocock-skills/domain.md:8`）。
- ADR：架构决策记录（`skills/engineering/setup-matt-pocock-skills/domain.md:9`、`skills/engineering/tdd/SKILL.md:10` 的括号解释原文）。
- `docs/agents/`：setup 的产出目录，放 `issue-tracker.md`、`domain.md`、`triage-labels.md`（`docs/engineering/setup-matt-pocock-skills.md:19-24`）。
- `.scratch/`：本地 Markdown issue 跟踪器的根目录，一个功能一个子目录（`skills/engineering/setup-matt-pocock-skills/issue-tracker-local.md:3-7`）。
- `## Agent skills` 块：setup 写进 `CLAUDE.md` 或 `AGENTS.md` 的小节，含三个子块 `### Issue tracker`、`### Triage labels`、`### Domain docs`，每个子块一行摘要加一个文件指针（`skills/engineering/setup-matt-pocock-skills/SKILL.md:88-102`）。
- 种子模板：技能目录里作为写入起点的文件，本批五个是 `issue-tracker-github.md`、`issue-tracker-gitlab.md`、`issue-tracker-local.md`、`triage-labels.md`、`domain.md`（`skills/engineering/setup-matt-pocock-skills/SKILL.md:110-116`）。
- `gh`：GitHub 官方命令行工具（`skills/engineering/setup-matt-pocock-skills/issue-tracker-github.md:3`）。
- `glab`：GitLab 官方命令行工具（`skills/engineering/setup-matt-pocock-skills/issue-tracker-gitlab.md:3`）。
- heredoc：here-document 的缩写，一种把多行文本直接传给命令的 shell 写法（`issue-tracker-github.md:7` 与 `issue-tracker-gitlab.md:7` 的括号解释原文）。
- PR（pull request）与 MR（merge request，合并请求）：GitHub 叫 PR，GitLab 叫 MR（`issue-tracker-gitlab.md:13` 的括号解释原文）。
- fork（派生仓库）：从别人仓库复制出来的仓库；在 fork 里 `gh` 可能默认指向上游父仓库（`issue-tracker-github.md:19` 的括号解释原文）。
- sub-issue（子 issue）：GitHub 原生的父子 issue 关系，需要 `gh` 2.94 及以上（`issue-tracker-github.md:10`）。
- 阻塞关系（Blocking）与 blocked-by：issue 之间的依赖边，所有阻塞方都关闭后这张票解除阻塞（`issue-tracker-github.md:11`、`issue-tracker-gitlab.md:43`、`issue-tracker-local.md:27`）。
- 数据库 id：GitHub issue 的内部数字 id，用 `gh api repos/<owner>/<repo>/issues/<n> --jq .id` 取，不是 `#number` 也不是 `node_id`（`issue-tracker-github.md:11`）。
- 地图（map）与子工单：`/wayfinder` 用的两个概念，地图承载 Notes、Decisions-so-far、Fog 三部分，子工单挂在地图下（`issue-tracker-github.md:43-46`）。
- `wayfinder:map` 与 `wayfinder:<type>`：wayfinder 用的标签，type 取 `research`、`prototype`、`grilling`、`task`（`issue-tracker-github.md:45-46`）。
- 前沿查询（frontier）：列出未办结、未阻塞、未认领的工单并按顺序取第一个（`issue-tracker-github.md:48`、`issue-tracker-local.md:28`）。
- 认领（claim）：把工单指派给自己，本地跟踪器是把 `Status:` 设为 `claimed`（`issue-tracker-local.md:29`、`issue-tracker-github.md:49`）。
- 办结（resolve）：写出答案并关闭工单，本地跟踪器是把 `Status:` 设为 `resolved`（`issue-tracker-local.md:30`）。
- TDD：测试驱动开发，先写一个失败的测试再写代码让它通过（`skills/engineering/tdd/SKILL.md:3`、`SKILL.md:8`）。
- red-green-refactor（红-绿-重构）：`tdd` 的 description 里的触发短语；正文已把重构移出循环，归 `code-review`（`skills/engineering/tdd/SKILL.md:3`、`SKILL.md:39`、`docs/engineering/tdd.md:49-51`）。
- seam（接缝）：进行测试的公开边界，在这个接口上能观察行为而不用伸到内部（`skills/engineering/tdd/SKILL.md:20` 的解释原文）。
- mock（测试替身）：用假对象顶替真实依赖（`skills/engineering/tdd/SKILL.md:16` 的括号解释原文）。
- 依赖注入：把外部依赖传进来，不在函数内部创建（`skills/engineering/tdd/mocking.md:20-22`）。
- SDK 风格接口：为每个外部操作建专门的函数，而不是一个带条件逻辑的通用 fetch 函数（`skills/engineering/tdd/mocking.md:37-39`）。
- tracer bullet（曳光弹）：先打通一条最小路径、根据结果修正方向的试探（`skills/engineering/tdd/SKILL.md:33` 的括号解释原文）；`docs/engineering/tdd.md:33` 的解释是"窄而完整、能从头到尾打通一条路径的切片"。
- vertical slice（纵向切片）与横向切片：纵向是一个测试然后一份实现如此重复；横向是先写完所有测试再写全部实现（`skills/engineering/tdd/SKILL.md:33`、`docs/engineering/tdd.md:33`）。
- 同义反复：断言里的期望值按代码的算法重新算了一遍，这种测试天生通过（`skills/engineering/tdd/SKILL.md:31`、`tests.md:63`）。
- mock 漂移：边界上的 mock 返回、抛出或写入了真实依赖根本不会有的东西，测试对着不存在的行为通过了（`skills/engineering/tdd/SKILL.md:32`）。
- 绑死实现：mock 内部协作者、测私有方法、或从旁路验证；识别特征是行为没变、重构却把测试弄坏了（`skills/engineering/tdd/SKILL.md:30`）。
- Skill 工具：代理用来调用另一个技能的工具，写法是"用 Skill 工具调用 `xxx`"或"调用 Skill 工具并传入 "xxx""（`skills/engineering/retro/SKILL.md:11`、`skills/engineering/tdd/SKILL.md:26`、`skills/engineering/implement/SKILL.md:11`）。
- 无状态（stateless）：技能不写任何自己的文件（`docs/engineering/tdd.md:25`）。
- 硬依赖与软依赖：本仓库自己的分类，硬依赖技能缺配置就输出错误结果，软依赖技能缺配置只是输出不够精炼（`.agents/adr/0001-explicit-setup-pointer-only-for-hard-dependencies.md:5-8`）。
- 文档页：`docs/<bucket>/<skill-name>.md`，面向人，发布在 `https://aihero.dev/skills-<skill-name>`，不是 `SKILL.md` 的副本（`.agents/writing-docs.md:3`）。
- 主链：`grill-with-docs`、`to-spec`、`to-tickets`、`implement`、`code-review`、`retro` 六个技能依次执行组成的流程（`docs/engineering/retro.md:73`、`docs/engineering/tdd.md:91`、`.agents/writing-docs.md:66`）。
- `ask-matt`：在整套技能之上做路由的技能，三篇文档页结尾都指向它（`docs/engineering/retro.md:81`、`docs/engineering/setup-matt-pocock-skills.md:94`、`docs/engineering/tdd.md:94`）。
- `.claude-plugin/plugin.json`：插件的技能注册清单，是"装了什么"的权威来源（`docs/engineering/ask-matt.md:57`，本批 setup 的注册行是该文件第 27 行）。
