# 事实笔记：skills_engineering_b 批次

分析对象仓库根目录：`workspace/output/mattpocock-skills-zh`。本文件内所有相对路径都以该目录为基准。
本批覆盖 6 个工程技能：implement、implement-spec、improve-codebase-architecture、pr、prototype、research，以及 `docs/engineering/` 下对应的 6 篇文档页。

## 一、模块定位与入口

### 1.1 六个技能的目录构成（逐一核实）

- `skills/engineering/implement/`：`SKILL.md` 加 `agents/openai.yaml`，无其他附属文件。
- `skills/engineering/implement-spec/`：`SKILL.md` 加 `agents/openai.yaml`，无其他附属文件。
- `skills/engineering/improve-codebase-architecture/`：`SKILL.md`、`HTML-REPORT.md`、`agents/openai.yaml`。
- `skills/engineering/pr/`：`SKILL.md`、`CREDITS.md`、`agents/openai.yaml`。
- `skills/engineering/prototype/`：`SKILL.md`、`LOGIC.md`、`UI.md`、`agents/openai.yaml`。
- `skills/engineering/research/`：`SKILL.md` 加 `agents/openai.yaml`，无其他附属文件。

### 1.2 frontmatter 原文与调用方式分类

调用方式机制的仓库级规定在 `.agents/invocation.md`：用户调用的技能在 frontmatter（文件头部用 `---` 包围的 YAML 配置区）里设 `disable-model-invocation: true`（Claude Code 用），并在 `agents/openai.yaml` 里设 `policy.allow_implicit_invocation: false`（Codex 用），只有人输入名字才能触发，其他技能也不能调用它；模型调用的技能两处都不写，模型和用户都能触发，`description` 里保留丰富的触发措辞。

本批六个技能的实际情况：

| 技能 | name 原文 | description 原文 | 调用方式 | 依据 |
| --- | --- | --- | --- | --- |
| implement | `implement` | "根据一份规格或一组工单，实现其中描述的一项工作。" | 用户调用（frontmatter 有 `disable-model-invocation: true`，yaml 有 `policy.allow_implicit_invocation: false`） | `skills/engineering/implement/SKILL.md` 第 1 至 5 行；`skills/engineering/implement/agents/openai.yaml` |
| implement-spec | `implement-spec` | "把 /to-spec 和 /to-tickets 的产出实现成代码。" | 用户调用（同上两处配置） | `skills/engineering/implement-spec/SKILL.md` 第 1 至 5 行；同目录 `agents/openai.yaml` |
| improve-codebase-architecture | `improve-codebase-architecture` | 扫描代码库，找出可以"做深"的机会，用可视化 HTML 报告呈现，然后针对你选中的那一项层层追问、把它敲定。 | 用户调用（同上两处配置） | `skills/engineering/improve-codebase-architecture/SKILL.md` 第 1 至 5 行；同目录 `agents/openai.yaml` |
| pr | `pr` | "在编写 PR 正文时使用。" | 模型调用（frontmatter 无 `disable-model-invocation`，yaml 无 `policy` 块），另带 `metadata.credits` 块 | `skills/engineering/pr/SKILL.md` 第 1 至 10 行；`skills/engineering/pr/agents/openai.yaml` |
| prototype | `prototype` | 构建一次性原型来回答一个设计问题。当用户想验证某个状态模型或逻辑是否靠谱，或想探索 UI 应该长什么样时使用。 | 模型调用（yaml 无 `policy` 块） | `skills/engineering/prototype/SKILL.md` 第 1 至 4 行；同目录 `agents/openai.yaml` |
| research | `research` | 针对高可信度的一手来源调查问题，把结论写成仓库里的一个 Markdown 文件。当用户想调研一个主题、收集文档或 API 事实，或想把查阅资料的工作交给后台代理时使用。 | 模型调用（yaml 无 `policy` 块） | `skills/engineering/research/SKILL.md` 第 1 至 4 行；同目录 `agents/openai.yaml` |

分组与 `skills/engineering/README.md` 一致：improve-codebase-architecture、implement、implement-spec 列在"用户调用"小节（第 12、16、17 行），prototype、research、pr 列在"模型调用"小节（第 25、28、33 行）。

### 1.3 agents/openai.yaml 的内容与作用

作用规定在 `.agents/invocation.md` 第 10 行：每个技能在 `SKILL.md` 旁边带一个 `agents/openai.yaml`，存放 Codex 的界面元数据，即供技能选择器使用的 `interface.display_name` 和 `interface.short_description`，用户调用的技能再加上与 `disable-model-invocation` 配对的 `policy.allow_implicit_invocation: false`；两边必须保持同步，一个技能在两个宿主环境里要么都是用户调用，要么都不是。

六个 yaml 的原文内容（注意 `display_name` 和 `short_description` 在中文版仓库里保留英文原样）：

- `skills/engineering/implement/agents/openai.yaml`：`display_name: "Implement"`，`short_description: "Build work from a spec or tickets"`，`policy.allow_implicit_invocation: false`。
- `skills/engineering/implement-spec/agents/openai.yaml`：`display_name: "Implement Spec"`，`short_description: "Implement the result of /to-spec and /to-tickets in code."`，`policy.allow_implicit_invocation: false`。
- `skills/engineering/improve-codebase-architecture/agents/openai.yaml`：`display_name: "Improve Codebase Architecture"`，`short_description: "Find and grill architecture improvements"`，`policy.allow_implicit_invocation: false`。
- `skills/engineering/pr/agents/openai.yaml`：`display_name: "PR"`，`short_description: "Write a PR body that's fast to review"`，无 `policy` 块。
- `skills/engineering/prototype/agents/openai.yaml`：`display_name: "Prototype"`，`short_description: "Prototype to answer a design question"`，无 `policy` 块。
- `skills/engineering/research/agents/openai.yaml`：`display_name: "Research"`，`short_description: "Research from high-trust sources"`，无 `policy` 块。

### 1.4 docs/engineering 文档页的定位

仓库级规定在 `AGENTS.md` 第 17 行：`engineering/` 和 `productivity/` 下的技能还有一个面向人的文档页，位于 `docs/<bucket>/<skill-name>.md`，docs 目录树与 `skills/` 下这两个分类目录一一对应；发布后的 URL 一律是 `https://aihero.dev/skills-<skill-name>`；完成的文档页带有四个小节（英文原名 What it does、When to reach for it、Common questions、It's working if）。

本批 6 篇文档页：`docs/engineering/implement.md`、`docs/engineering/implement-spec.md`、`docs/engineering/improve-codebase-architecture.md`、`docs/engineering/pr.md`、`docs/engineering/prototype.md`、`docs/engineering/research.md`。中文版实际小节结构为："它的功能"、"什么时候用它"、部分篇目另有"前置条件"或专题小节、"常见问题"、"正常工作的表现"、"它在体系中的位置"。

## 二、具体用法

### 2.1 implement（来源：`skills/engineering/implement/SKILL.md`、`docs/engineering/implement.md`）

- 调用命令：用户自己输入 `/implement`。文档第 9 行明确：代理不会主动使用它，它发布时带着 `disable-model-invocation: true`，所以其他技能也不能调用它；ask-matt 或 to-tickets 说"然后对每张工单跑 `/implement`"是对人的指示，不是代理会擅自做的事。
- 传参形式：文档第 15 行给出 `/implement #42`（跟踪器上的一张工单，一个会话一张工单，工单之间清空上下文）；第 73 行说明传 issue 的 URL 或 `owner/repo#2` 能彻底消除编号歧义。
- 选型表（文档第 13 至 21 行，原样归纳）：工作在跟踪器工单上用 `/implement #42`；规格还没拆且跨多会话，先 to-tickets 再每张工单跑 `/implement`；规格规模小，`/implement` 直接对着规格跑；计划只存在于刚进行的对话里且规模小，就地 `/implement`；还没写到任何地方，用 grill-with-docs（没有代码库用 grill-me）；只想测试先行一个具体行为，直接 tdd；已经建好想让人检查，直接 code-review。
- 前置条件（文档第 27 至 29 行）：它提交到你所在的分支，不建分支也不问，开工前确认分支正确；如果工单来自 to-tickets，那么 setup-matt-pocock-skills 已经配置了跟踪器，code-review 收尾时读同一份配置找源头规格。
- 不该用的场景（文档第 57、61 行）：一次调用只能对一张工单，不能一次指向所有工单；没有内置开 PR 的功能，没有配置开关也没有 PR 模式；不要在同一个检出目录里并排跑多个 `/implement` 会话（详见 3.2 节的 git 事故记录）。

### 2.2 implement-spec（来源：`skills/engineering/implement-spec/SKILL.md`、`docs/engineering/implement-spec.md`）

- 调用命令：用户输入 `/implement-spec`（文档第 9 行：代理不会主动使用它）。启动方式（文档第 40 行）：清空上下文，输入 `/implement-spec` 并给一个指向规格的指针（一个 issue 编号或一个文件路径）。
- 前置条件（文档第 20 至 22 行）：一个 issue 跟踪器（由 setup-matt-pocock-skills 配置，没配置它会停下并告诉你先跑那个技能，而不是猜）；带阻塞边的工单（即 to-tickets 写出的那种，没有边图就是平的，所有工单同时开工）；一个能在后台运行子代理、并给每个子代理一个 git worktree 的 harness（运行代理的工具环境），在一次只跑一个子代理的 harness 上它只是一个更慢的 `implement`。
- 该用与不该用（文档第 11 至 16 行的表）：一份规格已拆成带阻塞边的工单、想一次运行落地，用 `/implement-spec`；想一次一张工单在自己上下文窗口里做，用 implement；规格还没拆成工单，先走 to-tickets；一小块工作构不成真正的图，直接用 implement。
- 离线可用（文档第 44 行）：不强制需要 GitHub；只有当配置的跟踪器通过 PR 关闭工作、或用户主动要 PR 时才开 PR；在本地 markdown 跟踪器上，运行结束时每张工单已标记完成、工作都合并在集成分支上。

