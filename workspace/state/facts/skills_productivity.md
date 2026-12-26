# skills_productivity 事实笔记

说明：本笔记所有相对路径都以 `/home/chenbing/git/mattpocock-skills-workflow/workspace/output/mattpocock-skills-zh/` 为根。所有引文均摘自中文版源码文件，未做改写。代码块为源码原样摘录。

---

## 一、模块定位与入口

### 1.1 模块定位

- `skills/productivity/README.md` 第 1 至 3 行原文：`# 效率工具`，`通用的工作流程工具，不针对具体代码。`
- 本批共 7 个技能：grill-me、grilling、handoff、teach、to-questionnaire、wait-what、writing-for-agents。每个技能目录里有一个 `SKILL.md` 和一个 `agents/openai.yaml`；teach 另有 3 个 FORMAT 文件，writing-for-agents 另有 1 个 `SKILL-MECHANICS.md`。
- `docs/productivity/` 下有同名 7 篇文档，是写给人看的说明页；`skills/productivity/*/SKILL.md` 是写给智能体执行的指令文件。两者关系详见 3.8 节。

### 1.2 入口与调用方式分组

`skills/productivity/README.md` 把 7 个技能分成两组（第 5 至 20 行）：

- 用户手动调用（README 原文：`只有你亲手输入名字才能触发（Claude Code 里是 disable-model-invocation: true；Codex 里是 agents/openai.yaml 中的 policy.allow_implicit_invocation: false）`）：grill-me、handoff、teach、to-questionnaire、wait-what，共 5 个。
- 模型可调用（README 原文：`模型或用户都能触发（description 里写了丰富的触发说法，方便模型主动找到它们）`）：grilling、writing-for-agents，共 2 个。

调用方式的底层机制在 `.agents/invocation.md`：

- 用户调用的技能：frontmatter（文件头部用 `---` 包围的 YAML 配置区）里设 `disable-model-invocation: true`，同时 `agents/openai.yaml` 里设 `policy.allow_implicit_invocation: false`；它的 `description` 是给人看的一行摘要，去掉触发词列表。
- 模型调用的技能：不写 `disable-model-invocation`，`openai.yaml` 不写 `policy` 块；`description` 是给模型看的，保留丰富触发措辞。
- `.agents/invocation.md` 第 8 行：用户调用的技能可以调用模型调用的技能，但永远不能触达另一个用户调用的技能；其他技能也不能调用用户调用的技能。
- `.agents/invocation.md` 第 20 行：Skill 工具一次调用只接受一个技能，需要两个技能就是两次调用。

### 1.3 七个技能的 openai.yaml 事实（全部原样）

| 技能 | interface.display_name | interface.short_description | policy 块 |
| --- | --- | --- | --- |
| grill-me | "Grill Me" | "Sharpen a plan through interview" | `allow_implicit_invocation: false` |
| grilling | "Grilling" | "Stress-test thinking a round of questions at a time" | 无 |
| handoff | "Handoff" | "Compact a conversation into a handoff" | `allow_implicit_invocation: false` |
| teach | "Teach" | "Learn a concept in a guided workspace" | `allow_implicit_invocation: false` |
| to-questionnaire | "To Questionnaire" | "Front-load questions into a doc for someone to answer" | `allow_implicit_invocation: false` |
| wait-what | "Wait What" | "Re-pitch that: simpler, with the context I'm missing" | `allow_implicit_invocation: false` |
| writing-for-agents | "Writing for Agents" | "Write documents agents consume" | 无 |

来源：`skills/productivity/*/agents/openai.yaml` 七个文件。注意 `short_description` 在中文版里仍保留英文（属于 Codex 界面元数据）。`.agents/invocation.md` 第 10 行要求两边保持同步：一个技能在两个宿主环境里要么都是用户调用，要么都不是。

### 1.4 技能之间的依赖入口

- `skills/productivity/grill-me/SKILL.md` 正文只有一句：`调用 Skill 工具，传入 "grilling"。` 所以 grill-me 依赖 grilling。
- `skills/engineering/grill-with-docs/SKILL.md` 正文只有一句：`调用 Skill 工具两次，分别传入 "grilling" 和 "domain-modeling"。` 所以 grill-with-docs 依赖 grilling 和 domain-modeling 两个技能。
- `docs/productivity/writing-for-agents.md` 第 70 行：writing-for-agents 唯一的直接调用方是 retro（retro 在提议任何引导文件或技能之前都会加载它）。
- `skills/productivity/wait-what/SKILL.md` 引用仓库里的 `GLOSSARY.md` 与 `GLOSSARY-MAP.md` 两个外部文件（不是本批技能内部文件）。
- `docs/productivity/grilling.md` 第 86 行列出 grilling 的全部使用方：grill-me、grill-with-docs 是两个用户调用入口；wayfinder 用它处理决定工单；triage 用它把模糊报告盘成可执行报告；improve-codebase-architecture 在选定候选后用它走设计树。

---

## 二、具体用法

### 2.1 grill-me

frontmatter 原文（`skills/productivity/grill-me/SKILL.md`）：

```
---
name: grill-me
description: 用不留情面的连续追问打磨一份计划或设计。
disable-model-invocation: true
---
```

- 调用命令：`/grill-me`（docs/productivity/grill-me.md 第 9 行：`你输入 /grill-me 来调用；智能体不会自己去用它`）。
- 什么时候用：`docs/productivity/grill-me.md` 第 11 行：只要冒出一个值得认真对待的想法（一个功能、一个产品方向、一个业务决定、一篇稿子），就尽早用它，远早于你想清楚它涉及什么；想法模糊不是再等等的理由。第 9 行：要在一个全新对话里启动它，不要在智能体已经写好计划的对话上叠加使用。第 19 行：把计划模式（plan mode）关掉，因为计划模式会催智能体赶紧产出计划，而你要的是它继续提问。
- 什么时候不用：第 11 行：如果你已经能精确说清这件事，就不需要再盘问了。第 15 至 17 行给出三选一：不在代码仓库、不写文件、主题不限时用 grill-me；有代码库可对照时用 grill-with-docs（有状态，写 `GLOSSARY.md` 和 ADR）；一次会话装不下的大工程用 wayfinder。第 35 行：需要"先看到一个能反应的东西"才能回答的问题（例如交互手感）问不出来，应停止盘问，用 prototype 做用完即弃的版本再回来。
- 输入输出：输入是一个粗糙的想法（口头描述即可，无需已有计划）；输出无文件，`docs/productivity/grill-me.md` 第 5 行：它是无状态的（stateless，不保存任何状态），不写文件，也不留下工作区，唯一成果是你脑子里一个更清楚的想法。
- 使用姿势（docs/productivity/grill-me.md 第 21 至 29 行）：失败姿势是被动，连答四十个"同意"最后拿到智能体写、你只点头的计划；主动的意思是掌舵，细节不够就顶回去，范围跑偏就直说，真不知道就答"我不知道"。
- 结束后去向：第 65 行：写规格之前不要开新会话，把同一个对话直接交给 to-spec。

### 2.2 grilling

frontmatter 原文（`skills/productivity/grilling/SKILL.md`）：

```
---
name: grilling
description: 围绕一个计划、决策或想法对用户不留情面地连续追问。当用户想给自己的思路做压力测试，或者用了任何带 grill 字样的触发说法时使用。
---
```

- 无 `disable-model-invocation`，属于模型可调用；description 里写明触发条件（想给思路做压力测试，或用了带 grill 字样的说法）。
- 调用命令：`/grilling`。`docs/productivity/grilling.md` 第 9 行：在盘问家族里它是唯一由模型调用的技能，所以你很少直接输入它，通常是你输入过的某个技能替你调用它。第 11 行：直接输入 `/grilling`，你得到的就是这套纯粹的提问，没有别的。
- 什么时候用：第 13 至 19 行的选择表：不在工作目录里用 grill-me；在工作目录里用 grill-with-docs；一次会话装不下的工程用 wayfinder；靠谈解决不了的（长什么样、什么手感）用 prototype；你自己写的技能需要一套提问时，在那个技能里调用 `/grilling`，不要再写一套提问。
- 改回一次一问的官方配置（docs/productivity/grilling.md 第 45 至 52 行）：在全局 `CLAUDE.md` 里加一行：

```
When grilling, ask one question at a time.
```

  文档明确说这是官方支持的设置，不是绕路子的偏方；有用户读得慢、用第二语言工作或靠顺序格式集中注意力，反馈一次一问效果更好。
- 数量参考：第 5 行：十三个问题通常分三轮左右问完，而不是十三轮。`docs/productivity/grill-me.md` 第 49 行：数轮次不数问题，四轮里问出四十六个问题是一场普通会话。
- 安装依赖（docs/productivity/grilling.md 第 69 至 70 行）：`grill-me` 是只有单行内容的技能，全部正文就是跑一场 `/grilling` 会话，所以只装 grill-me 不装 grilling 会什么都没发生；grill-with-docs 同理且还额外需要 domain-modeling。

### 2.3 handoff

frontmatter 原文（`skills/productivity/handoff/SKILL.md`）：

```
---
name: handoff
description: 把当前对话压缩成一份交接文档，让另一个智能体接手。
argument-hint: "下一个会话要用来做什么？"
disable-model-invocation: true
---
```