### 2.3 improve-codebase-architecture（来源：`skills/engineering/improve-codebase-architecture/SKILL.md`、`docs/engineering/improve-codebase-architecture.md`）

- 调用命令：用户输入 `/improve-codebase-architecture`，代理不会主动使用它（文档第 11 行）。
- 四种使用场景（文档第 15 至 20 行的表）：日常保养（每隔几天跑一次，让结构不在两个功能之间烂掉）；大型构建之前（把它指向规格，问"我们怎么能让这次改动变容易？"，文档第 74 行称这是对它最有效的提示词）；既有代码库审计（在庞大、无结构或凭感觉生成（vibe coding，不写规格、边聊边让 AI 出代码）的仓库上跑）；遗留代码补测试（在对着没法测的代码写测试之前，用它找缺失的接缝）。
- 与兄弟技能的区分（文档第 24 至 26 行）：要设计一个已选定的模块用 codebase-design；一整项单会话装不下的工作用 wayfinder；"这个具体的东西坏了"用 diagnosing-bugs。
- 前置条件（文档第 30 行）：跑它不需要任何前置条件；`GLOSSARY.md` 或 `docs/adr/` 里的 ADR（架构决策记录）存在时它会读。
- 关闭盘问的办法（文档第 62 行）：调用时直接说，例如"别盘问我，把报告给我看就行"；这是关于本技能最常见的抱怨，较弱模型会跳过报告直接对第一个想法开始访谈，这是一个未关闭的 issue，技能还没有写在文档里的免盘问模式。
- 多候选的处理（文档第 70 行）：一个会话做一个候选；报告只是临时文件，要往下带的是候选本身；挑一个盘问它，把决定带进 `/to-spec`，其余变成工单以后分别处理。

### 2.4 pr（来源：`skills/engineering/pr/SKILL.md`、`docs/engineering/pr.md`）

- 调用方式：输入 `/pr`，或者代理在写 PR 正文时随时自动使用它（文档第 9 行；`SKILL.md` 是模型调用的，见 1.2 节）。
- 该用与不该用（文档第 13 至 15 行的表）：一条分支就绪、需要评审者能扫读的正文，用 pr；代码写好但没人评审过，先 code-review 再 pr；PR 已开、评审意见陆续回来，这套技能里目前没有任何一个管这件事，pr 只写正文。
- 它不做的事（文档第 3、35、51、55 行）：不推分支、不开 PR、不决定正文内容、不梳理回来的评审意见、不在 PR 变化时保持正文更新（大改动之后要让代理重写正文）。
- 与仓库自带模板的关系（文档第 43 行）：默认哪个都不生效，pr 有自己的模板，不会去找 `.github/pull_request_template.md` 或类似文件；建议在仓库的代理文档里定下来，例如填好仓库模板，把 Summary、Evidence、Merge Danger 放在它下面。

### 2.5 prototype（来源：`skills/engineering/prototype/SKILL.md`、`docs/engineering/prototype.md`）

- 调用方式：输入 `/prototype`，或者任务匹配时代理会自动使用它（文档第 9 行）。
- 使用时机（文档第 11 行）：撞上一个靠说话定不下来的问题时用，例如一个边界情况在脑子里装不下的状态机、一个要看到三个版本并排才想象得出的界面；盘问会话在这类问题上会越拖越长，此时停止盘问，做一次性版本，看一眼，用一行字回答。
- 不该用的场景（文档第 11、41、44 行）：已建好的东西行为不对想知道为什么，用 diagnosing-bugs；已经知道要构建什么，下一步是按工单跑 `/implement`（代理误推荐 `/prototype` 是已知的命名问题）；"整个应用原型化"不是本技能的范围，本技能的范围是一个问题。
- 被动触发（文档第 13、65 行）：wayfinder 会在它的地图上立 `prototype` 类型的决定工单，用本技能来做其中一张；wayfinder 的决定工单有四种类型，prototype 是其中之一，用于阻塞问题是"这个该长什么样"或"它该怎么表现"的场合。
- 在自己的会话里跑的办法（文档第 47 行）：原型住在自己的目录里、产生大量上下文，所以换个地方跑，只把答案带回来；用 handoff 技能把工作搬进那个会话再搬回来。

### 2.6 research（来源：`skills/engineering/research/SKILL.md`、`docs/engineering/research.md`）

- 调用方式：输入 `/research`，或者当任务变成一段阅读跑腿活时代理会自动使用它（文档第 9 行）。
- 选型表（文档第 13 至 19 行）：一个决定在等的外部事实用 research；要和你一起通过访谈做出的决定用 grilling；要写进 `GLOSSARY.md` 和 ADR 的长期架构决定用 grill-with-docs；查清一个办法在你的代码库里行不行用 prototype；大到单会话装不下的计划用 wayfinder。
- 与 grill-with-docs 的分界线（文档第 21 行）：产出物的保质期。调研产出短命的事实（例如这个库的鉴权机制截至本周怎么工作），ADR 记录长期保留的决定；如果产出是决定而不是事实，做的是盘问不是调研。
- 提示词建议（文档第 57 行）：技能没有停止标准，范围得你来定；一个狭窄、可回答的问题（一个 API、一个行为、一个版本说法）回来的质量远高于"调研 X"。
- 已知缺陷（文档第 35 行）：技能告诉调用方起一个后台代理但没限制代理类型，调用方会派出一个 `general-purpose` 代理，它手里有 `Agent` 工具和同样的指令，就照着又执行一遍，出现嵌套的第二个调研代理；这是未修复的缺陷，对应上游 issue #530；一位报告者测得一次调研任务在三次重叠的运行里花了大约 45 万 token；用户确认 Codex 配 GPT-5.6-sol 也有同样的嵌套；没有已发布的修复，用户自己打补丁加一行告诉已经是子代理的代理自己把活干完；调用技能之后要盯着后台任务列表，把重复的停掉。文档第 37 行还记录相反的失败：如果你自己的全局指令禁止代理再委派工作，后台代理会拒绝任务，技能什么都不做也不告诉你。
- 产出文件的去留（文档第 41 行）：技能把文件放在仓库已经存笔记的地方；社区共识是留 ADR、不留调研文件，一份过时的调研文件比没有更糟，这些文件不该进 git；人们用 Obsidian、单独的知识仓库或 issue 跟踪器代替。
- 后续复用（文档第 49 行）：没有任何东西自动加载过去的调研文件，文件只有在你亲手把它喂给下一步时才有用（附到规格里、引用进盘问会话、让工单指向它）。

## 三、内部机制

### 3.1 implement 的执行流程（来源：`skills/engineering/implement/SKILL.md` 第 7 至 17 行，共 5 个动作）

1. 实现用户在规格或工单里描述的工作。如果用户传了工单引用，从 issue 跟踪器把它（以及它的规格，如果有）取回来，开工前先报出它的标题；引用有歧义就问。
2. 尽可能在事先商定的接缝处，调用 Skill 工具并传入 "tdd"。
3. 定期跑类型检查，定期跑单个测试文件，最后在结束时把完整测试套件跑一遍。
4. 完成后，把工作提交到当前分支。
5. 然后调用 Skill 工具并传入 "code-review"，评审本次会话里做的全部提交；有修复就叠加提交上去。

`docs/engineering/implement.md` 第 33 至 39 行把同一次运行描述为五步：读工单和规格并推算接缝；在商定接缝处驱动 tdd，一次一个红绿切片；经常类型检查、边做边跑单个测试文件；最后完整跑一遍测试套件；跑 code-review 然后提交到当前分支。

接缝机制（文档第 45 至 47 行）：接缝（seam）是你在那里观察行为、但不伸进内部的公开边界，测试放在接缝上；接缝在任何代码存在之前商定好，测试就能长存，可以重写底下的实现而不动测试。文档第 47 行明确指出这是技能最弱的一环：`implement` 内部没有任何环节负责商定接缝，负责开口问的是 tdd（它拒绝在未经确认的接缝上写测试），所以商定要么发生在上游规格里，要么发生在本次运行的第一轮交流里；如果哪儿都没发生，运行就退化成"把代码写出来"，且没有任何东西会警告你；防止办法是在规格里点名接缝。

它不做的事（文档第 53、57、61、65 行）：
- 没有收尾完结步骤，到提交就结束，从不碰工作项本身：不关工单、不勾源头 issue 上的 `- [ ]` 验收复选框，这在 GitHub Issues 和本地 markdown 跟踪器上表现一致；工单由用户自己关闭。这一点在依赖链上最要紧，因为 to-tickets 把前沿定义为"所有阻塞项都已关闭"的工单。
- 一次调用只做一张工单。在同一个检出目录里并排跑多个 `/implement` 会话有现场事故报告：一个会话里的 `git commit --amend` 落到了另一个会话的提交上、一个 stash 从 `refs/stash` 里消失、提交落到错误的分支上，全部发生在一个下午、涉及三个 issue；这些会话共享一个工作目录、一个索引和一个 HEAD；用户用 git worktree 绕开，但 `refs/stash` 在 worktree 之间也是共享的，所以光靠 worktree 解决不了 stash 那种情况。
- 没有 PR 模式；人们在调用时覆盖它（"提交到一条分支并开一个 PR"），或改自己本地的技能副本；当代理确实要写 PR 时，pr 技能负责定正文的格式。
- 评审可以从运行里拿掉：让代理评审自己刚写的代码会偏向自己的解法，替代方案是在一个全新会话里对着固定点跑 code-review；同样的偏向也是 code-review 把两个维度放在分开的子代理里跑的原因。
- token 消耗（文档第 69 行）：一个不小的工单超过 10 万 token 是正常现象，因为一次运行要做代码库探索、每条接缝一个红绿循环、一遍完整套件、一次评审；修法在上游，在 to-tickets 里把工单切小，让每张装得进一个全新窗口；如果单张还超就拆开，而不是调高 effort（推理投入程度）档位。
- 编号歧义（文档第 73 行）：曾有代理把 `#2` 对上上下文里另一个带编号的清单（待办文件或检查清单）而不是配置的跟踪器；现在的行为是从 issue 跟踪器取回传入引用、开工前说出工单标题、引用有歧义时开口问（与 `SKILL.md` 第 9 行一致）。