- 调用命令：`/handoff`，可带参数。`docs/productivity/handoff.md` 第 9 行：传一句关于下个会话要干什么的说明，技能就会按这个目的写文档。SKILL.md 第 18 行：如果用户传了参数，把它当作对下一个会话重点的描述，并据此调整文档内容。
- 什么时候用（docs/productivity/handoff.md 第 11 至 19 行）：触发场景有四个且只有四个：1. 更换宿主工具（例如从 Claude 换到 Codex），因为新宿主工具看不到旧上下文；2. 换到另一个目录或仓库（常见是原型目录）；3. 把工作发给同事；4. 分叉一个阶段中途发现的支线任务（你继续干活，第二个智能体接手分叉）。
- 什么时候不用：第 5 行：如果没有任何东西要转移，你就不需要交接文档；留在当前会话、`/clear`、子智能体和 `/compact` 覆盖了阶段收尾的常规场景。第 39 行：继续做同一个任务是 compact，不是 handoff；`/handoff` 的摘要并不会更好，它的优势是结果是一个文件，能带去 `/compact` 到不了的地方。
- 输出：一个 Markdown 文件，写进操作系统临时目录（SKILL.md 第 8 行：`$TMPDIR`，没有就用 `/tmp`；Windows 上是 `%TEMP%`），不放当前工作区。
- 交给下一个智能体的操作（docs/productivity/handoff.md 第 51 行）：打开新会话，把它指向那个路径：先读这个文件，然后继续。要指向文件，不要把摘要粘进 shell 命令里；当摘要含有反引号或 `$(...)` 时，拼进 `claude "<summary>"` 会被 shell 改坏，通常结果是不报错、静默截断。
- 持久化提醒（第 47 至 48 行）：有些环境会在会话之间清理临时目录（Codex 是被反馈过的情况），重启机器也会清空 `/private/tmp`；如果下个会话不是在一小时内开始，文件一写出来就自己拷到能长期保存的地方。
- 分叉用法（第 22 至 28 行）：这是最常被跳过的用法；你留在自己的会话里，把积累起来的上下文复制一份交给并行工作的第二智能体；prototype 的绕道用法就是这样：交接给一个原型会话，拿到答案，把答案交回来，在原线程里引用它。

### 2.4 teach

frontmatter 原文（`skills/productivity/teach/SKILL.md`）：

```
---
name: teach
description: 在这个工作区里教用户一项新技能或新概念。
disable-model-invocation: true
argument-hint: "你想学点什么？"
---
```

- 调用命令：`/teach`。`docs/productivity/teach.md` 第 62 行：课程状态存在文件夹里，不在对话里；常见做法是在工作区开一个新会话，输入：

```
/teach next lesson for <主题>
```

  同一页说三种做法都行得通：留在同一个会话、在新会话里重新调用 `/teach`、在同一个文件夹开新会话；每节课是一次独立调用。
- 什么时候用（docs/productivity/teach.md 第 11 至 20 行）：当学习本身就是项目时用它：一门语言、一个框架、一个你刚加入的代码库、瑜伽、着色器、一张认证。选择表：花几周学一个主题、会话之间有积累用 teach；在当前会话里解释一个概念直接问；上一条消息没讲明白换说法重讲用 wait-what；打磨已有思考用 grill-me；要一份带引用的文档用 research；盘问中途冒出想学的东西，用 handoff 转去教学工作区再 teach。
- 什么时候不用：第 11 行：它不是顺手解释一个概念的工具。
- 前置条件（第 22 至 24 行）：要在你愿意整个交给单一主题的地方运行它，别放进你正在做的项目里；单独的仓库是最好的家，比全局的 `~/.learnings/` 文件夹或者工作项目本身都好；专门的仓库还方便把课程提交进版本库做团队共享。
- 输出：一整个目录的工作区（文件清单见 3.4 节），核心产物是 `./lessons/*.html` 课程文件。SKILL.md 第 55 行：如果条件允许，运行一条命令行命令替用户打开课程文件（源码未指定具体命令）。

### 2.5 to-questionnaire

frontmatter 原文（`skills/productivity/to-questionnaire/SKILL.md`）：

```
---
name: to-questionnaire
description: 把你一个人回答不完整的决策变成一份问卷，交给别人填写。
disable-model-invocation: true
---
```

- 调用命令：`/to-questionnaire`（docs/productivity/to-questionnaire.md 第 9 行）。
- 什么时候用（第 11 至 18 行）：当一个决定卡在只存在于另一个特定的人脑子里的知识上时用它：客户、领域专家、掌握业务规则的高管、不在同一团队的同事。选择表按"答案在哪"：在你自己脑子里只是没理清除用 grill-me；在代码库里用 grill-with-docs；在别人脑子里用 to-questionnaire；还没在任何人的脑子里、需要先有个看得见的东西来反应用 prototype。
- 最常见场景（第 20 行）：一场盘问会话卡住了，因为它提出的一些问题轮不到你回答；在同一个对话里运行 `/to-questionnaire`，把那些问题带下线处理，拿到答案再回来继续。
- 输出：当前目录下的 `to-questionnaire-<slug>.md`（slug 取自主题），并报告文件路径（SKILL.md 第 16 行）。没有准备工作、没有工作区、没有要配置的东西（docs 第 29 行）。
- 不做的事（docs 第 57 至 58 行）：它不会把问卷发到任何地方（Slack、issue 跟踪系统、邮件都不发）；投递是你的事。第 46 行：它没有摄取阶段，不会主动去读你的盘问会话；它在盘问之后好用，是因为你在同一个对话里运行它，会话已经在上下文里。第 49 行：不能按收件人拆分，三个人各握一部分答案就跑三次。第 52 行：不做依赖式分支，输出是静态文档。

### 2.6 wait-what

frontmatter 原文（`skills/productivity/wait-what/SKILL.md`）：

```
---
name: wait-what
description: "停。刚才那条消息我没看懂：重新讲一遍。"
disable-model-invocation: true
---
```

- 调用命令：`/wait-what`。SKILL.md 正文全文（除 frontmatter 外只有一段）：

```
等一下，我没明白你现在讲到哪了。重新讲一遍：给我补一点上下文，用 ASD-STE100 简明技术英语（一种为降低阅读难度而制定的受控英语写作规范）来说，并使用 `GLOSSARY.md` 里的统一术语（如果仓库里有多份，就按 `GLOSSARY-MAP.md` 找到该用的那一份）。
```

- 什么时候用（docs/productivity/wait-what.md 第 9 至 11 行）：一发现自己在扫读就用它，比如智能体开始用它自造的术语、一句话塞五个缩写、解释一个你从没见过前提的决定；它修的是你已经身处其中的对话。第 9 行：智能体不会自己去用它，也不应该，只有你知道自己是什么时候开始跟不上的。
- 什么时候不用（换别的）：第 11 行：想让这些术语根本不出现，用 grill-with-docs，它会提前建立共享语言。
- 依赖条件：第 23 至 25 行：正文复用你全局 `CLAUDE.md` 和项目 `GLOSSARY.md` 里已有的引导词；如果你没有 `GLOSSARY.md`（也没有 `GLOSSARY-MAP.md` 指向一份），技能照样能用，你损失的只是领域词汇那一半。
- 输出：同一个会话里重讲过的内容，不写文件。第 19 行：技能里写的是重讲那个内容，不是"上一条消息"；让你掉队的东西通常比一个段落大，往回退多远由智能体决定。

### 2.7 writing-for-agents

frontmatter 原文（`skills/productivity/writing-for-agents/SKILL.md`）：

```
---
name: writing-for-agents
description: 给智能体写文档。当创建或编辑技能文件，或修改 AGENTS.md、CLAUDE.md 时使用。
---
```

- 无 `disable-model-invocation`，模型可调用；`docs/productivity/writing-for-agents.md` 第 11 行：输入 `/writing-for-agents`，或者当你在创建、编辑技能，或修改 `AGENTS.md`、`CLAUDE.md` 时，智能体自己去用。
- 适用范围（docs 第 3 至 13 行）：一个技能、一份 `AGENTS.md` 或 `CLAUDE.md`、一份规格、一段运行时提示词、一份 README，任何智能体会读的文档；其余一切智能体会读的东西手动调用它：你的文档、规格、工单、系统提示词和 AFK（离开键盘时跑的）提示词；判断标准就一个问题：智能体会不会读它。第 13 行：想弄清一个代码库有什么，用 grill-with-docs；这份参考资料管的是文档怎么被读，不是文档知道什么。
- 历史（docs 第 7、34 至 35 行）：它在 v1.1 之前叫 `writing-great-skills`；没有别名，按新名字重装。
- 输出：不产出文件；它是参考文档，用于写新文档或审查已有文档。docs 第 41 行：能直接让智能体替你写，但没人管着它会产出啰嗦的东西；用这份参考资料审那份草稿，它的大部分价值来自那遍审查。

---

## 三、内部机制

### 3.1 grilling 的执行机制（`skills/productivity/grilling/SKILL.md` 全文机制）

按 SKILL.md 正文逐条列出：

1. 目标（第 6 行）：对用户连续追问，不留情面，直到双方达成一致理解；把整个过程组织成一棵设计树：每个决策都会分叉出挂在它下面的后续决策。
2. 轮次与前沿（第 8 行）：按轮次推进这棵树。前沿是所有前置条件已经定下来的决策：也就是你现在就能问、不需要靠猜那些还没听到的答案的问题。一轮要把整个前沿问完：给每个问题编号，并给出你推荐的答案。然后等用户回答完，再进入下一轮。
3. 每轮输出格式（第 10 至 22 行，源码原样摘录，其中问题行以问号 emoji 开头、推荐答案行以右向箭头 emoji 开头）：

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

4. 推荐答案措辞规则（第 24 行）：每个问题的措辞要让用户回答"是"就等于接受你的推荐答案。
5. 树的重排（第 26 行）：用户每答完一轮，树就会重排：定下来的决策把前沿向外推，解锁依赖它们的问题；重新计算前沿，问下一轮；如果一个问题的答案依赖本轮还没回答的另一个问题，它属于后面的轮次，不属于本轮。
6. 事实与决策分工（第 28 行）：查事实是智能体的工作，绝不是用户的；当某个前沿问题需要从环境（文件系统、工具等）里查一个事实时，派一个带全新上下文窗口的子智能体去查；凡是能自己查到的东西都不要去问用户；决策归用户：把每个决策交给用户定，然后等待。
7. 结束条件（第 30 行）：前沿清空时，会话才算结束：设计树的每个分支都走过，每个事实都查过，没有任何东西还在被默默假设；在用户确认双方达成一致理解之前，不要照着结论动手做事。

`docs/productivity/grilling.md` 对机制的补充事实：

- 格式的用途与已知毛病（第 27 行）：这个格式让你可以按编号回答整轮（"1 同意，2 选第二个，3 不行，原因如下"）；已知毛病是推荐答案有时会反过来反对问题本身的措辞，这时同意推荐答案就等于对问题回答"不"，碰到这种情况针对推荐答案作答并说明这一点。
- 前沿的局限（第 31 行）：前沿是智能体凭判断挑出来的，不是从一张图上算出来的；它可能把两个问题放进同一轮，之后才发现其中一个答案本应改变另一个问题；唯一补救办法是你告诉它，它会在下一轮重新打开受影响的分支。
- 确认关卡会被弱模型跳过（第 60 至 61 行）：技能完成的标志是你说双方理解一致，不是前沿清空；更弱、更快的模型会把"问到理解一致为止"压缩成几个问题加一份大纲；可靠办法是在你自己的 `AGENTS.md` 或 `CLAUDE.md` 里写一行，告诉智能体未经许可不许开始实现。
- 自问自答缺陷（第 63 至 64 行）：最容易出这种情况的场合是另一个技能调用 grilling 去处理一张工单，智能体把那项任务当成了继续推进的许可；这也是没有异步模式的原因：一场没人回答的盘问会话，产出的是智能体的观点，不是你的。
- 问题数量上限（第 66 至 67 行）：不能设，且上限被有意排除在范围外；设计好的控制方式是直接说话，告诉它收尾；会话特别长通常是范围太大，把工作拆开逐块盘问。`docs/productivity/grill-me.md` 第 52 行补充：超长会话会滑进笨区（dumb zone，模型表现开始变差的区间）：上下文窗口被填满到一定程度，问题的质量就开始下降。
- 加载缺陷（第 72 至 73 行）：一个技能提到另一个技能的名字，并不能可靠地让那个技能被加载；grill-with-docs 提到了两个（grilling 和 domain-modeling）；症状是一场会话一口气问出所有问题且没有推荐答案，这说明模型在即兴编一套提问；直接问智能体有没有加载 grilling 和 domain-modeling 通常能把会话救回来。
- 历史（第 54 至 55 行）：`/batch-grill-me` 并进了 grilling；按轮提问曾是独立技能，后来移进 grilling 本身，于是所有建立在这个原语之上的技能（grill-me、grill-with-docs、triage、wayfinder）一次性都获得了它。
- 模型选择（docs/productivity/grill-me.md 第 67 至 68 行）：盘问比大多数技能更依赖模型，因为它依赖模型自身关于系统如何出问题的知识，用你手上最好的那个；实现环节主要跟着上下文走，用便宜点的模型就够了。

### 3.2 grill-me、grilling、grill-with-docs 三者关系

- 角色划分（`docs/productivity/grilling.md` 第 86 行）：grilling 是一个原语（primitive，供其他技能复用的基础件），是这套提问方法的唯一权威出处，集中放在一处，让每个需要提问的技能都来用它，而不是各自另编一套；grill-me 和 grill-with-docs 是它的两个用户调用入口。
- grill-me 是入口、grilling 是被引用方：`skills/productivity/grill-me/SKILL.md` 正文只有一句 `调用 Skill 工具，传入 "grilling"。`；`docs/productivity/grill-me.md` 第 74 行：两个技能底层都用 grilling，grill-me 是其中不留任何状态、由用户调用的入口。
- grill-me 与 grill-with-docs 的唯一区别（docs/productivity/grill-me.md 第 74 行）：可携带性；grill-with-docs 跑的是同一套提问，但它会读一个代码库来对照，并把学到的内容记成 `GLOSSARY.md` 和 ADR。`docs/engineering/grill-with-docs.md` 第 5 行确认：grill-with-docs 是有状态的（stateful），一个词定下来时立刻写进 `GLOSSARY.md`，一个决定过了三道门槛时写成一份 ADR。
- grilling 与 `docs/engineering/grill-with-docs.md` 的关系：该文档第 27 行写明 grill-with-docs 自己的 `SKILL.md` 只有一行，把工作委派给 grilling（提供盘问）和 domain-modeling（提供写入），只装 grill-with-docs 得到的是一个干不了活的技能；第 82 行写明 grill-with-docs 是主构建链的起点，链条顺序为：grill-with-docs，然后 to-spec，然后 to-tickets，然后 implement，然后 code-review，然后 retro。
- 文档内容分工表（`docs/productivity/grilling.md` 第 33 至 41 行，原表三行）：设计树、前沿、轮次、问题格式、事实与决定的分工在 grilling 这一页；一场会话该跑多久、聊不出来的问题怎么办、怎么避免全程点头在 grill-me 页；什么内容写进 `GLOSSARY.md`、什么内容变成 ADR 在 grill-with-docs 页。

### 3.3 handoff 的内部机制（`skills/productivity/handoff/SKILL.md` 正文逐条）

1. 产出与位置（第 8 行）：写一份交接文档，总结当前对话，让一个全新的智能体能接着干；保存到用户操作系统的临时目录（`$TMPDIR`，没有就用 `/tmp`；Windows 上是 `%TEMP%`），不要放在当前工作区里。
2. 时间与核实（第 10 行）：文档开头写上你写它的日期和时间，并告诉下一个智能体：所有内容在当时是真实的，但现在可能已经变化，动手之前先核实各项状态（分支、PR、issue）。
3. 建议技能部分（第 12 行）：文档里要包含一个"建议技能"部分，写明下一个智能体应该用 Skill 工具调用哪些技能。
4. 引用而非复制（第 14 行）：不要重复其他产物里已经记录的内容（规格说明、计划、ADR（架构决策记录）、issue、提交、diff），改为用路径或 URL 引用它们。
5. 脱敏（第 16 行）：去掉所有敏感信息，例如 API 密钥、密码或个人身份信息。
6. 参数（第 18 行）：如果用户传了参数，把它当作对下一个会话重点的描述，并据此调整文档内容。

docs 页补充机制（`docs/productivity/handoff.md`）：

- 第 32 至 34 行：文档携带活跃的线程（正在进行什么、为什么、下一步是什么）；它有意不携带任何已经写下来的东西，这让文件保持小，也让敲定的细节只存一处，不会出现两份逐渐对不上的拷贝。
- 第 28 行：阶段边界的五个选项里有三个各保一样东西：`/compact` 保住你的意图，`/clear` 什么都不保，`/handoff` 保住工作的可转移性。
- 第 41 至 42 行：compact、clear、handoff 三者都把第一手资料（primary source，对话发生时的原貌）变成第二手资料（secondary source，对话的摘要）；唯一不做这个转换的选项是继续，所以先排除它。
- 第 53 至 54 行：`/branch`、`--fork-session` 与本技能相近但不相同：fork 继承上下文的精确拷贝；这个技能产出的是针对一个说清楚的下一任务的定向压缩，放在文件里；fork 够用时（同一台机器、同一个宿主工具、同一个目录）fork 更省事。
- 第 56 至 57 行：`CLAUDE.md` 与交接文档的取舍标准：先问它下个月还成立吗；反复解释的事实进 `CLAUDE.md`，做了一半的任务进交接文档。
- 第 59 至 60 行：针对"只记做了什么，不记为什么"的批评，两个做法：一是传参数让技能保留跟那个目的相关的推理；二是交出去之前自己读一遍，把只是假设的内容降级为假设。
- 第 63 行：真正阻止智能体自行触发它的是它的 frontmatter，不是它的机制。

### 3.4 teach 的内部机制（`skills/productivity/teach/SKILL.md`）

工作区文件（SKILL.md 第 12 至 20 行；路径解析规则原文：工作区路径以运行 `/teach` 时所在的目录为基准解析，只有 `*-FORMAT.md` 这些链接以本技能所在的文件夹为基准解析）：