### 3.2 implement-spec 的执行流程（来源：`skills/engineering/implement-spec/SKILL.md` 第 7 至 42 行）

总则（第 7 至 19 行）：
- 你已经拿到一份规格，规格应该有关联的工单描述如何实现它；issue 跟踪器应该已经提供给你，如果没有，让用户运行 `/setup-matt-pocock-skills`。
- 目标是把整份规格实现在一条集成分支上，并让每张工单都按 issue 跟踪器的收尾方式关闭。
- 工单不是步骤清单，是一张任务图，彼此之间有阻塞关系，永远存在一个可以领取的工单前沿。
- 把所有动手的工作（包括调试）委派给子智能体，每个子智能体都在全新的上下文窗口里启动。
- 与子智能体的往来沟通保持稀疏，主要通过上下文指针沟通：指向规格、工单、调研笔记和之前的提交；指针已经能取到的信息不要重复传。
- 实现者子智能体尽可能在后台运行，把并发拉满。

九个步骤（第 21 至 42 行，逐步原样归纳）：
1. 读规格和工单，理解任务图。
2. （可选）用一个探索子智能体完成工单需要的探索（相关代码库文件或外部文档）；确保探索子智能体能保存文件，把 markdown 笔记存在仓库外、所有后续子智能体都能访问的目录里；这让实现者子智能体专注于实现而不是探索。
3. 创建集成分支；如果 issue 跟踪器通过 PR 关闭工作、或用户要求 PR，就在第 5 步的第一次合并之后开一个 draft PR（领先 main 零提交的分支开不了），并标记它关闭规格和工单。
4. 每张工单用一个全新的实现者子智能体，各自在自己的 worktree、自己的分支上干活；每个实现者子智能体：开工前确认自己的 worktree 基于集成分支（不是就重置到集成分支上）；调用 Skill 工具并传入 `tdd` 来构建这张工单；报告完成前把集成分支的最新提交合并进自己的分支。
5. 一个实现者子智能体完成后，用一个合并者子智能体把它的工作合并进集成分支。
6. 如果这改变了可领取工单的前沿，再启动更多实现者子智能体处理新就绪的工单，把并发拉满。
7. 所有工单完成后，对集成分支调用 Skill 工具并传入 `code-review`；代码评审提出的所有问题用一个全新的实现者子智能体一次修完。
8. 如果存在 draft PR，重写它的正文（保留关闭引用），把代码评审的报告评论到 PR 上，并标记为可评审；如果不存在，就按 issue 跟踪器的收尾方式关闭每张工单，并报告集成分支。
9. 清理所有实现者子智能体的 worktree。

文档补充的机制细节（`docs/engineering/implement-spec.md`）：
- 第 30 行：实现者在报告完成之前合并集成分支最新提交，是为了落地时是一次快进合并。
- 第 34 行：实现者通过上下文指针（规格、工单、共享的探索笔记、早先的提交）和编排者交流，而不是靠粘贴的摘要；这让每个子代理的提示词保持很小，也给编排者的窗口留出装整张图的空间。
- 第 40 行：与逐张跑 `/implement` 的分工差别是用 `implement` 时你自己是调度员（一张工单一个会话、中间清空上下文、自己记住哪些工单解除了阻塞），`implement-spec` 把这份工作交给一个编排会话；代价是你不再在每张工单落地时读它的工作，而是在最后评审集成分支。
- 第 48 行：code-review 只有在每张工单都落地之后运行才有意义，因为它拿代码对照整份规格；运行中途跑它，每张没构建的工单都读起来像一个失败项，代理会接着去构建那张工单又触发另一轮评审；一位用户报告一个五工单的功能"评审加修复循环花了大约四个小时"；如果看到第二轮大范围评审启动，告诉它只对已修复的发现做聚焦检查然后停下；这次运行的产出是一份由评审补全的草稿，不是可以直接上线的东西。
- 第 52 行：每个实现者现在都用 tdd 构建自己的工单（最初版本不会，用户报告"实现者子代理没有继承 /tdd 指令"）；但仍然没有 `implement` 会话里那种交互确认接缝的步骤，想把接缝钉死就写在规格或工单里。
- 第 56 行：worktree 不消除冲突，只是把冲突推迟到合并时；从工单文字写出来的阻塞边是对"每张工单会动哪些文件"的猜测；实例：一位用户的 web 工单和 mobile 工单把同一个字符串分别加成了 `blockedSince` 和 `blockedOn`；解法是给两张动同一共享文件的前沿工单加一条阻塞边，或在探索笔记里钉死每张工单要加的确切名字。
- 第 60 行：GitHub 上的已知问题，跟踪器的"被阻塞数"只有在阻塞项关闭时才下降，而工单通常在 PR 合并时才关闭（整次运行的末尾），所以运行中途跟踪器已经过时；办法是告诉编排者自己记录哪些工单已合进集成分支并据此计算前沿。
- 第 64 行：它不能替代 Sandcastle 或无人值守脚本；`implement-spec` 是让一个代理在一个 harness 会话内部负责编排，不需要基础设施，你能看着它随时掌舵；对真正离开工位（afk）的工作，确定性循环（Sandcastle、shell 脚本、CI 任务）更快更便宜更可靠，因为编排决定不由代理来做。
- 第 68 行：worktree 里只有 git 跟踪的内容；读取被 gitignore 的测试数据、本地数据库或凭据的测试在 worktree 里会悄悄跳过还报告绿色；对验证依赖未跟踪材料的工单，告诉编排者改在主检出目录里跑它。
- 第 72 至 76 行"正常工作的表现"：只要图允许多个实现者同时在跑；工单在最后一个阻塞项落进集成分支后就开工；每张工单的执行轨迹里能看到 tdd 在运行、代码之前先有失败的测试；合进集成分支的都是快进合并；运行结束只有一条分支、每张工单已标记完成、只有跟踪器需要 PR 时才有 PR。

### 3.3 implement 与 implement-spec 的分工、与 to-spec/to-tickets 的衔接

- 分工差别汇总：implement 一次运行覆盖一张工单、提交到当前分支、不建分支、不开 PR、不关工单，由用户当调度员（`docs/engineering/implement.md` 第 41、27、61、53 行）；implement-spec 一次运行落地整份规格，把工单读成任务图，前沿上的工单并行开工，每张工单一个自有 worktree 里的实现者子代理，合并进集成分支，可按需开 draft PR 并按跟踪器收尾方式关工单（`skills/engineering/implement-spec/SKILL.md` 第 11 至 13、27 至 42 行）。
- 主链位置：`docs/engineering/implement.md` 第 85 至 89 行写明 implement 是主链的构建步骤，链条顺序是 grill-with-docs 然后 to-spec 然后 to-tickets 然后 implement 然后 code-review 然后 retro（原文是 txt 代码块）。`docs/engineering/implement-spec.md` 第 80 至 84 行写明 implement-spec 是同一位置的并行替代方案，链条顺序是 grill-with-docs 然后 to-spec 然后 to-tickets 然后 implement-spec 然后 retro。
- 与 to-tickets 的衔接：to-tickets 产出 implement 消费的工单、声明决定顺序的阻塞边（`docs/engineering/implement.md` 第 91 行）；工单是曳光弹式的纵向切片，大小按"装进一个全新上下文窗口"来定，所以预期节奏是清空上下文、实现一张工单、提交、再清空（第 41 行）；implement-spec 的前置条件就是 to-tickets 写出的带阻塞边的工单（`docs/engineering/implement-spec.md` 第 21 行）。
- 与 to-spec 的衔接：implement 信任上游规划技能，不会重新验证交到它手里的东西的形状，结构糟糕的工单会照写的样子被构建出来（`docs/engineering/implement.md` 第 91 行）；wayfinder 是在 to-spec 处汇入这条链的，而不是把它的地图直接灌进 implement，只有当工作量结果证明很小时才从地图直接跳到 implement（第 93 行）。
- implement-spec 的 description 原文直接点明衔接对象："把 /to-spec 和 /to-tickets 的产出实现成代码。"（`skills/engineering/implement-spec/SKILL.md` 第 3 行）。

### 3.4 improve-codebase-architecture 的执行流程（来源：`skills/engineering/improve-codebase-architecture/SKILL.md`）

目标（第 9 至 14 行）：找出架构上的阻力点，提出做深机会（把浅模块改造成深模块的重构方案），目标是提升可测试性、让 AI 在代码库里定位和理解代码更容易。它以项目的领域模型为输入，建立在一套共享设计词汇上：用 Skill 工具调用 "codebase-design" 拿架构词汇表（module 模块、interface 接口、depth 深度、seam 接缝、adapter 适配器、leverage 杠杆、locality 局部性）和它的原则（删除测试、"接口就是测试面"、"一个适配器只是假想接缝，两个才是真接缝"），每条建议必须原样使用这些词，不要漂移成 "component"、"service"、"API"、"boundary"；`GLOSSARY.md` 里的领域语言为好接缝提供命名，`docs/adr/` 里的 ADR 记录本命令不应该重新翻案的决策。