| 路径 | 承载内容 |
| --- | --- |
| `MISSION.md` | 用户对主题感兴趣的原因，所有教学都以它为依据，格式用 MISSION-FORMAT.md |
| `./reference/*.html` | 参考资料：课程里压缩出来的学习成果（速查表、参考算法、语法、瑜伽体式、词汇表），排版精美、适合打印、为快速查阅设计 |
| `RESOURCES.md` | 可探索的资源清单，格式用 RESOURCES-FORMAT.md |
| `./learning-records/*.md` | 学习记录：已学会的东西，命名 `0001-<dash-case-name>.md` 编号递增，格式用 LEARNING-RECORD-FORMAT.md |
| `./lessons/*.html` | 课程：一课是一个独立完整的 HTML 输出，教学的基本单元 |
| `./assets/*` | 多课共用的可复用组件 |
| `NOTES.md` | 草稿本：记用户的偏好或工作笔记 |

核心机制逐条：

1. 带状态的请求（第 8 行）：用户打算分多次会话学完这个主题。
2. 教学理念三要素（第 24 至 28 行）：知识从高质量、高可信度的资源中获取；技能通过基于这些知识设计的高度相关的互动课程获得；智慧来自与其他学习者和从业者的交流。第 30 行：在 `RESOURCES.md` 充实起来之前，重点是寻找高质量资源；绝对不要直接相信模型自己记住的知识（parametric knowledge：模型训练时记住、没有外部来源佐证的内容）。
3. 流畅度与存储强度（第 34 至 45 行）：流畅度（fluency strength）是当下把知识调取出来的顺畅程度；存储强度（storage strength）是知识的长期留存程度；流畅会给用户已经掌握的错觉，存储强度才是真正的目标；用必要难度（desirable difficulty：故意让练习费点劲，换来更牢的长期记忆）建立长期留存，手段是：提取练习（凭记忆回想）、间隔（把练习分散到一段时间里）、交错（把不同但相关的主题混在一起练，只用于技能练习）。
4. 课程规则（第 47 至 61 行）：每课是独立完整的 HTML 文件，存到 `./lessons/`，命名 `0001-<dash-case-name>.html` 编号递增；课程要美观，风格向 Tufte（以版面简洁清晰著称的作者）看齐；课程要短，待在学习者工作记忆容量之内，但每课给一个看得见的具体收获；课程要和学习任务直接挂钩并落在最近发展区内；条件允许就运行一条命令行命令替用户打开课程文件；每课用 HTML 锚点链接到其他课程和参考文档；每课推荐一份一手资料；每课包含一条提醒：有问题随时向智能体追问。
5. Assets 规则（第 63 至 69 行）：复用是默认做法，不是例外；写新课之前先读 `./assets/`；需要可复用的新东西时写成 `./assets/` 里的组件并链接过去，绝对不要把以后课程会重复用到的代码内联进当前课程；每个工作区挣得的第一个组件是共享样式表。
6. 学习任务（第 71 至 79 行）：每课都应该和学习任务挂钩；用户说不清学习任务或 `MISSION.md` 还没填时，第一件事是问用户为什么想学这个；学习任务会变化，更新 `MISSION.md` 并加一条学习记录记下变化，改学习任务之前先跟用户确认。
7. 最近发展区（第 81 至 89 行）：每一课用户都应该觉得挑战"刚刚好"；用户没指定内容时的确定办法：阅读他的 learning-records，根据学习任务判断现在该教什么，教落在最近发展区内、相关性最强的那个内容。
8. 知识规则（第 91 至 99 行）：课程围绕一项技能设计，课里的知识只放学会该技能所需的部分；先教知识再让用户通过互动反馈循环练技能；课程里应该到处是引用，用外部资源链接为每个论断提供依据；只引用你在本次会话中真正打开过的 URL；获取知识阶段难度是敌人，它会吃掉理解内容所需的工作记忆。
9. 技能规则（第 101 至 112 行）：练技能阶段难度是工具，费力的回想才能建立存储强度；两种工具：互动课程（测验和轻量的浏览器内任务）、引导式课程（带用户走完一串现实世界的步骤，例如瑜伽体式）；每一种都要建立在反馈循环上，反馈要尽可能紧、立刻给、最好自动给；测验规则：每个选项的单词数要完全相同（可以的话字符数也相同），正确答案所在的位置要在各题之间变化，不要通过排版或顺序给用户任何关于答案的线索。
10. 智慧规则（第 114 至 122 行）：用户问的问题看起来需要智慧时，默认姿态是先尝试回答，但最终把问题交给社区；社区可以是论坛、subreddit（Reddit 网站上的主题版块）、现实中的课程班或本地兴趣小组；尝试找声誉好的社区；用户不想加入社区就尊重他的选择。
11. 参考文档（第 124 至 138 行）：做课程的同时也要做参考文档；课程以后很少被翻出来重看，参考文档会；参考文档是课程的压缩精华；词汇表是必备的参考，词汇表一旦建好，每课都要遵守它。
12. `NOTES.md`（第 140 至 142 行）：用户说出他想被怎么教，或你需要留心的事项，记录在这里，之后设计课程或协作时回头查。

三个 FORMAT 附属文件机制：

- `skills/productivity/teach/MISSION-FORMAT.md`：定义 `MISSION.md` 的模板与规则。模板四个部分（原文为英文占位模板）：`# Mission: {Topic}`、`## Why`（1 至 3 句，用户追的具体现实目标）、`## Success looks like`（具体、可观察的成果清单）、`## Constraints`（时间、预算、已有承诺、学习偏好等边界）、`## Out of scope`（用户明确现在不想追的相邻主题，保护最近发展区）。五条规则：一个工作区只有一个学习任务，想学两个不相关的东西就用两个工作区；要具体不要抽象（"十月前跑完一次半程马拉松"好过"变得更健康"）；对含糊的说法要追问，糟糕的任务说明比没有更坏事；现实变了就修订，不要让过时的任务说明继续指挥后续会话；保持简短，超过一屏它就不再是指南针而变成计划书。
- `skills/productivity/teach/RESOURCES-FORMAT.md`：定义 `RESOURCES.md` 的结构与规则。结构是 `## Knowledge` 和 `## Wisdom (Communities)` 两个分组，每条资源是一个带链接的条目加一行注释（示例条目为力量训练书籍与 r/weightroom 版块）。六条规则：只收高可信度来源（一手资料、公认专家、同行评审成果、管理严格的社区），包装成教学内容的营销材料不收；每一条都写注释，光秃秃的链接放三个月就没用了；按 Knowledge / Wisdom 分组，与 SKILL.md 理念一致，一个资源只出现在一个分组也没问题；明确列出缺口，找不到好资源的领域写一个 `## Gaps` 部分；狠心删减，五个精准的来源好过三十个平庸的来源；记下社区偏好，用户不想加入社区就注明，后续会话不再反复推荐。
- `skills/productivity/teach/LEARNING-RECORD-FORMAT.md`：定义 `./learning-records/` 的格式。命名 `0001-slug.md`、`0002-slug.md` 依此类推，目录延迟创建（等第一条记录要写入时才建）；定位是教学场景下的 ADR（架构决策记录），用来计算最近发展区；模板极简：一个短标题加 1 至 3 句话（学到了什么或确认了什么已有知识，以及它对后续会话为什么重要），一条记录可以只有一段话；三个可选部分（只在确实增加价值时写）：Status frontmatter（取值 `active | superseded by LR-NNNN`）、Evidence（证据：用户怎么证明这个理解的）、Implications（影响：为后续会话打开了什么、排除了什么）；编号规则：扫描目录找现有最大编号加一；该写的四种情况：用户对有难度的东西表现出真正的理解、用户说明了已有知识（连掌握深度一起记）、纠正了一个错误认知（价值很高）、学习任务随学习情况变化（与 MISSION.md 互相链接并更新它）；不该写的两种情况：只是讲过一遍的材料（讲过不等于学会，要等证据）、一次接一次会话的活动流水账（学习记录不是日志，必须是能支撑决策的洞察）；取代旧记录：后来的记录和早先的矛盾时，把旧记录标记为 `Status: superseded by LR-NNNN`，而不是删除它，演变历史本身是有用的信号。

docs 页补充事实（`docs/productivity/teach.md`）：