阶段 1 探索（第 18 至 35 行）：
- 先划定扫描范围，遵守 YAGNI（你不会需要它：不做当下用不到的事）；做深模块的收益来自让未来的修改更容易，所以给最近改动频繁的部分更高权重。
- 用户指定了方向就直接采用；否则往前翻一段足够长的提交历史（命令原文 `git log --oneline`）找热点（反复出现改动的文件和区域）；改动分散没有热点就放宽范围。
- 先读项目的领域术语表 `GLOSSARY.md` 以及要动区域里的所有 ADR。
- 派出一个子代理，用全新的上下文窗口走一遍代码库，自然探索并记下阻力点：理解一个概念要在很多小模块之间来回跳的地方；模块太浅、接口和实现几乎一样复杂的地方；为了可测试性抽出纯函数但真正的 bug 藏在调用方式里（没有局部性）的地方；耦合紧的模块在接缝处互相泄漏的地方；没有测试或透过现有接口很难测的部分。
- 对怀疑太浅的东西做删除测试：删掉它，复杂度会集中收拢还是只是换个地方；回答"会集中"就是要的信号。

阶段 2 用 HTML 报告呈现候选项（第 37 至 60 行）：
- 写一个自包含 HTML 文件到操作系统临时目录，保证不落进仓库：临时目录从 `$TMPDIR` 读取，读不到用 `/tmp`（Windows 上用 `%TEMP%`），写入 `<tmpdir>/architecture-review-<timestamp>.html`，每次运行得到全新文件；替用户打开它（Linux 用 `xdg-open <path>`，macOS 用 `open <path>`，Windows 用 `start <path>`），并告诉用户绝对路径。
- 报告用 CDN 加载的 Tailwind 做布局样式、CDN 加载的 Mermaid 画图；Mermaid 和手工 CSS/SVG 视觉图要混用：图结构关系（调用图、依赖、时序）用 Mermaid，更有编排感的图（体量图、剖面图、收拢动画）用手工 div/SVG；每个候选项要有一张改造前 / 改造后对比图。
- 每个候选项渲染一张卡片，包含：文件（涉及哪些文件、模块）、问题（当前架构为什么造成阻力）、方案（平实语言描述会改什么）、收益（用局部性和杠杆解释，说明测试怎么改善）、改造前 / 改造后图（并排、手工绘制）、推荐强度（`Strong` 强烈推荐、`Worth exploring` 值得探索、`Speculative` 推测性，三选一渲染成徽章）。
- 报告末尾放首选推荐区：先处理哪个候选项、为什么。
- 领域词汇用 `GLOSSARY.md` 的，架构词汇用 codebase-design 技能的；如果 `GLOSSARY.md` 定义了 "Order"，就说"Order 接收模块"，不说 "the FooBarHandler" 也不说 "Order 服务"。
- ADR 冲突：候选项和现有 ADR 矛盾时，只有阻力大到值得重议这条 ADR 才列出来，并在卡片里明确标注（例如加警示框："与 ADR-0007 矛盾，但值得重新讨论，因为……"）。
- 第 58 行是对附属文件的引用点：完整的 HTML 骨架、图式和样式指引见 [HTML-REPORT.md](HTML-REPORT.md)。
- 第 60 行：现在还不要提出接口设计；文件写好后问用户"这几个候选项里，你想深入探讨哪一个？"。

阶段 3 追问循环（第 62 至 71 行）：
- 用户选定候选项后，调用 Skill 工具两次，分别调用 "grilling" 和 "domain-modeling"（两次调用符合 `.agents/invocation.md` 第 20 行的规定：Skill 工具一次调用只接受一个技能，需要两个技能就是两次调用）。
- 带着用户走决策树：约束、依赖、做深后模块的形状、接缝后面放什么、哪些测试能保留。
- 决策敲定后副作用就地发生：给做深后的模块起了 `GLOSSARY.md` 里没有的概念名就把词加进 `GLOSSARY.md`（文件不存在就在需要时创建）；对话中把模糊的词磨清楚了就当场更新 `GLOSSARY.md`；用户用站得住脚的理由否掉候选项就主动提出写一条 ADR（话术原文："要不要我把这个决定记成 ADR，免得以后的架构评审再提同样的建议？"），只有当未来的探索者确实需要这个理由才不会重提时才记录，一次性理由和不证自明的理由跳过；想探索几种接口方案就用 Skill 工具调用 "codebase-design"，使用它的 design-it-twice（同一设计做两版）并行子代理模式。

文档补充（`docs/engineering/improve-codebase-architecture.md`）：
- 第 5 行：它从不改代码，整次运行产出一场对话和一个临时目录里的 HTML 文件；重构由用户之后在另一个会话里走正常构建流程来做，所以它是一次勘察，可以在还不打算动的代码库上跑。
- 第 7 行：两道过滤防止报告变成泛泛的清理建议，即删除测试和提交历史热点聚焦；没人碰的代码里的加深机会是一笔永远收不回成本的重构。
- 第 38 至 40 行：报告找三种浅的表现：只为可测试性抽出来的纯函数而真正的缺陷出在调用方（没有局部性）；跨接缝泄漏的模块；一个不开五个文件就弄不懂的概念。
- 第 46 至 50 行的徽章含义表：`Strong` 是删除测试明确通过、阻力真实存在，认真对待；`Worth exploring` 是方案说得通但回报取决于代码接下来往哪走；`Speculative` 是为完整性收录，大部分可以忽略。第 86 行：技能倾向于产出候选而不是得出"没什么问题"的结论，如果一份报告里每个候选都是 `Speculative`，那就是什么都没找到。
- 第 56 行：选中候选后的 grilling 会话产出是一个决定不是一份差异；从那里走正常流程，把决定带进 to-spec，然后 to-tickets，然后 implement。
- 第 66 行：报告从 CDN（内容分发网络）加载 Tailwind 和 Mermaid，打开时需要联网；有东西拦住脚本时页面直接坏掉且不报错；有记录的案例里一个安全钩子要求 SRI 哈希（一种校验脚本内容完整性的机制），代理加上了，但 CDN 发给浏览器的字节和发给计算哈希的 `curl` 的不一样，浏览器拦下了脚本；代理看不到这个问题因为它从不渲染页面；绕开办法是要内联 CSS 和手工构建的 SVG 图；这是未关闭的 issue。
- 第 90 行：在 Codex 等其他 harness 上部分能用；探索那一步（指上游原文）直接点名了 Claude Code 的 `Agent` 工具和 `subagent_type=Explore`，没有那个工具的 harness 可能直接跳过并行探索；注意中文版 `SKILL.md` 第 27 行只写"派出一个子代理"，未点名具体工具，这是 docs 与 SKILL.md 的一处内容差异。
- 第 94 行：技能没有附带在 TypeScript 里实现深模块的具体答案，人们经常要一份 `TYPESCRIPT.md` 把原则落成具体的文件和模块布局，它不存在。
- 第 107 至 113 行：它是定期保养，每隔几天在任何链条之外跑，用来排入工作不是执行工作；邻居是 codebase-design（拥有词汇）、grilling（选中候选后走决策树）、domain-modeling（保持 `GLOSSARY.md` 和 ADR 更新）；产出是一个想法，从 grill-with-docs 或 to-spec 回到主构建流程；它在主流程末端的对应者是 retro（本技能改进代理干活的代码，retro 在一次构建之后改进代码周围的环境）。

### 3.5 附属文件 HTML-REPORT.md 的机制（来源：`skills/engineering/improve-codebase-architecture/HTML-REPORT.md`）