- 有状态与可信度（第 5 行）：它不用模型自己已有的知识来教，把参数化知识当作不可信；学习目标、资料、课程和已学会内容的记录全部以文件形式存放，下一个会话从这些文件继续，而不是从上一个对话的残余继续。
- 空目录行为（第 84 行）：在空目录里，它做的第一件事是问你为什么想学，而不是直接产出一节课。
- 已知缺陷一，测验答案位置（第 67 至 68 行）：多人在 Sonnet、Opus 和 GLM 上证实正确答案永远在第一个选项，至今没修；SKILL.md 现在要求每个选项字数相同，消除了另一条线索，但对位置没有约束；一位贡献者测试过针对位置的指令级修复，跨九节课正确答案 33 次里 33 次都落在 A 位（issue #335）；真正的修法是在 `assets/` 里做一个打乱答案顺序的测验组件，在它发布之前无视答案位置。
- 已知缺陷二，无水平评估（第 70 至 71 行）：它没有水平评估步骤，从使命和学习记录推断水平，而第一个会话里没有学习记录；明确的知识评估步骤是长期挂着的功能请求（issue #725）；两个应对：第一条消息里说明已有知识和缺口，课程水平不对时当场纠正（纠正会变成学习记录，影响下一课）。
- 已知缺陷三，无间隔重复与退出标准（第 73 至 74 行）：技能围绕间隔和交错设计课程，但没有任何东西安排复习，也没有 Anki 或日历集成；退出标准不可靠，用户原话：teach 擅长做下一节课，不擅长判断什么时候该停下；想要复习或练习就自己开口要。
- 编造风险（第 64 至 65 行）：光凭技能自己的说法你无法知道它教的是不是编造的内容，你要去读第一手资料；真实案例：一位用户学 2x2 魔方，拿到编造的、根本还原不了的转动序列；精确记号体系的流程性领域风险最高，输出能立刻验证的地方（能跑的代码）风险最低。
- 文件位置（第 58 至 59 行）：文件放在你运行 `/teach` 的那个目录里（issue #377）。
- 模型差异（第 79 至 80 行）：更高的思考强度（reasoning effort）比中档设置产出的课程更好；一位用户在 Copilot CLI 里用 Codex 跑同一个技能只得到一张 30 行的 HTML 卡片，而 Claude Code 产出了完整课程；课程产出单薄时先换模型、宿主工具或思考强度，再考虑重写提示词。
- 适用领域（第 76 至 77 行）：不只对学代码有用；被报告的使用大多在编程之外（韩语、日语敬体、钢琴、吉他、桌游设计、OpenSCAD、Azure 和 CCNA 认证、大学考试等）；编程范围内用户反馈价值最大的是快速熟悉一个陌生代码库或新团队的技术栈。

### 3.5 to-questionnaire 的内部机制（`skills/productivity/to-questionnaire/SKILL.md`）

1. 核心分工（第 9 行原文）：`追问"怎么发"，不追问"主题本身"。` 只围绕发送这件事访谈用户，这些问题他永远答得上来：问卷发给谁，需要拿回什么；文档里的问题则对准填写人知道的信息与用户需要的信息之间的缺口。
2. 三步流程（第 12 至 16 行，每步带完成条件）：
   - 第 1 步"发给谁？"：用一轮对话问清填写人的角色、专业领域以及和用户的关系；这一步定下问卷的语气和需要携带多少背景信息；完成条件：当你知道填写人是谁、他知道而用户不知道的是什么时。
   - 第 2 步"需要拿回什么？"：用一轮对话问清用户一个人定不了、需要从这个人那里拿到的具体决策或事实；完成条件：拿到一份具体清单，写明用户离开时必须能做什么或能定什么。
   - 第 3 步"写问卷"：针对第 1、2 步找到的缺口起草问题，写到当前目录的 `to-questionnaire-<slug>.md` 并报告文件路径；完成条件：文件存在、且用户在第 2 步点名的每一项都有一个问题覆盖。
3. 文档结构规则（第 20 行）：把文档定位成一份摸底问卷（用户缺背景，填写人掌握背景）；问题按重要性从高到低排，因为异步填写可能只有一次机会；问题多到几条以上时用 `##` 标题按主题分组。
4. 模板结构（第 22 至 54 行 `<questionnaire-template>` 内）：标题；"目的"一行（这份问卷为什么存在，压在它上面的决策是什么）；"来自 / 发给 / 你的回答会怎么用"一行；`## 背景`（一段话让填写人进入状态，够他答好问题就行，不要写一整页）；`## 怎么填写`（截止时间和大致要花的时间，部分回答和"我不知道"也有用，拿不准的地方标出来不要跳过）；每个主题一个 `##` 部分，问题按重要性排序，每个问题只问一件事绝不合并，问题正下方放回答占位区，只有当问题可能被误读或可能招来敷衍回答时才加一行"为什么问这个"；结尾 `## 还有其他要补充的吗？` 兜底问题。
5. 示例输入输出（模板内 `<question-example>` 原样）：

```
### 系统上线时预计要承受多大负载？

_为什么问这个：它决定我们现在就为突发流量做准备，还是先放着以后再说。_

>
```

docs 页补充（`docs/productivity/to-questionnaire.md`）：第 26 行：收件人决定语气和背景量，外部客户需要交代来龙去脉，队友不需要；第 27 行：第 2 步的清单会变成成品文档的检查清单，你列出的每一项都会配一个对准它的问题；第 38 行：明确允许回答"我不知道"，因为标注出来的不确定性有用，而看着像事实的自信猜测没有用；第 55 行：一个含糊的答案和一个自信的错误答案，回到你的上下文里之后长得一模一样；第 60 至 61 行：它和 grill-me 的区别在轴上不同，grill-me 关心问题怎么送达（本来就按轮次问），to-questionnaire 关心答案在谁的脑子里；第 64 行：不用技能直接让智能体做也行，技能帮你买到两样东西：访谈绝不漂移到主题上，文档形态是非技术背景的收件人能填的。

### 3.6 wait-what 的内部机制（`docs/productivity/wait-what.md`）

- 短是设计（第 5 行）：这个技能只有三行，这是设计不是没写完的草稿；针对啰嗦的技能通常败在自己写得太长，一个四百行的简洁技能模型照样啰嗦，因为模型模仿的是技能的篇幅，不是它的要求；这一个只有一个精准的引导词，别的什么都没有。
- 名字就是机制（第 13 至 19 行）：引导词是 wait（等一下）。"简洁点"是对智能体输出的指令，模型的服从方式是砍词，把你落得更远；wait 说的是你的状态，表示你在这里听不懂了；听到"简短点"的智能体会写出砍掉内容的碎句，听到"等等，我跟不上了"的智能体会退回去重新解释。流行的治啰嗦方案都在给输出起名（`/tldr`、`/no-fluff`、`/talk-normal`），模型会矫枉过正；给听的人起名，是一次把两半都要了：更少的词，加上你缺的背景。
- 接入已有语言（第 21 至 25 行）：正文复用你全局 `CLAUDE.md` 和项目 `GLOSSARY.md` 里已有的引导词，语域按 ASD-STE100 简易技术英语来定；技能、`CLAUDE.md` 和 `GLOSSARY.md` 用的是同一批词元（token），所以调用它不是一条新指令，而是提醒智能体一条它已经答应过的指令；没有 `GLOSSARY.md`（也没有 `GLOSSARY-MAP.md` 为当前语境指向一份）时技能照样能用，损失的只是领域词汇那一半。
- 起作用的信号（第 27 至 32 行）：重讲的版本更短也更清楚，不是更短更生硬；补上了你缺的前提，而不是只删词；项目名词替换掉了自造词；可以连着用两次，它不会退化成惜字如金。
- 定位（第 34 至 36 行）：可以在任何时点、任何对话、任何其他技能内部使用；它是事后修一条消息，真正的解法是提前商定共享语言，即 grill-with-docs（一场边跑 domain-modeling 边进行的盘问会话，把双方用的词记进 `GLOSSARY.md`）。

### 3.7 writing-for-agents 的全部写作规则清单（教程"进阶定制"章节直接引用）

总纲（`skills/productivity/writing-for-agents/SKILL.md` 第 6 至 8 行）：这是一份覆盖智能体要读的任何文档写法的参考：技能文件、`AGENTS.md` / `CLAUDE.md`、通过指针找到的文档；包装形式各不相同，写法是同一套；让每种文档变得可预测的杠杆是同一批，因为智能体每次运行走的是同一个过程，而不是产出同一份输出；当写的文档是技能文件时，阅读 `SKILL-MECHANICS.md` 了解 frontmatter、调用方式的选择和路由技能。

A. 上下文指针规则（SKILL.md 第 10 至 18 行）：

1. 上下文指针的定义：留在智能体上下文里的一条引用，写明某份上下文之外的材料的名字，并编码访问它的条件；技能的 description 是一个指针，`AGENTS.md` 里指名某份文档的一行字也是同一种东西。
2. 决定智能体什么时候去找那份材料、找得多可靠的，是指针的措辞，不是它的目标；一份必须被读到的材料配了措辞软弱的指针，这是输出波动的缺陷：先把措辞磨锋利，只有磨了还不行，才把材料直接内联进来。
3. 一个指针干两件事：说明材料是什么，并列出应该触发访问它的分支（分支指文档处理的一个独立情形，不同的运行会走文档里不同的路径）。
4. 常驻指针的每个词每一轮都在花成本，要接受比正文更狠的删减：引导词放最前面（指针是引导词干触发工作的地方）；一个分支只留一个触发说法（给同一个分支换名字的同义词是把一个分支写了两遍，合并它们，只留真正不同的分支）；砍掉正文里已经写明的身份介绍。

B. 两种负担规则（第 20 至 27 行）：

5. 上下文负担：常驻材料占用智能体上下文窗口的开销；`AGENTS.md` 的一行、技能的 description、任何每一轮都待在上下文里的东西，不管触没触发，都在消耗词元（token：模型处理文本的最小单位）和注意力。
6. 认知负担：花在人身上的开销，即哪些文档存在、什么时候该用哪份，人就是索引；这不是要压到最低的开销，它是人保有主导权的代价；把认知负担花在人的判断有价值的地方，没价值的地方就去掉。
7. 只能通过指针访问的材料，付出的是指针自己那一行的代价，逃开了上下文负担；完全没有指针的材料，全靠认知负担扛着。