- 引用环节：主 `SKILL.md` 在阶段 2（HTML 报告）末尾第 58 行引用它，作为完整的 HTML 骨架、图式和样式指引。
- 内容构成：
  - 页面骨架（第 7 至 34 行）：给出完整 HTML 代码，头部加载 `<script src="https://cdn.tailwindcss.com"></script>`，并用 ESM 导入 `https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs`，初始化参数为 `{ startOnLoad: true, theme: "neutral", securityLevel: "loose" }`；骨架里 `<html lang="en">`、标题 `Architecture review for {{repo name}}` 及注释保留英文原样；正文结构是 header、`<section id="candidates">`、`<section id="top-recommendation">`；自定义样式类有 `.seam`（虚线接缝）、`.leak`（红色泄漏）、`.deep`（深色渐变深模块）。
  - 页头（第 38 行）：仓库名、日期加紧凑图例（实线框表示模块，虚线表示接缝，红色箭头表示泄漏，深色粗框表示深模块）；不写引言段落，直接进入候选项。
  - 候选卡片（第 42 至 55 行）：每个候选项是一个 `<article>`；标题短、点出做深动作（例如"收拢订单接收流水线"）；徽章行含推荐强度（`Strong` 用 emerald 祖母绿、`Worth exploring` 用 amber 琥珀色、`Speculative` 用 slate 石板灰）外加依赖类别标签（`in-process`、`local-substitutable`、`ports & adapters`、`mock`）；文件用等宽字体列表 `font-mono text-sm`；改造前 / 改造后图是核心内容、两栏并排；问题和方案各一句话；收益列表项每条不超过 6 个词（例如"测试只打一个接口"、"定价逻辑不再外漏"、"删掉 4 个浅包装"）；ADR 提示放琥珀色底纹框；如果一张图需要一整段话才能看懂就重画这张图。
  - 图式（第 59 至 92 行）五种：Mermaid 图（画依赖和调用流的主力，`flowchart` 或 `graph`，用 classDef 上色，泄漏的边标红、深模块标深色，时序图适合表达"改造前 6 次往返，改造后 1 次"，文中给了完整 flowchart 代码示例）；手工画框和箭头（Mermaid 布局不听话时，模块用带边框标签的 `<div>`，箭头用内联 SVG 的 `<line>` 或 `<path>` 绝对定位）；剖面图（水平条带 `h-12 border-l-4` 叠层，改造前 6 个薄层，改造后 1 个厚条带）；体量图（每个模块画接口面积和实现面积两个矩形，改造前两者差不多高即浅，改造后接口矮实现高即深）；调用图收拢（改造前函数调用树用嵌套框，改造后收拢成一个框、内部调用淡化）。
  - 样式指引（第 96 至 100 行）：编排风格不是企业仪表盘风格，留白要足；颜色克制（一个主色 emerald 或 indigo，加泄漏红和警示琥珀）；图表高度控制在 320px 左右；模块标签用 `text-xs uppercase tracking-wider`；全页只有两段脚本（Tailwind CDN 和 Mermaid ESM 导入），除此之外报告是静态的，没有应用代码，除 Mermaid 自身渲染外没有交互。
  - 语气（第 106 至 123 行）：架构名词动词必须直接取自 codebase-design 技能的词汇表；必须使用的词是 module（模块）、interface（接口）、implementation（实现）、depth（深度）、deep（深）、shallow（浅）、seam（接缝）、adapter（适配器）、leverage（杠杆）、locality（局部性）；绝不许替换的词：component（组件）、service（服务）、unit（单元）不得替代 module，API、signature（签名）不得替代 interface，boundary（边界）不得替代 seam，layer（层）、wrapper（包装器）不得替代 module；收益列表项要用词汇表里的词写（例如"局部性：bug 集中在一个模块里"、"杠杆：一个接口，N 个调用点"），不许写"更容易维护"或"代码更干净"这类不在词汇表里的话。

### 3.6 pr 的执行机制（来源：`skills/engineering/pr/SKILL.md`）

- 使用时机（第 12 行）：写 PR 正文时使用模板；模板是三段 markdown，小节标题保留英文原样：Summary、Evidence、Merge Danger（第 14 至 33 行，含占位符 `<diagram, diff-sketch, or tree>`、`**Door:** <one-way or two-way>`、`**Blast Radius:** <one-word description>` 等）。
- 总要求（第 37 行）：跳过一切开场白，文字要短；使用用户自己的领域语言，取自 `GLOSSARY.md`。
- Summary 小节（第 39 至 156 行）：选能把关键点讲清楚的最小视图，共七种呈现形式，各配示例代码块：逻辑或算法用伪代码；运行时控制流用调用树；UI 结构用组件树（带重要状态和模块边界）；文件职责或大范围重构用浅层文件树；组件交互、控制流或数据流用 Mermaid（示例是 sequenceDiagram 时序图代码块）；重点是"改了什么"且周边结构读者已知时用 diff（给了组件改动、文件布局改动、调用树改动、状态或控制流改动四个 diff 示例）；代码块大部分是新的、省略上下文会掩盖归属或顺序、或用户需要能直接照抄的目标形状时展示完整代码块（示例是一段 TypeScript 函数 `expandSkill`）。取舍指引（第 152 至 156 行）：每个视觉图紧挨着它所支撑的那句短文字放；只保留回答当前问题所需的调用、文件、props、状态和边界；这些形式可以只用一种也可以用几种，但不太可能全用上，别让用户看不过来。
- Evidence 小节（第 158 至 164 行）：拿出改动确实有效的具体证据，要有改造前和改造后的对照；截图是 S 级（最高级）证据，前提是环境支持截图且改动是视觉性的；基于执行的证据是 A 级（测试结果、控制台输出），用伪代码展示那个先失败、后通过的具体测试。
- Merge Danger 小节（第 166 至 170 行）：说明这是单向门（one-way door，不可回退）还是双向门（two-way door，可回退）；回滚代价低的 PR 风险更低；涉及破坏性操作或难以逆转的决策的改动是单向门；爆炸半径（blast radius）指这个 PR 引入的改动的潜在影响范围，把所有可能性都考虑进去，例如布局偏移、下游使用方被破坏、移动端适配问题。
- frontmatter 的 `metadata.credits` 块（第 4 至 9 行）原文字段：`skill: show-me`、`author: Dex Horthy`、`organisation: Humanlayer`、`url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"`。

### 3.7 附属文件 CREDITS.md 的机制（来源：`skills/engineering/pr/CREDITS.md`）

- 内容：Summary 小节的视觉形式菜单（伪代码、调用树、组件树、文件树、Mermaid、diff）和摆放位置的建议，来自 Dex Horthy 的 `show-me` 技能，内容几乎逐字沿用，只是把对象从实时对话换成了 diff。
- 为什么是复制而不是依赖（原文事实）：`pr` 并不把 `show-me` 当作技能依赖（它不在本仓库里，写成硬依赖会破坏单独安装），所以内容直接复制进来而不是链接过去；本文件就是这份依赖本来应该带上的署名。
- 引用环节：主 `SKILL.md` 正文没有链接 `CREDITS.md`；出处信息以 `metadata.credits` 结构化字段写在 `SKILL.md` 的 frontmatter 里（见 3.6 节），`CREDITS.md` 是展开的署名说明。
- 文档侧佐证：`docs/engineering/pr.md` 没有提 CREDITS.md，但第 35 行确认 pr 可被模型调用，任何时候让代理开 PR 它都会用这个格式写正文。

### 3.8 prototype 的执行机制（来源：`skills/engineering/prototype/SKILL.md`）

- 定义（第 8 行）：原型是用来回答问题的一次性代码，问题决定原型的形状。
- 选分支（第 10 至 17 行，这是两个附属文件的引用环节）：先弄清楚要回答的是哪个问题，依据是用户的提示词、周边代码，或者直接问在线的用户；问题是"这个逻辑 / 状态模型对不对？"读 [LOGIC.md](LOGIC.md)；问题是"这东西应该长什么样？"读 [UI.md](UI.md)。两个分支产出的东西完全不同，选错了整个原型就白做；问题确实含糊又联系不上用户时，按周边代码选更贴近的分支（后端模块选逻辑分支，页面或组件选 UI 分支），并在原型开头写明这个假设。
- 两个分支都适用的 6 条规则（第 19 至 26 行）：
  1. 从第一天起就是一次性的并明确标注：原型代码放在它服务的对象附近，命名让随便看一眼的人就能看出是原型；一次性 UI 路由遵守项目已有路由约定，不发明新的顶层结构。
  2. 运行起来毫不费力：UI 原型靠项目任务运行器里的一条命令启动（命令原文示例 `pnpm <name>`、`python <path>`、`bun <path>`）；逻辑演示是一个双击就能打开的 HTML 文件。
  3. 默认不做持久化：状态放内存里；持久化是原型要检验的对象不是它该依赖的东西；问题明确涉及数据库时用临时库或本地文件，名字里明确写上 "PROTOTYPE, wipe me"（原型，用完即删）。
  4. 不要打磨：不写测试；错误处理只做到原型能跑的程度；不做抽象。
  5. 把状态亮出来：每次动作之后（逻辑分支）或每次切换变体之后（UI 分支），把相关状态完整打印或渲染出来。
  6. 完事后收存：把验证过的决策并入真实代码，然后把原型本身存成一手资料，提交到一个一次性分支上，不进主干，并在实现对应的 issue 里留一个指向该分支的上下文指针；答案（结论和它敲定的那个问题）写进 issue 或提交信息；主干只保留验证过的决策。

### 3.9 附属文件 LOGIC.md 的机制（来源：`skills/engineering/prototype/LOGIC.md`）

- 定位（第 3 至 5 行）：逻辑原型是一个自包含的单 HTML 文件（可分享的演示），让任何人靠点按钮驱动一个状态模型；问题涉及业务逻辑、状态转换或数据形状时用它；因为只是一个文件、什么都不用装，可以直接交给非开发者（设计师、产品经理、领域专家），所以要说他们的语言而不是代码的语言。
- 适用判断（第 9 至 14 行）：示例问题包括"我不确定这个状态机能不能处理先 X 再 Y 的边界情况"、"这个数据模型真的能表示……这种情况吗"、"我想在动手写 API 之前先感受一下它应该长什么样"；如果问题是"这东西应该长什么样"就走错分支了，去用 UI.md（第 14 行反向引用）。
- 流程 5 步（第 16 至 58 行）：
  1. 写清问题：写代码之前先写下要原型化的状态模型和要回答的问题，一段话放在演示页顶部（可见的引言，不是只写在注释里）。
  2. 把逻辑隔离进一个可搬运的模块：放进一个 `<script>` 块，写成小而纯的模块；模块形状由问题决定，四选一：纯 reducer（化简函数，接收当前状态和动作、返回新状态，签名 `(state, action) => state`，适合离散事件加单一状态值）；状态机（显式状态和转换，当"此刻哪些动作合法"本身是问题的一部分时）；一组作用在普通数据类型上的纯函数（没有隐式当前状态）；带清晰方法面的类或模块（逻辑确实要持有持续内部状态）。保持纯净：不碰 DOM、不引用 `document`、不让按钮处理函数伸进来；页面调用它，反方向什么都不流；问题答完后验证过的模块可以单独搬进真实模块。
  3. 构建可分享的 HTML 文件：一个文件，纯 HTML/CSS/JS，不用框架、打包器、服务器，全部内联，双击就能打开，用邮件传来传去也不会坏；每个标签用领域语言不用代码用语；页面自上而下四层：标题和一行说明、当前状态（完整渲染成易读面板，带标签的字段不是原始 JSON 堆砌，每次点击后重渲染）、自由操作按钮（每个动作一个按钮，始终可点，按任意顺序摆弄）、引导式走查（一组场景，每个标签页一个，先大白话描述场景，下面按顺序列出要按的按钮，每步都是真按钮，开始走查会重置到已知初始状态）；场景要挑别扭的情况（正常路径、一个棘手边界情况、一次尝试做本该被禁止的操作）；美观但克制：干净排印、充足间距、一个主色，不要动画。
  4. 交付：把文件发给对方或替对方打开；有意思的时刻是他们说"等等，这不应该发生"或"咦，我以为 X 会不一样"，那些是想法里的 bug，正是做原型的目的；他们想要新动作或新场景就加上，原型会不断演化。
  5. 记录答案和原型：先记答案，再按 SKILL.md（第 58 行引用 [SKILL](SKILL.md)）描述的方式收存；逻辑分支特有的对应关系：验证过的 reducer、状态机或函数组搬进真实模块（决策被吸收），HTML 外壳跟着进一次性分支，因为自包含所以放在那里随时能重新运行。