C. 信息层级规则（第 29 至 43 行）：

8. 一份文档由两种内容构成：步骤（智能体按顺序执行的动作）和参考资料（按需查阅的定义、规则、事实）；核心决策是每一块内容放在信息层级的哪一级。
9. 层级三级：第一级文件内步骤（智能体要做的事，按顺序排）；第二级文件内参考资料（按需查阅，经常是一组合理扁平的并列内容，这是正常安排不是坏味道）；第三级披露式参考资料（推到单独文件里，通过上下文指针访问，指针触发时才加载；范围从同文件夹兄弟文件到完全外部参考）。
10. 往下推得太少，顶层会膨胀；推得太多，会把智能体真正需要的材料藏起来；这对矛盾就是全部决策。
11. 渐进披露：把内容沿层级往下挪的动作（挪出主文件、放到指针后面），让顶层保持好读；它首先不是省词元的优化，而是保护层级的手段；分支是最干净的披露判据：每个分支都需要的内容放内联，只有部分分支会碰到的内容推到指针后面；当一份文档有步骤时，本该披露出去的文件内参考资料会把步骤埋掉，这是影响输出稳定性的杠杆，不只是可读性。
12. 就近放置：层级决定一块内容放多深，就近放置决定它放定之后旁边放什么；把一个概念的定义、规则和注意事项放在同一个标题下，不要摊开散落；检验标准：这份文档读起来应该是写给智能体的说明书；这和重复是两回事（重复是把同一个意思写进两个地方，摊开是把一个意思拆碎到很多地方）。
13. 蔓延是失败模式：文档太长了，哪怕每一行都有用、不重复；注意力会被多余的部分摊薄，每多一行就多一行要保持相关；解药是层级：把参考资料披露到指针后面，并按分支或顺序拆分，让每条路径只带自己需要的内容。

D. 步骤与完成标准规则（第 45 至 52 行）：

14. 每一步都收在一个完成标准上：一个告诉智能体这步干完了的条件；它有两个属性：清晰度和要求量。
15. 清晰度：智能体能不能分辨完成和没完成；含糊的界限（"达成一致理解"）会招来过早完成：在这步真正做完之前就结束它；眼前还能看见的后续步骤（完成后步骤）提供往前冲的拉力，完成标准的清晰度是阻力；防御按顺序来：先磨清晰界限（局部改动，代价小），只有当界限已经没法再磨清楚并且你观察到了抢跑，才通过拆分顺序把后面的步骤藏起来；藏只在跨越真实的上下文边界时有效（一次交接或一次子智能体派发；内联调用会把后续步骤留在上下文里，什么都藏不掉）。
16. 要求量：这个标准要求做多少事；"每个改过的模型都要交代清楚"逼出细致的工作，"产出一份变更清单"就逼不出来；要求量驱动跑腿工作（智能体在任务内部自己查、自己挖的部分，它藏在措辞里而不是单独写成一步）；要求量不只绑定步骤："每条规则都应用过"约束一组扁平参考资料的方式，和"每一步都做完"约束一段顺序流程的方式一样，这就是全参考资料的文档照样能带一个穷尽标准的原因。
17. 最强的完成标准既可检查又穷尽。

E. 拆分规则（第 54 至 59 行）：

18. 把一份文档拆成两份要花两种负担中的一种，只有这一刀值回代价时才拆。
19. 按顺序拆：当完成后步骤诱使智能体抢跑眼前这步时，把这一段步骤拆出去；小心反方向：合并多段顺序流程，会让每一步后面的步骤都暴露在视野里，招来过早完成。
20. 按调用方式拆：技能文件专用，规则在 `SKILL-MECHANICS.md`。

F. 引导词规则（第 61 至 74 行）：

21. 引导词的定义：一个已经存在于模型预训练里的紧凑概念，智能体在运行文档时用它来思考（源码举例：lesson 课程、fog of war 战争迷雾、tracer bullets 曳光弹，即从既有词汇里借来的概念）。
22. 它作为一个词元反复出现、从不展开成一句话，就会积累出一份分散在多处的定义，并用最少的词元锚定一整片行为，因为它调用了模型已经持有的先验知识。
23. 自己造词也行，前提是把它定义清楚；但生造的词调动不了任何先验：预训练词免费给你的东西，你得花定义用的词元去买；先找现成的词。
24. 引导词锚定两次：在正文里锚定执行（这个词每次出现，智能体都调用同一个行为；在扁平参考资料内部把注意力聚焦到一类要找的东西上）；在指针里锚定调用（当同一个词同时存在于你的提示语、你的文档和你的代码库里，智能体会把这套共享语言与那份材料关联起来，更可靠地找到它）。
25. 主动寻找用引导词重构的机会：在三个地方各写了一遍的三件套、花一整句话指向一个概念的指针，每一处都是等着被折叠成单个词元的文字；源码给出两个折叠示例："fast, deterministic, low-overhead"（快速、确定、低开销）折叠为 tight（紧的，一个 tight 循环）；"a loop you believe in"（一个你信得过的循环）折叠为 red（红）：把一道模糊的门槛变成一个二值的可观察状态。
26. 你赢两次：词元更少，智能体挂思考的钩子更锋利；假设每份文档都背着可以被引导词淘汰的重复表述，去把它们找出来。
27. 否定式是这条杠杆旁边的失败模式：靠禁止来引导，会把被禁止的行为拖进上下文，让它更容易被选中；"别去想一头大象"，结果满脑子都是大象；否定词是个弱修饰语，禁令有一半读起来成了照做的指令；用正向措辞：直接写明目标行为（"注释写一行"），被禁止的行为就从头到尾没被说出口；禁令只有一个位置站得住：没法用正向说法表达的硬性护栏，即便那样也要配上正向目标。

G. 修剪规则（第 76 至 81 行）：

28. 每个意思只放在一个唯一事实来源里：一个权威出处，改行为时只需要改一处；重复（同一个意思出现在不止一个地方）费维护、费词元，还会把这个意思在层级里的显眼程度抬到超过它的真实级别；这是引导词的意外反面：引导词故意重复的是词元，绝不是意思本身。
29. 环境也是事实来源（`package.json` 脚本、配置文件、目录布局、`--help` 输出）；照抄环境的文档是一份缓存：一次查询结果的副本，只有当查询本身代价高时才值回它的负担；缓存智能体自己找不到的东西：没写成文字的行规、某个选择背后的原因、配置文件不会承认的坑；一个文件、一条命令就能查到的东西留给环境，在那里它们不会过期。
30. 逐行检查相关性：这一行还和文档要做的事有关系吗；一行失去相关性有两种方式：从头到尾和任务无关（单纯的背景介绍，或本该披露出去的分支），或者随着它描述的行为或外部世界变化而过时；文档越短越容易保持相关；没有修剪纪律，默认结局是沉积：过时的层越积越厚，因为加内容感觉安全、删内容感觉危险。
31. 逐句猎杀空操作：一条模型默认就会遵守的指令，花了负担却什么也没说；检验标准（它相对默认行为改变了什么吗）是相对模型而言的，不是相对读者而言的；两个人对某句是不是空操作有分歧，分歧的其实是默认行为是什么，解决办法是把文档跑一遍，不是辩论；某句话没通过检验，就整句删掉，不要只删几个词；这个检验也能给引导词打分：一个弱到压不过默认行为的词（智能体本来就还算细致时的 be thorough）是空操作，修法是换一个更强的词（relentless），不是换一种技巧。

H. `SKILL-MECHANICS.md` 的技能文件专属规则（`skills/productivity/writing-for-agents/SKILL-MECHANICS.md` 全文）：

32. 该文件的定位（第 3 行）：是 writing-for-agents 里专门讲技能文件的分支：当文档是一个技能时会有什么变化，包括 frontmatter、调用方式的选择，以及路由技能；写作方法的其他部分都在 `SKILL.md` 这份通用参考里。
33. 模型可调用技能（第 9 行）：保留 `description`，智能体可以自主触发它，其他技能也能访问它；模型可调用永远包含用户可达，description 只会增加智能体的发现渠道，绝不会去掉人的入口；description 是这个技能的顶层上下文指针，被迫一直留在上下文里：用常驻的上下文负担换可发现性；一个内容全是参考资料的模型可调用技能，还是共享参考资料的存放处之一：其他技能可以调用它，多个技能都需要的参考资料集中放一处；做法：不写 `disable-model-invocation`，并写一份面向模型的 description，把触发分支写进去。
34. 用户手动调用技能（第 10 行）：把 description 从智能体可达的范围里拿掉，只有亲手输入名字的人能调用它，其他技能都不能；上下文负担为零，但花的是认知负担：你就是那个必须记得它存在的索引；做法：设置 `disable-model-invocation: true`，`description` 变成面向人的一行摘要，触发说法列表全部去掉。
35. 选择标准（第 12 行）：只有当智能体必须能自己找到这个技能，或者其他技能必须能调用它时，才选模型可调用；如果它永远只靠手动触发，就做成用户手动调用，不付任何上下文负担。
36. 共享参考资料的位置（第 14 行）：两个用户手动调用的技能都需要的共享参考资料，不能放进这两个技能里的任何一个（它们都没有 description，谁也触发不了谁）；把它挪到技能系统之外的一个普通文件里，作为任何技能都能指向的外部参考。
37. 按调用方式拆分（第 16 至 18 行）：当你有一个独立的引导词、它本身就应该触发这个技能时（引导词指你在提示语里真的会用的触发词），或者其他技能必须能访问它时，就拆出一个模型可调用技能；你要为新的常驻 description 付上下文负担，所以这份独立可达性必须值回代价。
38. 路由技能（第 20 至 22 行）：当用户手动调用的技能多到你记不住时，堆积起来的认知负担用路由技能来治：它本身是一个用户手动调用的技能，里面列出其他技能的名字和各自的使用时机，这样人只需要记住一个技能；它只能提示，永远不能触发它们：用户手动调用的技能没有 description，除了人，没有任何东西能访问它们。