- 反模式 6 条（第 60 至 67 行）：不要加测试（需要测试的原型就不是原型）；不要接真实数据库（用内存状态，除非问题就是持久化）；不要做泛化（不考虑"以后想支持 X"）；不要把逻辑和页面搅在一起（纯模块一旦引用 DOM、`document` 或按钮处理函数就搬不走了）；不要动用框架、打包器或服务器（React 应用或开发服务器会让"可分享"落空）；不要把 HTML 外壳送进生产环境（值得留下的是它背后的逻辑模块）。

### 3.10 附属文件 UI.md 的机制（来源：`skills/engineering/prototype/UI.md`）

- 定位（第 3 至 5 行）：在单个路由上生成几个结构差异极大的 UI 变体，通过一个悬浮底栏切换；用户在浏览器里翻看，选中一个（或从每个里各取一部分），其余扔掉；如果问题是逻辑、状态而不是长什么样，走错分支了，去用 LOGIC.md（第 5 行反向引用）。
- 两种子形态（第 14 至 32 行）：强烈优先选子形态 A。理由（第 16 行）：UI 原型和应用其余部分摆在一起时才最好判断（真的页头、侧边栏、数据、信息密度），孤立的一次性路由是个真空环境，每个变体单独看都还行。子形态 A 是改造现有页面：路由已存在，各变体渲染在同一路由上，用 `?variant=` URL 查询参数控制，现有数据获取、参数和鉴权全部保留只换渲染部分；原型对象还没有页面但天然会住在某个页面里（仪表盘新板块、设置页新卡片、现有流程新步骤）时仍然是子形态 A。子形态 B 是新建页面（最后手段）：只有原型对象确实没有可寄身的现有页面时才用；按项目已有路由约定创建一次性路由，命名让人一眼看出是原型（路径或文件名带 `prototype` 这个词），同样用 `?variant=` 模式；决定用 B 之前先自查是否真的没有任何现有页面能嵌入它。
- 流程 6 步（第 34 至 105 行）：
  1. 写清问题并定下变体数 N：默认 3 个变体，上限 5（超过 5 个不再是差异极大而是噪音）；计划用一行字写在原型所在位置或文件头注释里，示例原文："设置页的三个变体，通过 `?variant=` 切换，挂在现有的 `/settings` 路由上。"
  2. 生成差异极大的变体：每个变体符合页面目的和能拿到的数据、使用项目的组件库或样式系统（TailwindCSS、shadcn、MUI、纯 CSS 都行）、有清晰的导出组件名（`VariantA`、`VariantB`、`VariantC`）；变体必须结构不同（布局、信息层级、主要操作入口不同，不只是颜色不同）；"三个微调过的卡片网格不是 UI 原型，是墙纸"（原文）；两个草稿太像就重做一个并加"不许用卡片网格"这类限制。
  3. 把它们接起来：在路由上创建切换器组件；文件里给了一段 tsx 伪代码（注释原文 `// pseudo-code, adapt to the project's framework`），核心逻辑是 `const variant = searchParams.get('variant') ?? 'A';` 然后按 variant 条件渲染 `<VariantA {...data} />` 等，最后渲染 `<PrototypeSwitcher variants={['A','B','C']} current={variant} />`；子形态 A 所有现有数据获取逻辑保持在切换器上方不动，每个变体只更换渲染出的子树；子形态 B 在 `/prototype/<name>` 下的一次性路由挂载同一个切换器。
  4. 构建悬浮切换栏：屏幕底部居中的小型固定定位栏，三个部分：左箭头（切上一个变体，到头绕回）、变体标签（显示当前变体键名，变体导出了名字就一并显示，例如 `B (Sidebar layout)`）、右箭头（切下一个，到头绕回）。行为要求：点击箭头更新 URL 查询参数（用框架的路由器，例如 Next 的 `router.replace`、React Router 的 `navigate`），让变体可以分享、刷新后保持不变；键盘左右方向键也能切换，但焦点在 `<input>`、`<textarea>` 或 `[contenteditable]` 上时不拦截方向键；视觉上要和页面区分开（高对比度胶囊形状、淡淡阴影）；生产构建里隐藏，用 `process.env.NODE_ENV !== 'production'` 或等效检查做门禁，防止误合并的原型把栏发给用户；切换栏做成共享组件，两种子形态都能复用。
  5. 交付：把 URL 和 `?variant=` 的各个键值告诉用户；最有价值的反馈通常是"我想要 B 的页头配 C 的侧边栏"（原文），那才是他们真正想要的设计。
  6. 记录答案并清理：某个变体胜出后先记答案（哪个变体、为什么），再按 SKILL.md（第 100 行引用 [SKILL](SKILL.md)）收存；胜出者并入真实代码，其余挪到一次性分支不进主干；子形态 A 把胜出者并入现有页面、从主干删掉落选变体和切换器；子形态 B 把胜出变体升级成正式路由、从主干删掉一次性路由和切换器；全套变体是一手资料要放到一次性分支上而不是直接扔掉，留在主干的变体组件和切换器会很快腐烂。
- 反模式 4 条（第 107 至 112 行）：变体只差颜色或文案（那是微调不是原型）；变体之间共享太多代码（共享一个 `<Header>` 没问题，共享一个 `<Layout>` 就前功尽弃）；让变体接真实的写操作（只读原型就够，需要写数据时接到一个桩上）；把原型直接推上生产（变体代码是在原型约束下写的，并入真实代码时要正经重写一遍）。

文档补充（`docs/engineering/prototype.md`）：
- 第 5、28 至 30 行："一次性"约束的是代码怎么写，不是承诺销毁它；两样东西留存：答案（结论加它定下来的问题）记到永久的地方（提交信息、ADR、实现用的 issue），原型提交到 main 之外的一次性 `prototype/<name>` 分支上，永不合并，实现用的 issue 上留指向该分支的上下文指针。
- 第 35 行：以前是"做出来、留下答案、扔掉代码"，现在改为把原型当第一手来源保留，最强的反对意见是"下一个会话接手工作的人手里有什么可依据的"；变的是代码存放位置，不是纪律，它仍然永不合并进 main。
- 第 38 行：逻辑分支以前构建终端应用，现在改为可分享的单一 HTML 文件，原因是终端应用只有克隆仓库、装好运行时的人才驱动得了，恰好排除了原型最需要其意见的人（设计师、产品经理、领域专家）。
- 第 22 行：一旦发现自己开始加固它（加测试、接真实数据库、为以后可能想要的情况做泛化），就已经不在做原型了。

### 3.11 research 的执行机制（来源：`skills/engineering/research/SKILL.md` 第 6 至 12 行）

- 启动一个后台代理（background agent，在独立上下文里运行、不占用你当前会话的子代理）去做调研，这样它读资料的同时你还能继续干活；启动时给它一个全新的上下文窗口。
- 后台代理的任务三条：
  1. 针对一手来源（官方文档、源代码、规范、第一方 API）调查问题，不看二手转述；每条结论都要回溯到拥有它的来源。
  2. 把发现写进一个 Markdown 文件，每条结论都注明出处。
  3. 保存到仓库已有的此类笔记存放处；遵循现有惯例，没有惯例就放到一个合理的位置并说明放在了哪里。

文档补充（`docs/engineering/research.md`）：
- 第 5 行：它不在对话里回答你，产出是一个文件；你得到的是一份可以对它反应、交给另一个代理或者扔掉的文档，而不是会话结束就消失的答案。
- 第 25 行：调研是你委派出去的跑腿活，不是你外包出去的思考；决定仍然由你做。
- 第 27 行：没有任何东西阻止后台代理再派出它自己的后台代理，这是本技能记录在案的最典型问题（详情见 2.6 节 issue #530）。
- 第 29 行：文件放哪由仓库决定不由技能决定；一次运行写一个文件。
- 第 45 行：什么算"高可信"一手来源由模型来定；技能只点名合格来源的种类，没有白名单、没有域名门禁、没有核验环节；这是技能初次被提议时声音最大的反对意见（原文引述："五个调研子代理指向垃圾来源，只会让你更快拿到五个自信的错误答案"）；你唯一的保护是每条说法上的引用，跟着走两三条，如果落在转述上而不是那个东西本身，这次运行就失败了。
- 第 53 行：与两行提示词直叫代理读文档相比，技能给两样提示词给不了的东西：后台运行让你的会话上下文保持干净；一手来源约束和带引用的文件产出每次都一样，不取决于提示词措辞。
- 第 61 行：wayfinder 在 v1.1 之后未发布的改动里，一次绘图会话为每张调研工单派出一个 `/research` 子代理并行运行；每个子代理把发现记在一条一次性的 `research/<name>` 分支上，工单里留上下文指针；调研工单是 wayfinder"一会话一张工单"规则的唯一例外，因为它们是离开工位就能跑的；已知问题：之后删掉那条分支会弄断工单里的上下文指针。
- 第 65 至 69 行"正常工作的表现"：你自己的会话一直在继续（如果你坐在那里看它阅读，说明委派没有发生）；恰好出现一个新的后台任务，名字几乎一样的第二个就是那个嵌套缺陷；出现一个新 Markdown 文件放在仓库已用来存笔记的文件夹里，代理把路径告诉你；文件里每条说法都带链接，随机跟两条落在官方文档、标准文本或源文件本身；光靠这份文件就能做出卡住的决定。

### 3.12 技能之间的引用与配合关系汇总（全部注明出处）

- implement 调用 tdd 和 code-review：`skills/engineering/implement/SKILL.md` 第 11、17 行（"调用 Skill 工具并传入"的写法）。
- implement-spec 调用 tdd 和 code-review：`skills/engineering/implement-spec/SKILL.md` 第 31、38 行；要求用户运行 setup-matt-pocock-skills：同文件第 9 行；消费 to-spec 与 to-tickets 的产出：同文件第 3 行 description。
- improve-codebase-architecture 调用 codebase-design（第 13、71 行）、grilling 和 domain-modeling（第 64 行，两次 Skill 工具调用）；读 `GLOSSARY.md` 和 `docs/adr/`（第 14、25 行）：均在 `skills/engineering/improve-codebase-architecture/SKILL.md`。
- pr 被链上位置引用：`docs/engineering/pr.md` 第 74 行写明当构建以拉取请求形式上线时，pr 位于评审和复盘之间，链条顺序是 to-spec 然后 to-tickets 然后 implement 然后 code-review 然后 pr 然后 retro；code-review 在它之前运行（PR 正文描述的应该是已评审过的差异），implement 产出正文所描述的那些提交（第 76 至 77 行）。`docs/engineering/implement.md` 第 61 行也写明当代理确实要写 PR 时由 pr 负责定正文格式。
- prototype 与 wayfinder：`docs/engineering/prototype.md` 第 13、63 至 65 行，wayfinder 的地图由决定工单组成，prototype 是工单四种类型之一；上游是 grill-me 和 grill-with-docs（盘问不动的问题转到原型，一行答案再回到访谈里），下游验证过的状态模型或界面方向成为 to-spec 的既定输入，to-spec 可以把原型产出的高信息量代码片段直接放进规格（第 67 行）。
- research 与 wayfinder：`docs/engineering/research.md` 第 73 行，wayfinder 是唯一直接调用 research 的技能，用一个 `/research` 子代理解决地图上的每张调研工单；research 为 grilling、grill-with-docs、to-spec 供料，你把它的文件带进流程。
- improve-codebase-architecture 的产出回流：`docs/engineering/improve-codebase-architecture.md` 第 56、113 行，选中候选后盘问产出的决定带进 to-spec 然后 to-tickets 然后 implement；想法从 grill-with-docs 或 to-spec 回到主构建流程。
- ask-matt 是整套技能之上的路由器：`docs/engineering/implement.md` 第 95 行、`docs/engineering/implement-spec.md` 第 86 行、`docs/engineering/improve-codebase-architecture.md` 第 113 行、`docs/engineering/pr.md` 第 79 行、`docs/engineering/prototype.md` 第 67 行、`docs/engineering/research.md` 第 73 行都有此表述。
- 跨技能调用的写法约定：`.agents/invocation.md` 第 16 至 22 行，依赖用明确指令"调用 Skill 工具并指名技能"表达，不用跨目录深层引用，不写裸的 `/skill` 提法；用户调用的技能永远不能被其他技能通过 Skill 工具触达，当步骤前置条件是用户调用的技能（例如 setup-matt-pocock-skills）时要写成让人去执行的指令。

### 3.13 docs/engineering 文档页与 SKILL.md 的关系与内容差异

- 关系（`AGENTS.md` 第 17 行）：docs 页是面向人的文档，SKILL.md 是给代理执行的指令正文；两者一一对应（`docs/engineering/<skill-name>.md` 对应 `skills/engineering/<skill-name>/SKILL.md`），技能行为改变时要按 `.agents/writing-docs.md` 重新同步文档页。docs 页会直接引用并评论 SKILL.md 的文字，例如 `docs/engineering/implement.md` 第 23 行："`SKILL.md` 写的是'规格或工单'，这会推着模型去找一个不存在的文件"，然后补充"同一个会话里就地实现"这种 SKILL.md 第一行没覆盖的情况。
- 结构差异：6 个 SKILL.md 都是祈使句式的执行步骤（做什么、什么顺序、调用哪个技能）；6 篇 docs 页统一是说明文结构（它的功能、什么时候用它、常见问题、正常工作的表现、它在体系中的位置），带 aihero.dev 词典和技能页链接，大量引用用户报告和上游 issue。
- docs 页独有的事实（SKILL.md 里没有，写教程时可作为"已知坑"素材，出处见前文各节）：implement 不关工单不勾验收框、同目录并行运行的 git 事故、token 消耗量级、无 PR 模式（`docs/engineering/implement.md`）；implement-spec 的四小时评审循环、GitHub 被阻塞数过时问题、worktree 命名撞车与 gitignore 数据跳过、与 Sandcastle 的边界（`docs/engineering/implement-spec.md`）；improve-codebase-architecture 的从不改代码声明、CDN 离线坏页、免盘问话术、`subagent_type=Explore` 对 harness 的依赖、无 TYPESCRIPT.md（`docs/engineering/improve-codebase-architecture.md`）；pr 的门的判断可信度讨论、与仓库模板的竞争、终端不渲染 Mermaid、LLM 披露声明做法（`docs/engineering/pr.md`）；prototype 的从"删掉"改为"存一手资料"的演变、终端应用改 HTML 的原因、`prototype/<name>` 分支命名、handoff 配合（`docs/engineering/prototype.md`）；research 的嵌套代理缺陷 issue #530 与 45 万 token 案例、社区"留 ADR 不留调研文件"共识、无停止标准、`research/<name>` 分支（`docs/engineering/research.md`）。
- 一处措辞差异：探索子代理的实现，中文版 `skills/engineering/improve-codebase-architecture/SKILL.md` 第 27 行写"派出一个子代理"，而 `docs/engineering/improve-codebase-architecture.md` 第 90 行记录上游原文点名了 Claude Code 的 `Agent` 工具和 `subagent_type=Explore`。
- 子代理上下文规则（`AGENTS.md` 第 27 行）：每个派发子代理的技能都写明要用全新的上下文窗口启动子代理；有些宿主环境（比如 Codex）默认分叉父对话，而分叉会继承父对话的上下文，这正是子代理本来要摆脱的东西。implement-spec 的 SKILL.md 第 15 行和 research 的 SKILL.md 第 6 行都遵守了这条。

## 四、原始术语直白清单

以下每条都给出英文原词、仓库内文件给出的中文解释或直白说明、出处路径。