I. docs 页补充的写作相关事实（`docs/productivity/writing-for-agents.md`）：

39. 默认修法是删，不是解释（第 5 行）：让智能体给另一个智能体写说明，它的大部分字数会花在解释模型本来就知道的东西上，这种行每一行都是空指令（no-op）：花掉上下文，行为一点不变；这份参考资料对已经写好的文档和对一个空白文件同样有用。
40. 精简陷阱（第 43 至 44 行）：被吩咐"精简"的智能体照着篇幅优化，因为篇幅是它看得见的东西；空指令测试查的是行为，不是文风：删掉那一行，问智能体的行为变了没有。
41. `CLAUDE.md` 取舍（第 49 至 50 行）：问你想付哪种负载；`CLAUDE.md` 无条件加载进每个会话；指针背后的材料在触发之前只花指针自己那一行的钱；任何东西只要十个会话里只有一个用得上，它在另外九个里都在消耗上下文负载。
42. 换模型（第 52 至 53 行）：大部分不用重写，对一个模型过度适配会带来它自己的问题；为新模型更新通常是再做一遍空指令测试，不是重写。
43. 泛化（第 55 至 56 行）：先干一遍活再让智能体写成技能的常见做法，会贴着那一次运行写得太紧；把那次运行留作证据，然后刻意做泛化：剥掉只属于那个仓库、那些文件的东西，按一类任务来写。
44. 完成判据（第 46 至 47 行）：当它能用，而且你再找不出重复、沉积和空指令；没有自动化评估，办法是手动把文档跑一遍，用那套失败模式词汇来诊断和修复。
45. 非母语（第 58 至 59 行）：英语不是母语不会失去引导词的优势；找出用最少词元装下最多行为约束的那个词，是这份参考资料替你做的功课。

### 3.8 docs/productivity 与 SKILL.md 的关系与内容差异

总体关系：

- `SKILL.md` 是智能体运行时读取并执行的指令文件：frontmatter 提供机器可读的元信息（name、description、disable-model-invocation、argument-hint），正文是给智能体的祈使句指令。
- `docs/productivity/*.md` 是写给人的说明页，不被智能体在技能调用时加载（`skills/productivity/writing-for-agents/SKILL.md` 第 8 行只链接自己目录里的 `SKILL-MECHANICS.md`，没有任何 SKILL.md 链接 docs 目录）。
- docs 每篇的固定小节：`## 它做什么`、`## 什么时候用它`、`## 它在起作用的信号`、`## 它在整个体系里的位置`，多数还有 `## 常见问题`；这是 7 篇共有的结构（见各文件）。
- docs 里的链接全部指向外部站点：技能页链接形如 `https://aihero.dev/skills-<name>`，术语词典链接形如 `https://www.aihero.dev/ai-coding-dictionary/<term>`，issue 链接指向 `https://github.com/mattpocock/skills/issues/<编号>`；不指向仓库内文件。

逐篇内容差异：

| 技能 | SKILL.md 承载 | docs 页额外承载 |
| --- | --- | --- |
| grill-me | 只有 frontmatter 加一行委派（调用 grilling），无任何使用指导 | 全部使用指导：何时用、被动与主动、问不出来的问题、笨区、一次一问配置、模型选择、体系位置 |
| grilling | 完整机制规则（设计树、轮次、格式、事实决策分工、结束条件） | 机制的局限与缺陷（前沿凭判断、推荐答案毛病、加载缺陷、确认关卡被跳过）、batch-grill-me 历史、起作用的信号 |
| handoff | 写文档的六条规则 | 四个触发场景表、分叉用法、compact/clear/handoff/fork 对比、临时目录被清理的坑、CLAUDE.md 取舍 |
| teach | 完整教学机制（工作区、理念、课程、assets、测验规则）与三个 FORMAT 模板 | 前置条件建议、会话管理、四个已知缺陷（含 issue #335、#377、#725 编号）、编造风险案例、模型与思考强度选择、非编程用例 |
| to-questionnaire | 三步流程与问卷模板 | 按"答案在哪"选技能的表、不做分支不做多收件人不做投递的说明、与 grill-me 的轴向区别 |
| wait-what | 三行正文（补上下文、ASD-STE100、GLOSSARY.md 术语） | "名字就是机制"的分析（wait 与 /tldr 类方案的对比）、无 GLOSSARY.md 时的降级行为、起作用的信号 |
| writing-for-agents | 全部写作规则正文加 SKILL-MECHANICS.md 分支 | 改名历史（writing-great-skills 到 v1.1 改名，无别名）、常见问题（精简陷阱、CLAUDE.md 取舍、换模型、泛化）、唯一调用方 retro |

---

## 四、原始术语直白清单

以下每条为：英文原词（中文源码里的译法）：一句大白话解释。来源路径写在每条末尾。

调用与结构类：

- skill（技能）：一个带 frontmatter 的 `SKILL.md` 文件，智能体按它的正文行事。来源：`.agents/invocation.md`。
- frontmatter：技能文件头部由 `---` 包围的 YAML 元信息区，放 name、description 等键。来源：`skills/productivity/writing-for-agents/SKILL.md` 第 8 行括注。
- `disable-model-invocation: true`：Claude Code 的 frontmatter 键，设了它模型就不能自己触发这个技能，只有人输入名字才行。来源：`skills/productivity/README.md`、`.agents/invocation.md`。
- `policy.allow_implicit_invocation: false`：Codex 侧 `agents/openai.yaml` 里的键，作用与上面等价，两边要保持同步。来源：`.agents/invocation.md` 第 10 行。
- `interface.display_name` / `interface.short_description`：`agents/openai.yaml` 里给 Codex 技能选择器用的显示名和一句话说明（中文版仍为英文）。来源：`.agents/invocation.md`、各 `agents/openai.yaml`。
- `argument-hint`：frontmatter 键，提示用户调用时可以带什么参数（handoff 是"下一个会话要用来做什么？"，teach 是"你想学点什么？"）。来源：`skills/productivity/handoff/SKILL.md`、`skills/productivity/teach/SKILL.md`。
- Skill 工具：宿主环境暴露给模型的工具，用来调用另一个技能；一次调用只接受一个技能名。来源：`.agents/invocation.md` 第 20 行。
- harness（宿主工具）：承载智能体的运行环境，例如 Claude Code、Codex。来源：`docs/productivity/grilling.md` 第 73 行括注。
- primitive（原语）：供其他技能复用的基础件；grilling 就是提问方法的原语。来源：`docs/productivity/grilling.md` 第 86 行括注。
- 路由技能：一个用户手动调用的技能，正文列出其他技能的名字和使用时机，让人只需记住一个入口；它只能提示，永远不能触发它们。来源：`skills/productivity/writing-for-agents/SKILL-MECHANICS.md` 第 22 行。

盘问类：

- design tree（设计树）：把主题组织成每个决策向下分叉出后续决策的结构。来源：`skills/productivity/grilling/SKILL.md` 第 6 行。
- frontier（前沿）：所有前置条件已经定下来的决策的集合，也就是现在就能问、不需要猜未听到答案的问题。来源：`skills/productivity/grilling/SKILL.md` 第 8 行、`docs/productivity/grill-me.md` 第 3 行括注。
- 轮次：一个前沿完整问出、完整答完的一次交互；一轮里的问题互相不依赖。来源：`skills/productivity/grilling/SKILL.md` 第 8 行、`docs/productivity/grilling.md` 第 25 行。
- stateless / stateful（无状态 / 有状态）：无状态指不保存任何状态、不写文件（grill-me）；有状态指会把状态存到磁盘文件（grill-with-docs、teach）。来源：`docs/productivity/grill-me.md` 第 5 行、`docs/engineering/grill-with-docs.md` 第 5 行、`docs/productivity/teach.md` 第 5 行。
- dumb zone（笨区）：上下文窗口被填满到一定程度后模型表现开始变差的区间。来源：`docs/productivity/grill-me.md` 第 52 行括注。
- sub-agent（子智能体）：带全新上下文窗口、被派去查一个事实的独立智能体运行。来源：`skills/productivity/grilling/SKILL.md` 第 28 行、`docs/productivity/grilling.md` 第 29 行括注。
- plan mode（计划模式）：会催智能体赶紧产出计划的会话模式；跑 grill-me 前要关掉它。来源：`docs/productivity/grill-me.md` 第 19 行。