- frontmatter：文件头部用 `---` 包围的 YAML 配置区（`.agents/invocation.md` 第 5 行括号解释原文）。
- disable-model-invocation：Claude Code 的 frontmatter 开关，设为 true 时只有人输入技能名字才能触发（`.agents/invocation.md` 第 5 行）。
- `policy.allow_implicit_invocation: false`：Codex 侧与 disable-model-invocation 配对的开关，写在 `agents/openai.yaml`（`.agents/invocation.md` 第 5、10 行）。
- harness：运行代理的工具环境（`docs/engineering/implement-spec.md` 第 22 行括号解释原文）；也写作"运行技能的 AI 工具"（`.agents/invocation.md` 第 10 行）、"加载并运行技能的 AI 工具，例如 Claude Code、Codex、Copilot"（`AGENTS.md` 第 11 行）。
- Skill 工具：宿主环境暴露给模型的技能调用入口；技能间依赖写成"调用 Skill 工具并传入某技能名"（`.agents/invocation.md` 第 16 至 20 行；用例见 `skills/engineering/implement/SKILL.md` 第 11、17 行）。
- spec（规格）与 ticket（工单）：implement 的两类输入（`skills/engineering/implement/SKILL.md` 第 3 行；docs 页链接到 aihero.dev 词典页）。
- tracer bullet 工单：曳光弹式的纵向切片，先打通全链路的小任务，大小按装进一个全新上下文窗口来定（`skills/engineering/README.md` 第 15 行括号解释；`docs/engineering/implement.md` 第 41 行）。
- seam（接缝）：你在那里观察行为、但不伸进内部的公开边界，测试放在接缝上（`docs/engineering/implement.md` 第 45 行）；也是 improve-codebase-architecture 使用的 codebase-design 词汇之一（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 13 行）。
- 集成分支（integration branch）：implement-spec 里整份规格落地的那一条分支，所有实现者子代理的工作都合并进它（`skills/engineering/implement-spec/SKILL.md` 第 11 行）。
- 任务图与前沿（frontier）：工单彼此之间有阻塞关系构成一张图；前沿是永远存在的、可以领取的工单集合，即所有前置项都已落地的工单（`skills/engineering/implement-spec/SKILL.md` 第 13 行；`docs/engineering/implement-spec.md` 第 5 行）。
- 上下文指针（context pointer）：指向规格、工单、调研笔记和之前提交的引用；指针已经能取到的信息不重复传，让子代理提示词保持很小（`skills/engineering/implement-spec/SKILL.md` 第 17 行；`docs/engineering/implement-spec.md` 第 34 行）。
- worktree（工作树）：同一仓库的另一份工作目录（`docs/engineering/implement-spec.md` 第 3 行括号解释原文）；worktree 里只有 git 跟踪的内容（同文件第 68 行）；`refs/stash` 在 worktree 之间共享（`docs/engineering/implement.md` 第 57 行）。
- 子智能体 / 子代理（subagent）：由技能派生出来独立干活的代理（`AGENTS.md` 第 27 行括号解释原文）；implement-spec 细分出探索子智能体、实现者子智能体、合并者子智能体三种角色（`skills/engineering/implement-spec/SKILL.md` 第 25、29、34 行）。
- 后台代理（background agent）：在独立上下文里运行、不占用你当前会话的子代理（`skills/engineering/research/SKILL.md` 第 6 行括号解释原文）。
- 全新的上下文窗口：仓库对所有派发子代理的技能的统一要求，防止宿主环境分叉父对话时继承上下文（`AGENTS.md` 第 27 行）。
- 深模块 / 浅模块：深模块把大量行为放在一个小而稳的接口后面；浅模块通过一个和底下代码差不多宽的接口把实现暴露出来（`docs/engineering/improve-codebase-architecture.md` 第 36 行）；做深机会是把浅模块改造成深模块的重构方案（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 9 行）。
- codebase-design 词汇表：module（模块）、interface（接口）、depth（深度）、seam（接缝）、adapter（适配器）、leverage（杠杆）、locality（局部性），报告必须原样使用，禁止漂移成 component、service、API、boundary（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 13 行；`HTML-REPORT.md` 第 110 至 112 行）。
- 删除测试（deletion test）：把可疑的浅模块删掉，看复杂度是集中收拢还是只是换个地方；回答"会集中"才是做深的信号（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 35 行；`docs/engineering/improve-codebase-architecture.md` 第 7 行）。
- YAGNI：你不会需要它，不做当下用不到的事（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 20 行括号解释原文）。
- ADR：架构决策记录，存放在 `docs/adr/`，记录不应该被重新翻案的决策（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 14 行；`docs/engineering/improve-codebase-architecture.md` 第 30 行）。
- `GLOSSARY.md`：项目的领域术语表，为好接缝提供命名；本批技能里 improve-codebase-architecture 会读写它，pr 要求正文用它的领域语言（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 14、68 行；`skills/engineering/pr/SKILL.md` 第 37 行）。
- design-it-twice：同一设计做两版，codebase-design 技能的并行子代理模式（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 71 行括号解释原文）。
- CDN：内容分发网络（`docs/engineering/improve-codebase-architecture.md` 第 66 行括号解释原文）；报告从 CDN 加载 Tailwind 和 Mermaid，打开时需要联网（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 41 行）。
- SRI 哈希：一种校验脚本内容完整性的机制（`docs/engineering/improve-codebase-architecture.md` 第 66 行括号解释原文）。
- 推荐强度徽章：`Strong`（强烈推荐）、`Worth exploring`（值得探索）、`Speculative`（推测性）（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 50 行；含义表见 `docs/engineering/improve-codebase-architecture.md` 第 46 至 50 行）。
- 单向门 / 双向门（one-way door / two-way door）：单向门不可回退，双向门可回退；涉及破坏性操作或难以逆转的决策的改动是单向门（`skills/engineering/pr/SKILL.md` 第 168 行）。
- 爆炸半径 / 影响范围（blast radius）：这个 PR 引入的改动的潜在影响范围，例如布局偏移、下游使用方被破坏、移动端适配问题（`skills/engineering/pr/SKILL.md` 第 170 行）。
- Summary / Evidence / Merge Danger：pr 模板的三个小节名，中文文档分别译作改动摘要、证据、合并风险，模板里保留英文原标题（`skills/engineering/pr/SKILL.md` 第 14 至 33 行；`docs/engineering/pr.md` 第 3 行）。
- S 级 / A 级证据：截图是 S 级（最高级）证据，基于执行的证据（测试结果、控制台输出）是 A 级（`skills/engineering/pr/SKILL.md` 第 162 至 164 行）。
- draft PR：草稿拉取请求；implement-spec 在跟踪器通过 PR 关闭工作或用户要求 PR 时，于第一次合并之后开一个 draft PR（领先 main 零提交的分支开不了）（`skills/engineering/implement-spec/SKILL.md` 第 27 行）。
- 快进合并：实现者在报告完成前把集成分支最新提交合并进自己的分支，使落地时是一次快进合并（`docs/engineering/implement-spec.md` 第 30 行）。
- reducer：化简函数，接收当前状态和动作、返回新状态，签名 `(state, action) => state`（`skills/engineering/prototype/LOGIC.md` 第 28 行括号解释原文）。
- 引导式走查：逻辑原型 HTML 页面里的一组场景，每个标签页一个，先大白话描述场景，再按顺序列出要按的真按钮，开始时重置到已知初始状态（`skills/engineering/prototype/LOGIC.md` 第 46 行）。
- `?variant=` 模式：UI 原型用 URL 查询参数控制同一路由上渲染哪个变体（`skills/engineering/prototype/UI.md` 第 20、28 行）。
- 悬浮切换栏：屏幕底部居中的小型固定定位栏，含左箭头、变体标签、右箭头，生产构建里用 `process.env.NODE_ENV !== 'production'` 或等效检查隐藏（`skills/engineering/prototype/UI.md` 第 79 至 90 行）。
- 一手资料 / 第一手来源（primary source）：research 语境指官方文档、源代码、规范、第一方 API，每条结论回溯到拥有它的来源（`skills/engineering/research/SKILL.md` 第 10 行）；prototype 语境指原型本身作为答案由来的可运行证据被保留（`docs/engineering/prototype.md` 第 30、35 行）。
- vibe coding：凭感觉生成，不写规格、边聊边让 AI 出代码（`docs/engineering/improve-codebase-architecture.md` 第 19 行括号解释原文）。
- afk：离开工位（`docs/engineering/implement-spec.md` 第 64 行链接词典；`docs/engineering/research.md` 第 61 行）。
- effort：推理投入程度（`docs/engineering/implement.md` 第 69 行括号解释原文）。
- token：模型消耗的文本计量单位，docs 用例："一张工单烧掉 15 万 token"、"超过 10 万 token 是正常现象"（`docs/engineering/implement.md` 第 67 至 69 行）、"三次重叠的运行里花了大约 45 万 token"（`docs/engineering/research.md` 第 35 行）。
- 清空上下文（clearing）：一次运行覆盖一张工单，运行之间丢弃上一张工单的上下文再开新会话（`docs/engineering/implement.md` 第 15、41 行）。
- 会话（session）与上下文窗口（context window）：docs 页链接到 aihero.dev 词典条目；用法实例是"一个会话一张工单"与"装进一个全新上下文窗口"（`docs/engineering/implement.md` 第 15、41 行）。
- Mermaid：报告里从 CDN 加载的画图库，画调用图、依赖、时序这类图结构（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 41 行；`HTML-REPORT.md` 第 15 行的 ESM 导入地址）；GitHub 和 GitLab 会渲染 PR 描述里的 Mermaid 块，终端不会（`docs/engineering/pr.md` 第 47 行）。
- Tailwind：报告从 CDN 加载的样式库（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 41 行；`HTML-REPORT.md` 第 13 行 `<script src="https://cdn.tailwindcss.com"></script>`）。
- show-me：pr 技能 Summary 视觉形式菜单的来源技能，作者 Dex Horthy，组织 Humanlayer；pr 不把它当技能依赖，内容直接复制进来（`skills/engineering/pr/CREDITS.md`；frontmatter `metadata.credits` 见 `skills/engineering/pr/SKILL.md` 第 4 至 9 行）。

## 可直接进教程的素材速查

- 典型调用命令：`/implement #42`、`/implement-spec`（配一个指向规格的 issue 编号或文件路径）、`/improve-codebase-architecture`、`/pr`、`/prototype`、`/research`；歧义消除写法 `owner/repo#2` 或直接传 issue URL（`docs/engineering/implement.md` 第 15、73 行；`docs/engineering/implement-spec.md` 第 40 行）。
- 报告文件路径与打开命令：写入 `<tmpdir>/architecture-review-<timestamp>.html`，`$TMPDIR` 读不到用 `/tmp`，Windows 用 `%TEMP%`；打开命令 `xdg-open <path>`（Linux）、`open <path>`（macOS）、`start <path>`（Windows）（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 39 行）。
- 热点扫描命令原文：`git log --oneline`（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 23 行）。
- UI 原型启动命令示例：`pnpm <name>`、`python <path>`、`bun <path>`（`skills/engineering/prototype/SKILL.md` 第 22 行）。
- pr 模板全文可直接摘录自 `skills/engineering/pr/SKILL.md` 第 14 至 33 行的 markdown 代码块；Summary 七种视图的示例代码块在第 45 至 150 行。
- UI 原型切换器的 tsx 伪代码在 `skills/engineering/prototype/UI.md` 第 60 至 71 行；Mermaid flowchart 示例在 `skills/engineering/improve-codebase-architecture/HTML-REPORT.md` 第 65 至 76 行；HTML 页面骨架在同文件第 7 至 34 行。
- "正常工作的表现"小节六篇 docs 都有，可直接用作教程的自检清单（`docs/engineering/implement.md` 第 77 至 81 行；`docs/engineering/implement-spec.md` 第 72 至 76 行；`docs/engineering/improve-codebase-architecture.md` 第 98 至 103 行；`docs/engineering/pr.md` 第 67 至 70 行；`docs/engineering/prototype.md` 第 54 至 59 行；`docs/engineering/research.md` 第 65 至 69 行）。