交接与问卷类：

- handoff document（交接文档）：总结当前对话、供全新智能体接手的 Markdown 文件，写在操作系统临时目录。来源：`skills/productivity/handoff/SKILL.md` 第 8 行。
- `$TMPDIR` / `/tmp` / `%TEMP%`：交接文档的落盘位置解析顺序：先取 `$TMPDIR`，取不到用 `/tmp`，Windows 用 `%TEMP%`。来源：`skills/productivity/handoff/SKILL.md` 第 8 行。
- `/compact`、`/clear`：宿主环境的内置命令；`/compact` 压缩当前上下文在新窗口继续（保住意图），`/clear` 清空窗口从零开始（什么都不保）。来源：`docs/productivity/handoff.md` 第 41 至 42 行。
- primary source / secondary source（第一手资料 / 第二手资料）：第一手是对话发生时的原貌，第二手是对话的摘要。来源：`docs/productivity/handoff.md` 第 42 行括注。
- ADR（架构决策记录）：记下难以回头、没有背景会让人意外、且是真实取舍的决定的一种文档；teach 的学习记录大体对应教学场景下的 ADR。来源：`skills/productivity/handoff/SKILL.md` 第 14 行括注、`skills/productivity/teach/SKILL.md` 第 17 行、`skills/productivity/teach/LEARNING-RECORD-FORMAT.md` 第 5 行。
- slug：从主题取出的短横线小写标识串，用在文件名里（`to-questionnaire-<slug>.md`、`0001-<dash-case-name>.md`）。来源：`skills/productivity/to-questionnaire/SKILL.md` 第 16 行、`skills/productivity/teach/LEARNING-RECORD-FORMAT.md` 第 3 行。
- 摸底问卷：to-questionnaire 对产出文档的定位：缺背景的是用户，有背景的是填写人。来源：`skills/productivity/to-questionnaire/SKILL.md` 第 20 行。

教学类：

- parametric knowledge（参数化知识）：模型训练时记住、没有外部来源佐证的内容；teach 绝对不直接相信它。来源：`skills/productivity/teach/SKILL.md` 第 30 行括注、`docs/productivity/teach.md` 第 5 行。
- fluency strength（流畅度）：当下把知识调取出来的顺畅程度；它会给已经掌握的错觉。来源：`skills/productivity/teach/SKILL.md` 第 38 行。
- storage strength（存储强度）：知识的长期留存程度；它是真正的目标。来源：`skills/productivity/teach/SKILL.md` 第 39 行。
- desirable difficulty（必要难度）：故意让练习费点劲，换来更牢的长期记忆；手段是提取练习、间隔、交错。来源：`skills/productivity/teach/SKILL.md` 第 41 至 45 行括注。docs/productivity/teach.md 第 42 行把同一概念译作"合意困难"。
- zone of proximal development（最近发展区）：用户当前水平再往前一点、在帮助下刚好能学会的范围；每课都要落在里面。来源：`skills/productivity/teach/SKILL.md` 第 17 行括注、第 81 至 89 行。
- MISSION.md / 学习任务（mission）：记录用户为什么想学这个主题的文档，所有教学决策都以它为依据；一个工作区只有一个学习任务。来源：`skills/productivity/teach/SKILL.md` 第 14 行、`skills/productivity/teach/MISSION-FORMAT.md`。
- RESOURCES.md：本主题精选的可信来源清单，分 Knowledge（知识）和 Wisdom（社区）两组。来源：`skills/productivity/teach/RESOURCES-FORMAT.md`。
- learning record（学习记录）：`./learning-records/` 里编号递增的 Markdown 文件，记下已证实学会的东西，用来计算最近发展区。来源：`skills/productivity/teach/LEARNING-RECORD-FORMAT.md`。
- lesson（课程）：一个独立完整的 HTML 输出，只教一件范围收得很紧、与学习任务直接挂钩的事。来源：`skills/productivity/teach/SKILL.md` 第 18 行。
- assets（组件）：`./assets/` 里多课共用的可复用文件：样式表、测验小组件、模拟器、画图辅助工具；第一个组件是共享样式表。来源：`skills/productivity/teach/SKILL.md` 第 63 至 69 行。
- reference（参考文档）：`./reference/*.html` 里课程的压缩精华，为快速查阅设计；词汇表是必备参考。来源：`skills/productivity/teach/SKILL.md` 第 15 行、第 124 至 138 行。
- feedback loop（反馈循环）：用户能收到关于自己表现的反馈的循环；要尽可能紧，立刻给，最好自动给。来源：`skills/productivity/teach/SKILL.md` 第 110 行。
- Tufte：以版面简洁清晰著称的作者，课程排版风格向它看齐。来源：`skills/productivity/teach/SKILL.md` 第 51 行括注。
- reasoning effort（思考强度 / 推理投入程度）：模型侧的设置档位；teach 的用户反馈更高档位产出的课程更好。来源：`docs/productivity/teach.md` 第 80 行。
- subreddit：Reddit 网站上的主题版块，是 teach 推荐社区的一种形式。来源：`skills/productivity/teach/SKILL.md` 第 120 行括注。

重讲类：

- ASD-STE100（简明技术英语）：一种为降低阅读难度而制定的受控英语写作规范；wait-what 要求重讲时用它。来源：`skills/productivity/wait-what/SKILL.md` 括注。
- GLOSSARY.md：仓库里的统一术语表；wait-what 重讲时要用它的术语，grill-with-docs 会往里写定下来的词。来源：`skills/productivity/wait-what/SKILL.md`、`docs/engineering/grill-with-docs.md` 第 25 行。
- GLOSSARY-MAP.md：仓库里有多份 `GLOSSARY.md` 时，指明当前语境该用哪一份的索引文件。来源：`skills/productivity/wait-what/SKILL.md`。

写作规则类（均来自 `skills/productivity/writing-for-agents/SKILL.md` 与 `SKILL-MECHANICS.md`）：

- context pointer（上下文指针）：留在智能体上下文里的一条引用，写明上下文之外材料的名字并编码访问条件；技能的 description 就是一个指针。
- branch（分支）：文档处理的一个独立情形，不同的运行会走文档里不同的路径；分支是渐进披露最干净的判据。
- context burden（上下文负担）：常驻材料占用上下文窗口的开销，不管触没触发都在消耗词元和注意力。
- cognitive burden（认知负担）：人记住哪些文档存在、什么时候用哪份的开销；人就是索引；它是人保有主导权的代价，不要求压到最低。
- token（词元）：模型处理文本的最小单位。
- progressive disclosure（渐进披露）：把内容沿信息层级往下挪（挪出主文件、放到指针后面）的动作，让顶层保持好读。
- 信息层级：文件内步骤，然后文件内参考资料，然后披露式参考资料的三级排序，按智能体需要材料的紧迫程度排。
- 就近放置：把一个概念的定义、规则和注意事项放在同一个标题下，不摊开散落。
- sprawl（蔓延）：文档太长的失败模式，哪怕每一行都有用、不重复；解药是层级。
- completion criterion（完成标准）：告诉智能体这步干完了的条件；两个属性是清晰度和要求量；最强的完成标准既可检查又穷尽。
- premature completion（过早完成）：在这步真正做完之前就结束它，注意力滑向"已经完成"这件事本身。
- post-completion steps（完成后步骤）：眼前还能看见的后续步骤，它们提供往前冲的拉力，诱发抢跑。
- legwork（跑腿工作）：智能体在任务内部自己查、自己挖的部分；它藏在完成标准的措辞里，而不是单独写成一步。
- leading word（引导词）：一个已经存在于模型预训练里的紧凑概念，智能体在运行文档时用它来思考；它在正文里锚定执行，在指针里锚定调用。
- 否定式：靠禁止来引导的写法；它会把被禁止的行为拖进上下文，让它更容易被选中；修法是正向措辞。
- single source of truth（唯一事实来源）：一个意思只放在一个权威出处，改行为时只需要改一处。
- cache（缓存）：照抄环境的文档；只有当查询本身代价高时才值回负担；要缓存智能体自己找不到的东西。
- sediment（沉积）：过时的层越积越厚的默认结局，因为加内容感觉安全、删内容感觉危险。
- no-op（空操作 / 空指令）：一条模型默认就会遵守的指令，花了负担却什么也没说；检验标准相对模型而言，没通过就整句删掉。
- frontmatter（技能文件头部由 `---` 包围的元信息区）：SKILL-MECHANICS.md 第 3 行的括注原文。

其他：

- AFK（离开键盘时跑的）提示词：writing-for-agents 适用对象之一。来源：`docs/productivity/writing-for-agents.md` 第 13 行括注。
- spec（规格）：to-spec 的产出文档；grill-me 会话结束后把同一个对话直接交给 to-spec。来源：`docs/productivity/grill-me.md` 第 65 行、`docs/productivity/writing-for-agents.md` 第 13 行括注。
- ticket（工单）：docs 中对任务单据的称呼；仓库根 `GLOSSARY.md` 规定本仓库领域语言里用 Issue（问题单），ticket 只在引用外部系统或 Decision ticket（决策工单）时可用。来源：`docs/productivity/to-questionnaire.md` 括注、`GLOSSARY.md` 第 11 至 16 行。
