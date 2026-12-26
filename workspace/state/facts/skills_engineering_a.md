# 批次 skills_engineering_a 事实笔记

路径约定：本笔记所有相对路径都以中文版仓库根目录 `workspace/output/mattpocock-skills-zh/` 为基准。凡引用上游英文仓库，路径写明 `workspace/repos/mattpocock-skills/` 前缀。所有结论都来自实际读取的文件，行号以中文版当前内容为准。

本批覆盖：`skills/engineering/README.md`、ask-matt、code-review、codebase-design、diagnosing-bugs、domain-modeling、grill-with-docs 六个技能目录，以及 `docs/engineering/` 下对应六篇文档页。

---

## 第一部分：模块定位与入口

### 1.1 engineering 分类整体

1. `skills/engineering/README.md` 是分类索引页，标题「工程」，正文第一句：「我日常用于代码工作的技能。」（第 3 行）
2. README 把技能分两组：「用户调用」（第 5 行起）和「模型调用」（第 21 行起）。用户调用的定义原文（第 7 行）：「只有你亲自输入才能用到（Claude Code：`disable-model-invocation: true`；Codex：`agents/openai.yaml` 里的 `policy.allow_implicit_invocation: false`）。」模型调用的定义原文（第 23 行）：「模型和用户都能触发（触发描述写得丰富，方便模型自己找到它们）。」
3. engineering 分类共 20 个技能目录（glob 核对目录清单）。用户调用 11 个：ask-matt、grill-with-docs、triage、improve-codebase-architecture、setup-matt-pocock-skills、to-spec、to-tickets、implement、implement-spec、wayfinder、retro（README 第 9 至 19 行）。模型调用 9 个：prototype、diagnosing-bugs、research、tdd、domain-modeling、codebase-design、code-review、pr、wizard（README 第 25 至 34 行）。
4. README 对每个技能给一行中文摘要，摘要里的链接直接指向各技能的 `SKILL.md`。

### 1.2 本批六个技能的 frontmatter 原文与调用类型

5. ask-matt（`skills/engineering/ask-matt/SKILL.md` 第 1 至 5 行）：
```
name: ask-matt
description: 问一问哪个技能或流程适合你当前的情况。一个架在本仓库所有技能之上的路由器。
disable-model-invocation: true
```
用户调用。触发方式是用户输入 `/ask-matt`，「[代理]不会主动使用它」（`docs/engineering/ask-matt.md` 第 9 行）。

6. code-review（`skills/engineering/code-review/SKILL.md` 第 1 至 4 行）：
```
name: code-review
description: "沿两条轴评审固定点（提交、分支、标签或 merge-base）以来的变更：Standards（代码是否遵循本仓库成文的编码规范？）和 Spec（代码是否符合源头 issue/规格的要求？）。两项评审在并行子智能体中运行，并排报告。当用户想评审一个分支、一个 PR、进行中的变更，或要求\"从 X 以来评审\"时使用。"
```
模型调用：frontmatter 没有 `disable-model-invocation`，`agents/openai.yaml` 没有 policy 块，README 第 32 行把它列在「模型调用」组。入口（`docs/engineering/code-review.md` 第 9 行）：输入 `/code-review`，或当用户要求评审分支、PR、进行中的工作、任何「从 X 以来」的改动时代理自动使用。

7. codebase-design（`skills/engineering/codebase-design/SKILL.md` 第 1 至 4 行）：
```
name: codebase-design
description: 设计深模块的共享词汇。当用户想设计或改进一个模块的接口、寻找加深机会、决定接缝放哪、让代码更可测试或更适合 AI 导航，或者其他技能需要深模块词汇时使用。
```
模型调用。入口（`docs/engineering/codebase-design.md` 第 9 行）：输入 `/codebase-design`，或设计任务匹配时代理自动使用。定位原文（docs 第 5 行）：「它是参考资料，不是流程。它不跑循环、不产出工件、从不停下来向你提问。」

8. diagnosing-bugs（`skills/engineering/diagnosing-bugs/SKILL.md` 第 1 至 4 行）：
```
name: diagnosing-bugs
description: 疑难 bug 和性能退化的诊断循环。当用户说"诊断"/"调试一下"，或报告有东西坏了/抛错/失败/变慢时使用。
```
模型调用。入口（`docs/engineering/diagnosing-bugs.md` 第 9 行）：输入 `/diagnosing-bugs`，或任务匹配时代理自己使用；触发词是「diagnose」「debug this」、有东西坏了、抛异常、失败、变慢。

9. domain-modeling（`skills/engineering/domain-modeling/SKILL.md` 第 1 至 4 行）：
```
name: domain-modeling
description: 构建并打磨项目的领域模型。当讨论代码库术语、编写或编辑 GLOSSARY.md、记录或编辑 ADR 时使用。
```
模型调用。入口（`docs/engineering/domain-modeling.md` 第 9 行）：输入 `/domain-modeling`，或任务匹配时代理自动使用。

10. grill-with-docs（`skills/engineering/grill-with-docs/SKILL.md` 第 1 至 5 行）：
```
name: grill-with-docs
description: 一场穷追不舍的访谈，用来打磨计划或设计，同时沿途生成文档（ADR 和术语表）。
disable-model-invocation: true
```
用户调用。入口（`docs/engineering/grill-with-docs.md` 第 9 行）：「你输入 `/grill-with-docs` 来调用，代理不会主动使用它。」

### 1.3 docs/engineering 六篇文档页的定位：给人看的，不是给代理执行的

11. 权威说明在 `.agents/writing-docs.md`。第 3 行原文要点：「`engineering/` 和 `productivity/` 下的每个技能都有一个面向人的**文档页**，位于 `docs/<bucket>/<skill-name>.md`」「页面发布在 `https://aihero.dev/skills-<skill-name>`」「文档页不是技能本身，也不是 `SKILL.md` 的副本。」第 74 行原文要点：「解释**为什么**，不解释过程。文档页帮读者建立整体认识、给技能定位；绝不复述 `SKILL.md` 的步骤，也不大段倾倒模板。」
12. `docs/engineering/ask-matt.md` 第 91 行把主从关系写死：「路由器和 `SKILL.md` 说法不一致时，以 `SKILL.md` 为准。」教程引用时同样应以 SKILL.md 为准。
13. 六篇文档页的固定小节结构（对照六篇实际内容）：「它的功能」「什么时候用它」（含处境对照表）、「前置条件」（部分页有）、「常见问题」（含 GitHub issue 编号、用户报告、绕开办法、版本改名史）、「正常工作的表现」（逐条可核对的行为清单）、「它在体系中的位置」（与相邻技能的关系，每页末尾都链接回 ask-matt）。
14. 内容差异：SKILL.md 装的是给代理执行的指令（步骤、门禁、子智能体提示词、格式模板引用）；docs 页装的是给人的说明（对照表、已知缺陷、issue 链接、和相近技能的边界、历史版本说明）。本批 docs 页引用的 issue 编号：codebase-design.md 引 #449、#458、#95、#564、#180、#303；diagnosing-bugs.md 引 #578、#124、#674、#431；domain-modeling.md 引 #717、#557。
15. 中文 docs 页里的超链接仍指向英文站点和上游英文仓库。例：`docs/engineering/codebase-design.md` 第 46 行对 DEEPENING.md 的链接是 `https://github.com/mattpocock/skills/blob/main/skills/engineering/codebase-design/DEEPENING.md`，不是中文版仓库内路径。
16. `docs/engineering/` 目录共 21 个文件（glob 核对）。其中 `resolving-merge-conflicts.md` 对应的技能已被移除，按 `.agents/writing-docs.md` 第 7 行的规则保留为归档页；`CHANGELOG.md` 第 73 行记录了该技能的移除。

### 1.4 两个宿主环境的调用权限开关

17. Claude Code 侧开关是 SKILL.md frontmatter 的 `disable-model-invocation: true`；Codex 侧开关是 `agents/openai.yaml` 的 `policy.allow_implicit_invocation: false`。对应关系写在三处：`skills/engineering/README.md` 第 7 行、`AGENTS.md` 第 19 行、`.agents/invocation.md` 第 5 至 6 行。
18. `.agents/invocation.md` 第 5 至 6 行还规定 description 的读者：用户调用技能的 description「**给人看的**：一行摘要，供浏览斜杠命令的人阅读」；模型调用技能的 description「**给模型看的**，保留丰富的触发措辞」，自动调用靠它触发。
19. 实际计数（grep 核实）：`skills/engineering/` 下含 `allow_implicit_invocation: false` 的 openai.yaml 共 11 个，与 README 列出的 11 个用户调用技能一一对应；`skills/engineering` 与 `skills/productivity` 两个正式发布目录合计 16 个 SKILL.md 含 `disable-model-invocation: true`（另有 `skills/in-progress/` 下 8 个，非正式发布目录）。`docs/engineering/ask-matt.md` 第 57 行的说法「插件的二十七个技能里有十六个带这个标记」与 16 这个数字一致。

---

## 第二部分：具体用法

### 2.1 ask-matt

20. 什么时候用（`docs/engineering/ask-matt.md` 第 11 至 17 行的对照表，5 行）：有个想法不知从哪开始（给主流程起点，以及这次构建是否小到可以跳过规格）；别人报来的缺陷和需求（给 triage 入口，并说明自己生成的工单不该走这个入口）；两个看起来可以互换的技能（给分界线，通常是一个具体判据：grill-me 还是 grill-with-docs 取决于是否在工作目录里，grill-with-docs 还是 wayfinder 取决于工作量能否单会话装下）；会话拖得很长要决定怎么处理上下文（给阶段边界五选项的排序树）；已经选好了某个技能（没有有用的输出，直接调用那个技能）。
21. 前置条件（docs 第 21 至 23 行）：路由器只点名技能，不负责安装，它指向的每个技能都必须已经安装；依赖跟踪器的路线（triage、to-spec、to-tickets、implement）假设 setup-matt-pocock-skills 已为仓库配好 issue 跟踪器，即使没配置路由器也会照样推荐。
22. 调用形态：`/ask-matt` 加一句处境描述。docs 第 17 行给的「正常工作的表现」：它以说出「接下来输入什么」结束然后就停；路线会提到哪里要清空或压缩上下文、哪里预期由人来评审；两个技能接近时会说清选哪个以及另一个为什么不适合。
23. 已知缺陷（docs 第 55 至 61 行，教程可作为避坑提示）：其一，它常报告「一半技能没安装」，原因是大部分技能带 `disable-model-invocation: true`，harness 不把它们放进注入代理上下文的技能清单，代理把清单当全集；技能其实装好了，权威来源是 `.claude-plugin/plugin.json`。其二，它按自己的一行摘要描述别的技能而不打开对方的 SKILL.md，有记录的一次会话里它仅凭摘要就建议跳过 to-spec；对策是先让它打开那个技能的 SKILL.md 再照做。

### 2.2 code-review

24. 什么时候用（`docs/engineering/code-review.md` 第 11 至 19 行对照表）：差异已存在、想知道做得对不对且做的是不是对的事，用 code-review；想在差异里找缺陷（空值路径、竞态、差一错误），用 Claude Code 自带的评审功能而不是这个技能；什么都还没写想测试先行，用 tdd；整份规格要构建且含评审，用 implement（它会自己调用本技能）；跑偏的是整个代码库，用 improve-codebase-architecture；有东西坏了不知道为什么，用 diagnosing-bugs。
25. 固定点必须由用户给出，「你不给，技能会开口要，而不是猜」（docs 第 20 行）。固定点的形式（SKILL.md 第 19 行）：提交 SHA、分支名、标签、`main`、`HEAD~5` 等。
26. SKILL.md 第 21 至 23 行的 git 命令，原样摘录：
```
git diff --merge-base <fixed-point>
git ls-files --others --exclude-standard
git log <fixed-point>..HEAD --oneline
git rev-parse <fixed-point>
```
第一条加第二条合起来是评审的 diff 范围；第四条用于在派出子智能体之前确认引用能解析，且 diff 非空，「坏引用和空 diff 应该在这里失败，而不是在两个并行子智能体内部失败」（第 23 行）。
27. 输出形态（SKILL.md 第 78 至 80 行；docs 第 85 至 89 行）：报告分 `## Standards` 和 `## Spec` 两个区块，原样或轻度清理，不合并、不重排；每条 Standards 发现引用仓库规范文件或点名坏味道并引用代码块，每条 Spec 发现引用规格原文；结尾一行总结给每条轴各自的发现总数和最严重问题，不跨轴评出唯一冠军。
28. 会评审未提交的工作（docs 第 79 至 81 行）：从与固定点的共同祖先以来的提交、已暂存和未暂存的改动、git 不忽略的新文件都在范围内；工作区里无关的改动也会被评审，「先把它们 stash（暂存收起）」。
29. 建议开新会话跑（docs 第 63 至 65 行）：在写代码的会话里评审，代理上下文里装着塑造这份代码的全部假设；一位读者的说法原文：「同一份上下文自己评审自己不是评审，是带斜杠命令的确认偏误。」
30. 发现结果不核对就不可信（docs 第 71 至 73 行）：「子代理的输出是假设，不是证据」，技能不对着文件逐条复核，行动之前先读每条发现的引用。没有收敛保证（docs 第 75 至 77 行）：判断题那半每次跑结果都不一样，「把一次评审当成一份线索清单。对有规则引用支撑的那些采取行动，然后收手。」
31. 与 Claude Code 内置 `/code-review` 的同名冲突及处理（docs/engineering/code-review.md 第 50 至 57 行，此处 docs 指 code-review 的文档页而非 ask-matt.md；命名空间前缀调用的范围决策另见 .out-of-scope/harness-name-collisions.md 第 13 至 19 行，该文件第 25 至 30 行登记 #423、#483、#857、#1019、#1037 五个过往请求）：内置的那个在差异里找缺陷，这个技能检查规格符合度和仓库标准；插件市场安装时每个技能带 `mattpocock-skills:` 前缀，普通技能安装时本地文件遮住内置的；推荐做法是在 `~/.claude/settings.json` 里设置：
```
"disableBundledSkills": true
```
这同时省下大量上下文，并让按名字调用 code-review 的技能（implement、implement-spec）调到本技能。

### 2.3 codebase-design

32. 什么时候用（`docs/engineering/codebase-design.md` 第 11 至 21 行）：已经知道要重新设计哪部分代码、需要思考它的形状时（接缝放哪、接口能收多小、一次抽取能不能替调用方消掉复杂度）；也用来裁定关于某个设计词含义的争论。对照表 5 行：模块的形状问题用本技能；领域用词问题（一个词多义、两人理解不同）用 domain-modeling；不知道该重新设计哪个模块用 improve-codebase-architecture；想让设计被人辩驳用 grilling；想构建具体行为且要扛得住重构的测试用 tdd。
33. 不该用的方式（docs 第 5、84 行）：它是参考资料，调用之前先明白它不开流程；「如果代理仅凭 `/codebase-design` 就开始读文件、提重构方案，说明它把参考资料误当成了驱动型技能。」
34. 已知误用案例（docs 第 54 至 56 行，issue #449，未关闭）：一个会话被告知「在 /codebase-design 里继续，推进那些未决事项」，代理挑中 DESIGN-IT-TWICE.md 的并行子智能体部分当流程跑，烧掉约 10 万 token，重新设计了用户从没提过的东西；绕开办法是调用驱动型技能（`/grill-with-docs`、`/improve-codebase-architecture` 或 `/tdd`），把 codebase-design 当它们的词汇表。
35. TypeScript 里怎么强制执行深模块，技能没有回答（docs 第 50 至 52 行，issue #458）：讨论串给了三个选项：包进一个类或 IIFE（立即执行函数）、做成 monorepo（单仓多包）里的一个包、用 dependency-cruiser 这类 linter 禁止绕过接口的 import。仓库 `skills/in-progress/setup-ts-deep-modules/SKILL.md` 是测试通道的技能，铺 `src/packages/<name>/index.ts` 约定，无文档页、不带 lint 规则。
36. SKILL.md 第 73 至 81 行与第 85 至 93 行的可测试性示例代码，原样摘录：
```typescript
// Testable
function processOrder(order, paymentGateway) {}

// Hard to test
function processOrder(order) {
  const gateway = new StripeGateway();
}
```
```typescript
// Testable
function calculateDiscount(cart): Discount {}

// Hard to test
function applyDiscount(cart): void {
  cart.total -= discount;
}
```
配套第三条规则（第 95 行）：「表面积要小。方法越少 = 需要的测试越少。参数越少 = 测试准备越简单。」

### 2.4 diagnosing-bugs

37. 用在难缠的问题上（`docs/engineering/diagnosing-bugs.md` 第 11 行）：「第一眼解不掉的缺陷、时有时无的不稳定失败、在两个已知正常状态之间引入的回退。它故意做得又慢又周全，所以你想一条消息就拿到答案的问题不适合用它。」
38. 对照表 8 行（docs 第 13 至 22 行）：能用症状描述的具体缺陷，本技能；慢接口或时序回退且知道变化前后状态，本技能（性能分支：先测基线再二分）；「这个代码库的瓶颈在哪」没有具体症状，不是本技能（它诊断已知故障，不做审计）；来自他人的原始缺陷报告，先走 triage；想用一次性代码回答设计问题，prototype；按测试先行构建计划行为，tdd；缺陷修好后问「当初怎样做才能避免它」，retro（同一会话）；没有合适接缝锁住缺陷，improve-codebase-architecture（由用户自己发起）。
39. 前置条件（docs 第 92 至 93 行）：「它不保存状态，不需要任何前置配置。」
40. 已知误触发（docs 第 59 至 60 行，issue #578，4 人报告）：只想快速提问也会触发，尤其在 GPT-5.6-Sol 上，代理会先搭复现场景再回答，造成明显延迟；被接受的修法是先用轻量办法、确有需要再升级到完整诊断，尚未发布；绕开办法：调用时说清「直接回答，不要诊断」，或在 harness 里关掉它的模型自动调用。
41. 人工检查点只有一处（docs 第 65 至 66 行，issue #124 未关闭）：阶段 3 的排序假设清单在验证前先给用户看，用户不在场时代理按自己的排序继续；插桩和修复之间没有门禁，代理可能在用户没认同根因判断时就开始写代码；想要这道门禁就在调用时直接说。
42. 与 triage 的重叠（docs 第 68 至 69 行）：一位读者的说法原文：「Triage 的第 3 步实际上就是 diagnosing-bugs 阶段 1 到 2 的一个浅而有界的实例，但两个文件都没提到对方。」先跑 triage 不算白跑，它的核实经常给出阶段 1 的大部分原材料，但本技能会把那些工作完整重做一遍。
43. 安全扫描器误报（docs 第 74 至 75 行）：Snyk 把本技能标成高风险；它是整套技能里唯一随附可执行 shell 脚本、指令还要求运行该脚本并对开发服务器发 curl 请求的技能，一个 `.sh` 文件加运行指令加对外 HTTP 请求足够触发静态扫描器；脚本本身约 30 行 `read -r -p` 提示。
44. 改名史（docs 第 77 至 78 行）：v1.0.0 把 `/diagnose` 改名为 `/diagnosing-bugs`，旧名字不存在，任何串着 `/diagnose` 的包装技能或存好的提示词都要更新。
45. 可直接进教程的命令与标签（`skills/engineering/diagnosing-bugs/SKILL.md`）：运行人在回路脚本 `bash hitl-loop.template.sh`（脚本头部注释第 7 行）；调试日志标签示例 `[DEBUG-a4f2]`（第 110 行），清理时 grep 这个前缀（第 136 行）；二分自动化交给 `git bisect run`（第 33 行）；性能基线测量工具（第 112 行）：计时 harness、`performance.now()`、profiler、查询计划。

### 2.5 domain-modeling

46. 什么时候用（`docs/engineering/domain-modeling.md` 第 13 至 20 行对照表）：两人对 "cancellation" 理解不同（定标准词，另一个列进 `_Avoid_`）；"Account" 在三个文件里干三份活（拆成 Customer 和 User）；刚做了难以回头的架构选择（过了门槛就提议写 ADR）。不该用：问题在模块形状，用 codebase-design；想开工前盘问整个计划，用 grill-with-docs（它在底下驱动本技能）；只想查一个词，「什么都不用。读 `GLOSSARY.md`。它就是一个文件。」
47. 前置条件（docs 第 24 至 29 行）：不需要任何前置准备，两个产物都是用到时才建：根目录 `GLOSSARY.md`（定下第一个词时创建；根目录有 `GLOSSARY-MAP.md` 时写进地图指向的各上下文）、`docs/adr/`（第一份过门槛的 ADR 出现时创建）。
48. 自动调用是最弱一环（docs 第 9 行）：当 grill-with-docs 或 wayfinder 说要加载它时，模型经常加载了 grilling 却跳过它；「如果一次盘问会话跑完而 `GLOSSARY.md` 没变，发生的就是这种情况」；对策是调用时把它和另一个技能一起点名。
49. 可直接引用的三条修复命令（docs 原文）：压缩臃肿词汇表（第 55 行）：`/grill-with-docs make my GLOSSARY.md more concise and remove any implementation details from it`；按限界上下文拆分（第 58 行）：`/domain-modeling split GLOSSARY.md by bounded context`；给既有仓库补文档（第 67 行）：`/grill-with-docs help me scaffold my existing repo with a GLOSSARY.md`，一位用户报告文件成型前被问了 50 多个问题。
50. 词汇表膨胀是被报告最多的问题，跨多个模型（docs 第 44 行）：「没人盯着的话，模型会把『写入 `GLOSSARY.md`』当成把你给的每个答案都存下来的许可，文件就变成一份滚动的规格。」体积只是症状，原因是收进了实现细节和不该进词汇表的决定（第 55 行）。
51. 改名史（docs 第 61 行）：1.3.0 之前词汇表文件叫 `CONTEXT.md` 和 `CONTEXT-MAP.md`；旧仓库重跑 `/setup-matt-pocock-skills`，它会提出用 `git mv` 移动文件并更新 `docs/agents/domain.md`。`CHANGELOG.md` 第 75 行记录了这次改名涉及的全部技能清单（domain-modeling、grill-with-docs、improve-codebase-architecture、setup-matt-pocock-skills、triage、tdd、diagnosing-bugs、ask-matt、codebase-design、wait-what、pr）。
52. 想用自己的 ADR 格式目前做不到顺畅（docs 第 70 行，issue #557 未关闭）：词汇表和 ADR 两半装在同一个技能里发布；现在的选项是把技能复制到本地再改，或在仓库自己的代理文档里覆盖 ADR 约定。
53. 交叉核对的边界（docs 第 46 至 50 行）：它只核对代码和已提交的 `GLOSSARY.md` 与 ADR，不搜 issue 跟踪器（issue #717 未关闭）；几个月前在已关闭 issue 里定过案的命名冲突会被当成新问题再提一遍；绕开办法是把指示写进自己仓库的 `docs/agents/domain.md`，「技能已经会读那个文件」。

### 2.6 grill-with-docs

54. 什么时候用（`docs/engineering/grill-with-docs.md` 第 11 至 19 行对照表）：一个仓库加一个能在单会话内定下来的改动，用本技能；一个完全没有领域文档的仓库也没有具体功能要做，用本技能并把对象对准仓库。不该用：根本不在工作目录里干活，用 grill-me；单会话装不下的工作（全新构建、大功能），用 wayfinder；决定卡在别人脑子里的知识上，用 to-questionnaire。分界原文（第 21 行）：「单会话规划用 `/grill-with-docs`，多会话规划用 `/wayfinder`。」
55. 前置条件（docs 第 25 至 27 行）：技能往仓库里写，所以要在一个写坏了也不致命的地方；它需要 grilling 和 domain-modeling 两个技能在场，因为它自己的 SKILL.md 只有一行委派；「只装 `grill-with-docs` 得到的是一个干不了活的技能」（原文）。
56. 产物三档（docs 第 31 至 39 行表格）：一个词（项目对某个东西自己的叫法）写进 `GLOSSARY.md`，随写随记；一个过三道门槛的决定（难以回头、没有背景会让人意外、是真实取舍）写成 `docs/adr/` 下的一份 ADR；其余一切只留在对话里，别处没有。第 39 行原文要点：「一次会话产出了更锋利的词汇表和零份 ADR，这是按设计在正常工作」，这意味着大部分共识只存在于达成它们的上下文窗口里，所以「把同一场对话交给 to-spec，不要清空它」。
57. 已知缺陷两条（docs 第 49 至 52 行）：其一，技能运行在另一个编排层里面时（规格驱动开发的包装器、多代理框架、把它当流水线一步的规则），写文件的那半悄悄没发生而盘问照常进行，已立案未修复，处在那种环境要先检查工作目录再信会话产出。其二，被报告最多的问题：两个依赖都没加载时，代理一次性倒出全部问题、毫无结构、从不提 `GLOSSARY.md`；部分加载（grilling 加载了、domain-modeling 没有）时得到一场不错的盘问和零书面痕迹；发生频率取决于模型和 effort（推理投入程度）档位；怀疑发生了就直接问代理加载了哪些技能。
58. 会话结束后做什么（docs 第 61 行）：主流程里的答案是 to-spec，在同一场对话里接着跑；改动小到可以立刻构建就直接去 implement。收尾留言经常是开放式的，这是已知问题。
59. 改名提议（docs 第 63 至 64 行）：有一个未关闭的建议把技能改名为 `grill-domain-model`，没有进展。

---

## 第三部分：内部机制

### 3.1 ask-matt 的路由机制

60. SKILL.md 正文本身就是一张手写地图，不是扫描安装内容（`docs/engineering/ask-matt.md` 第 5 行）。它不会盘问、不会写规格、不会打开文件、不会直接触发它点名的技能，「你拿到的只是下一步该输入的内容，输入动作由你自己完成」（同句）。
61. 核实义务（`skills/engineering/ask-matt/SKILL.md` 第 11 行原文）：「在说明某个技能做什么、或建议跳过某个步骤之前，先读那个技能的 SKILL.md：这里的摘要只用来帮你定位。」docs 第 59 至 61 行记录了这条要求经常没被执行，只有用户反驳之后才去核实。
62. SKILL.md 的结构（节标题与行号）：核心概念定义（第 13 行：一个**流程**是穿过多个技能的一条路径；大多数路径沿一条**主流程**走，另有三个**入口**汇入）；主流程（第 15 至 34 行）；上下文卫生（第 36 至 40 行）；入口（第 42 至 54 行）；代码库健康（第 56 至 60 行）；底层词汇（第 62 至 67 行）；阶段边界（第 69 至 79 行）；独立技能（第 81 至 93 行）；前置条件（第 95 至 97 行，指向 `/setup-matt-pocock-skills`）。
63. 主流程四步（第 17 至 34 行）：第一步 `/grill-with-docs` 用盘问打磨想法，只要在一个工作目录里工作就从这里开始，它是有状态的，把学到的东西存进 `GLOSSARY.md` 和 ADR；没有工作目录改用 `/grill-me`，「两者跑的是同一个 `/grilling` 原语」（第 19 行）。第二步分支：某个问题需要能运行的答案（状态、业务逻辑、必须亲眼看的 UI）就绕道原型：先 `/handoff` 交接出去，对着交接文件开新会话，用 `/prototype` 以用完即弃的代码回答问题，再 `/handoff` 带回来（第 20 至 23 行）。第三步分支：跨多会话的构建，先 `/to-spec` 把线程变成规格，再 `/to-tickets` 拆成 tracer-bullet 工单，然后二选一：每张工单跑一次 `/implement` 且每张之间 `/clear` 清空上下文，或用 `/implement-spec` 一次跑完整份规格（把工单读成任务图，在就绪前沿上并行运行实现者子智能体，成果落到一条集成分支）；单会话构建就地跑 `/implement`（第 24 至 28 行）。两种方式下代码都由 `/tdd` 构建、用 `/code-review` 收尾；`/pr` 负责 pull request 正文形态，它是模型调用的（第 30 至 32 行）。第四步 `/retro` 收口，回看会话并对智能体的环境（导航指针、自动检查、编码规范、引导文件、工具链）提改动建议，不是对代码（第 34 行）。
64. 上下文卫生（第 36 至 40 行）：把步骤 1 到 3 保持在一个不间断的上下文窗口里，`/to-tickets` 完成前不要 compact 或 clear；之后每次 `/implement` 从头开始；`/retro` 要在它回看的那个会话里、清空之前运行，清空之后就把指针指向那个会话的日志；上限是聪明区（约 150k token），逼近上限时在最近的阶段边界 `/compact` 再继续，「不要降级硬撑」。
65. 三个入口（第 42 至 54 行）：`/triage` 处理 bug 和需求堆积，只用于不是用户创建的 issue，`/to-tickets` 产出的工单已是可接手状态、不要再分诊；`/diagnosing-bugs` 处理「有东西坏了」，它在拿到紧密反馈回路之前拒绝空谈理论，修好后同一会话跑 `/retro`，若结论是没有好接缝能锁住 bug 就转 `/improve-codebase-architecture`；`/wayfinder` 处理一个会话装不下的又大又雾的工程，在 issue 跟踪器上铺一张由决定工单组成的共享地图，「产出的是决定，不是交付物」，地图清晰后「它交接，不构建」，在 `/to-spec` 处汇入主流程。
66. 底层词汇（第 62 至 67 行）：`/domain-modeling` 管领域语言（挑战含糊术语、解决一词多义、把难以逆转的决定记成 ADR，是 `/grill-with-docs` 驱动的主动纪律）；`/codebase-design` 管深模块词汇（module、interface、depth、seam、adapter、leverage、locality），「`/tdd` 和 `/improve-codebase-architecture` 都说这套语言」。两份都是模型调用的参考资料，「跑在其他技能底下」，是各自词汇的唯一权威出处。
67. 独立技能一览（第 81 至 93 行）：`/grill-me`（无状态盘问）；`/grilling`（盘问原语本身，「`/triage`、`/wayfinder` 和 `/improve-codebase-architecture` 也都在内部跑它」，只有想要不加外壳的纯盘问时才直接调用）；`/prototype`（用完即弃程序回答设计问题，原型保留在主分支之外的 `prototype/<name>` 分支上）；`/research`（后台智能体对照第一手资料调查，产出带引用的 Markdown 文件）；`/to-questionnaire`（给「答案在别人脑子里」的缺口写问卷，是 `/grill-me` 的反向操作）；`/wizard`（生成交互式 bash 向导脚本处理只有人能做的步骤，模型调用）；`/wait-what`（对没讲明白的消息做事后补救，用 `GLOSSARY.md` 的词汇重讲）；`/teach`；`/writing-for-agents`。

### 3.2 PHASE-BOUNDARIES.md 附属文件机制

68. 引用位置：`skills/engineering/ask-matt/SKILL.md` 第 79 行是全文唯一引用处，原文：「读 [PHASE-BOUNDARIES.md](PHASE-BOUNDARIES.md) 看有序决策树：五个问题、每个分支背后的推理，以及为什么第一手资料的代价让 **Continue** 成为最先要排除的选项。决定要**在**边界处做；阶段中途，要么继续，要么把剩下的拆给子智能体。」即：ask-matt 遇到「会话上下文怎么处理」这类问题时才按需读它。
69. 定义（`skills/engineering/ask-matt/PHASE-BOUNDARIES.md` 第 3、5 行）：阶段是会话内的一块工作（盘问、实现、QA），「这个定义故意模糊：当你心想『好，这块算完了』，阶段就结束」；阶段边界是两个阶段之间的空隙，是这个决定唯一该做的位置；「阶段中途做压缩，智能体会丢掉思路」。
70. 五个选项（第 9 至 15 行表格）：Continue（留在会话里，完全不切换上下文）、`/clear`（清空上下文窗口从零开始）、`/handoff`（写一个可携带的 markdown 文件，用它到任何地方开会话）、Subagent（把任务送进自己的上下文窗口，拿回一份报告）、`/compact`（压缩当前上下文，用摘要开新会话）。
71. 决策树（第 17 至 40 行），从上往下过，第一个「是」定案：问题一，能在这个会话里继续吗？两种情况为是：下个阶段需要把这个阶段当第一手资料用，或还剩足够聪明区（约 150k token）；「从盘问进入实现是标准的是：实现要的是逐字的推理过程，不是它的摘要」；继续不花钱不丢东西，所以先排除它。问题二，当前上下文跟接下来的事无关吗？可以全丢就 `/clear`，它是盘面上最便宜的一步，且旧会话仍可恢复；判断失误的代价是单向的：「清掉一份*相关*的上下文，你就丢掉了所做一切的**原因**，把 diff 读多少遍都找不回来。」问题三，需要交接吗？`/handoff` 只有四种情况：换新的宿主工具（例如从 Claude 换到 Codex）、搬到新目录或新仓库、把工作发给同事、分叉一个阶段中途发现的支线任务；「这个列表就是全部条件」，它买到的是可携带性。问题四，任务能在 AFK（离开键盘）时完成吗？范围收得够小、无人引导能跑完就送进子智能体；「自动评审是标准场景」。问题五，其余情况 `/compact`：给它一句指令（原文示例 `/compact we're going to QA this area`），摘要就会保留下个阶段需要的东西；「`/compact` 是**默认项，不是首选项**」，从这里开始的失败模式是「一个新会话对摘要压平的某个决定自信满满地持错误认识」。
72. 第一手与第二手资料对照表（第 42 至 51 行）：除 Continue 外每一步都把第一手资料变成第二手资料；第一手（Continue）：信息完整、噪音多、腾挪空间小；第二手（`/compact`、`/handoff`）：信息有损、噪音少、腾挪空间大；「只有当留下的代价超过丢失的代价时，你才付有损的钱」。
73. 收尾（第 53 至 55 行）：这些问题不客观，同一个边界在两天里可以有两种走法；「价值在于**按顺序**问这些问题，在边界处问，而不是在工作的中途问」。

### 3.3 code-review 执行流程（SKILL.md 五步）

74. 第 1 步钉住固定点（第 17 至 23 行）：见第 26 条的命令摘录。
75. 第 2 步找规格来源（第 25 至 33 行），按顺序：提交信息里的 issue 引用（`#123`、`Closes #45`、GitLab `!67`），按跟踪器文档里的流程去取；用户作为参数传入的路径；`docs/`、`specs/` 或 `.scratch/` 下与分支名或功能匹配的规格文件；都找不到就问用户，用户说没有则 Spec 子智能体跳过并报告「没有可用的规格」。开头（第 13 行）还要求：issue 跟踪器应该已经提供给你了，没有就让用户运行 `/setup-matt-pocock-skills`。
76. 第 3 步找规范来源（第 35 至 56 行）：在整个仓库搜索每一个写明代码该怎么写的文件，`CODING_STANDARDS.md` 或 `CONTRIBUTING.md` 存在时必须列入清单；此外 Standards 轴始终携带固定的坏味道基线：12 种 Fowler 代码坏味道，出自《重构》第 3 章，「即使仓库什么都没写也适用」；两条约束规则原文：「**仓库说了算。**仓库成文的规范永远优先；仓库认可了基线本来会标记的东西，就压下那个坏味道」「**永远是判断题。**每个坏味道都是带标签的启发式（『可能是 Feature Envy』），绝不是硬性违规」；工具已强制的内容一律跳过；12 种坏味道逐条按「是什么、怎么修」写（第 45 至 56 行，全文见第四部分第 121 条）。
77. 第 4 步并行启动两个子智能体（第 58 至 74 行）：「把两个子智能体调用一起发出，放在前台，然后汇总它们返回的报告」；「每个子智能体都要在全新的上下文窗口里启动」（第 11 行），「互不污染对方的上下文」（同处）。Standards 子智能体提示词包含：两条 diff 命令和提交清单、规范来源文件清单、外加第 3 步的完整坏味道基线（「子智能体没有其他途径拿到它」）、任务说明（按文件或 hunk 报告违反成文规范的每一处并引用文件加规则条文，报告基线坏味道并点名加引用 hunk，区分硬性违规和判断题，仓库成文规范覆盖基线，工具已强制的跳过）。Spec 子智能体提示词包含：两条 diff 命令和提交清单、规格的路径或取回的内容、任务说明（报告三类：规格要求了但缺失或只做了一半的需求、diff 里没被要求的行为即范围蔓延、看起来实现了但实现方式看着不对的需求；每条发现都引用规格原文）。规格缺失就跳过 Spec 子智能体并在最终报告注明。
78. 第 5 步汇总（第 76 至 80 行）：见第 27 条。
79. 为什么是两条轴（第 82 至 89 行）：「代码遵循了所有规范，但实现了错的东西：**Standards 过，Spec 挂。**」「代码完全照 issue 要求做了，但破坏了项目惯例：**Spec 过，Standards 挂。**」分开报告，一条轴就遮不住另一条。
80. 已知缺陷（`docs/engineering/code-review.md` 第 59 至 61 行，未修复，多人在不止一种 harness 复现）：两个子智能体的提示词都没禁止再委派，子智能体可以再次找到本技能、再次扇出，有一份报告里的代理数量超过 50 个；分支副本上的修法是在两个子智能体任务说明末尾各加一行，原文：「不要调用 `/code-review`，也不要派出更多代理：直接完成这次评审。」另一种修法在 harness 层面处理；两种都没进正式发布；无人值守跑它时要盯着代理数量。
81. 仓库文件读写：读规范来源文件、规格文件、跟踪器文档、git 历史与 diff；不写任何仓库文件，输出是对话里的评审报告。
82. 上下游（docs 第 93 至 99 行）：本技能是构建链靠尾部的评审步骤，链条是 grill-with-docs 然后 to-spec 然后 to-tickets 然后 implement 然后 code-review 然后 retro；implement 提交前调用它，implement-spec 对整条集成分支跑一次；retro 在它之后运行并对它调优（评审漏掉某类错误时，retro 提出检查项或 `CODING_STANDARDS.md` 规则供 Standards 轴以后读取）；pr 在评审过的工作要提交上线时写拉取请求正文；to-spec 和 to-tickets 产出 Spec 轴对照的文档，「规格含糊，那个维度就含糊」；improve-codebase-architecture 是面向整个代码库的对应技能。`skills/engineering/README.md` 第 16 至 17 行独立佐证：implement「提交前用 `/code-review` 收尾」，implement-spec「最后用 `/code-review` 收尾」。

### 3.4 codebase-design 的词汇表与两个附属文件

83. 用词纪律（`skills/engineering/codebase-design/SKILL.md` 第 12 行原文）：「精确使用这些词：不要换成 "component"、"service"、"API" 或 "boundary"。用词一致是这一切的全部意义。」
84. 八个词的定义在第 14 至 28 行（全文见第四部分第 117 至 124 条）。SKILL.md 开头（第 8 行）给设计目标：「给调用方杠杆、给维护者局部性、给所有人可测试性。」
85. 深与浅（第 30 至 52 行）：深模块等于小接口加大实现，浅模块等于大接口加小实现（避免）；SKILL.md 用两幅盒式字符示意图表示（第 34 至 42 行、第 46 至 52 行）；设计接口时问三个问题（第 54 至 58 行）：方法数量能减少吗、参数能简化吗、能把更多复杂度藏进里面吗。
86. 四条原则（第 60 至 65 行原文要点）：深度是接口的属性不是实现的属性（深模块内部可以由小的、可 mock、可替换的部件组成，它们只是不属于接口；一个模块可以同时有内部接缝和外部接缝）；删除测试（想象删掉这个模块：复杂度随之消失说明它只是过一遍手，复杂度在 N 个调用方重新出现说明它配得上存在）；接口就是测试面（调用方和测试跨的是同一条接缝，想测到接口外面多半是模块形状错了）；「一个适配器是假想接缝。两个适配器才是真接缝。」
87. 关系（第 97 至 103 行）：一个 Module 恰好有一个 Interface；Depth 是 Module 的属性、对照 Interface 度量；Seam 是 Interface 所在的位置；Adapter 坐在 Seam 上满足 Interface；Depth 给调用方产出 Leverage、给维护者产出 Locality。
88. 被否决的表述（第 106 至 109 行）：否决 Ousterhout 的「深度 = 实现行数与接口行数之比」，理由是「这会奖励往实现里注水」，改用「深度即杠杆」；否决把 Interface 当成 TypeScript 的 `interface` 关键字或类的公开方法（太窄，这里的接口包括调用方必须知道的每一条事实）；否决 Boundary（会和 DDD 的限界上下文混淆，要说 seam 或 interface）。
89. 附属文件引用位置：SKILL.md 第 111 至 114 行「深入阅读」一节，两条原文：「**按依赖类型加深一簇模块**，见 [DEEPENING.md](DEEPENING.md)：依赖分类、接缝纪律，以及替换而非叠加的测试策略」「**探索备选接口**，见 [DESIGN-IT-TWICE.md](DESIGN-IT-TWICE.md)：启动并行子智能体，用几种根本不同的方式设计接口，再从深度、局部性和接缝位置三个角度比较」。`docs/engineering/codebase-design.md` 第 46 行佐证按需读取：「有两个配套文件走得更远，技能按需读取而不是一开始就读。」
90. DEEPENING.md 机制（`skills/engineering/codebase-design/DEEPENING.md`）：开头声明假定已掌握 SKILL.md 的四个词（module、interface、seam、adapter）。依赖分四类，类别决定加深后的模块如何跨接缝测试（第 7 至 25 行）：一，进程内：纯计算、内存状态、没有 I/O，永远可以加深，合并模块后直接透过新接口测试，不需要适配器；二，本地可替代：有本地测试替身的依赖（Postgres 用 PGLite、内存文件系统），加深后的模块跑着替身测，接缝是内部的、外部接口上不暴露端口；三，远端但自有（Ports & Adapters）：跨网络边界的自家服务（微服务、内部 API），在接缝处定义一个端口（port，接口），深模块负责逻辑、传输方式作为适配器注入，测试用内存适配器、生产用 HTTP/gRPC/队列适配器，第 21 行给了建议表述原文：「在接缝处定义一个端口，为生产实现一个 HTTP 适配器、为测试实现一个内存适配器，这样即使部署跨网络，逻辑也集中在一个深模块里」；四，真外部依赖（Mock）：不掌控的第三方服务（Stripe、Twilio 等），外部依赖作为注入的端口接进来，测试提供 mock 适配器。接缝纪律（第 27 至 30 行）：重申「一个适配器是假想接缝。两个适配器才是真接缝」，单适配器接缝只是绕路；内部接缝只被自己的测试使用，不要因为测试在用就把它通过接口暴露。测试策略「替换，不要叠加」（第 32 至 37 行）：加深后模块的接口上有了测试，针对浅模块的旧单元测试就成了废物、删掉；在接口上写新测试；断言透过接口可观察的结果、不断言内部状态；测试应该能挺过内部重构，「如果一个测试在实现变化时不得不跟着改，它就测到接口外面去了」。
91. DESIGN-IT-TWICE.md 机制（`skills/engineering/codebase-design/DESIGN-IT-TWICE.md`）：出自 Ousterhout 的 "Design It Twice"，「你的第一个想法不太可能是最好的」（第 3 行）；触发时机（同句）：「当用户想为一个选定的加深候选探索备选接口时，使用这个并行子智能体模式」。三步流程：第 1 步勾勒问题空间（第 9 至 17 行）：启动子智能体之前为选定候选写一份面向用户的说明，包含新接口必须满足的约束、依赖哪些依赖项及其类别（引用 DEEPENING.md）、一段粗略示意代码草图（「不是提案，只是把约束变具体的手段」）；展示给用户后立刻进第 2 步，「子智能体并行工作期间，用户阅读和思考」。第 2 步启动子智能体（第 19 至 38 行）：并行启动 3 个以上，每个在全新上下文窗口里，每个产出根本不同的接口；每个子智能体拿一份单独的技术简报（文件路径、耦合细节、依赖类别、接缝后面装什么），并给不同的设计约束，四条原文：智能体 1「把接口最小化：至多 1 到 3 个入口。最大化每个入口的杠杆」、智能体 2「把灵活性最大化：支持多种用例和扩展」、智能体 3「为最常见的调用方优化：让默认情况不费吹灰之力」、智能体 4（如适用）「围绕 ports & adapters 设计跨接缝依赖」；简报同时带 SKILL.md 词汇和 GLOSSARY.md 词汇，「让每个子智能体的命名与架构语言和项目领域语言保持一致」（第 30 行）；每个子智能体输出 5 项：接口（类型、方法、参数，外加不变量、顺序、错误模式）、使用示例、实现在接缝后面藏了什么、依赖策略和适配器、取舍（哪里杠杆高哪里单薄）。第 3 步呈现与比较（第 40 至 44 行）：按顺序呈现、逐个消化、用文字比较，比较角度是深度（接口处的杠杆）、局部性（变更集中在哪）、接缝位置；比较后给出自己的推荐，元素组合更好就提混合方案，「要有立场：用户要的是一个明确的判断，不是一份菜单」。
92. DESIGN-IT-TWICE.md 的跨平台限制（`docs/engineering/codebase-design.md` 第 70 至 72 行，issue #564 未关闭）：上游原文写的是「用 Agent 工具并行派出 3 个以上子代理」，"Agent" 是 Claude Code 一个工具的名字，其他 harness 里可能没有叫这个名字的工具，「并行设计这一段的跨平台程度低于技能元数据的暗示」。（注：中文版 DESIGN-IT-TWICE.md 第 21 行的措辞是「并行启动 3 个以上的子智能体」，未出现工具名 Agent。）
93. 历史与扩展请求（docs 第 58 至 64、74 至 76 行）：本技能替代了已退役的 `design-an-interface` 并接管其内容，「设计两遍」技法以 DESIGN-IT-TWICE.md 形式随本技能发布；不计划再做单独的 `/interface-design`；有人提议把 Parnas 的 module secrets、Page-Jones 的 connascence（issue #180）和实现内部的渐进式披露（issue #303）加进词汇表，都开着没合并，技能自己给的理由：「一个没人能一致使用的词比没有这个词更糟」；模块概念与文件系统结构无关（issue #95 与 #458 的回复：「用那种文件结构完全可能做出浅模块」）。
94. 与 tdd 的分工（docs 第 66 至 68 行）：v1.0 曾把 tdd 里的深模块行内注释删掉换成本共享技能但没补指路引用，现在引用已在 tdd 里；「`tdd` 仍然拥有『接缝』这个词，指你*在那里*写测试的边界；本技能拥有接缝背后的模块形状。」
95. 仓库文件读写：SKILL.md 与两个附属文件都不读写固定仓库文件；唯一涉及仓库文件的是 DESIGN-IT-TWICE.md 第 30 行要求简报携带 GLOSSARY.md 词汇。

### 3.5 domain-modeling 执行机制与三个产物文件

96. 定位（`skills/engineering/domain-modeling/SKILL.md` 第 8 行原文要点）：主动的纪律，「在术语和决定成形的那一刻把它们写进术语表和决定记录」；只是读 `GLOSSARY.md` 取词汇不算这个技能（「那是一行习惯，任何技能都做得到。这个技能用于你在改变模型的时候，不是只在消费模型的时候」）。
97. 文件结构（第 10 至 40 行）：多数仓库只有一个限界上下文：根目录 `GLOSSARY.md` 加 `docs/adr/`（顺序编号文件，示例名 `0001-event-sourced-orders.md`、`0002-postgres-for-write-model.md`）。根目录存在 `GLOSSARY-MAP.md` 时仓库有多个上下文：根 `docs/adr/` 放系统级决定，各上下文目录（示例 `src/ordering/`、`src/billing/`）各有自己的 `GLOSSARY.md` 和 `docs/adr/`。文件延迟创建（第 40 行原文）：「有东西要写时才建。没有 `GLOSSARY.md`，就在第一个术语敲定时创建。没有 `docs/adr/`，就在需要第一份 ADR 时创建。」
98. 会话期间六个动作（第 42 至 66 行）：对照术语表提出挑战（第 46 行示例原文：「你的术语表把 'cancellation' 定义为 X，但你这时的意思像是 Y。到底是哪个？」）；打磨含糊的语言（第 50 行示例原文：「你说 'account'：你指的是 Customer 还是 User？这是两个不同的东西。」）；给通用名词加限定（第 54 行：action、event、status、type 这类通用名词在同一上下文有两个意思时，用拥有它的概念限定，「用 **Message Action**，不用 **Action**」；跨上下文时保持原样）；讨论具体场景（第 58 行：用探查边界情况的场景做压力测试，逼用户把概念之间的边界说精确）；与代码交叉核对（第 62 行示例原文：「你的代码取消的是整个 Order，但你刚说可以部分取消。哪个是对的？」）；就地更新 GLOSSARY.md（第 64 至 68 行：「术语一敲定，当场更新」「不要攒一批再写：发生一条记一条」；格式用 GLOSSARY-FORMAT.md；「`GLOSSARY.md` 必须完全不含实现细节。不要把 `GLOSSARY.md` 当规格、草稿本或实现决定的存放处。它是术语表，仅此而已」）。
99. ADR 三道门槛（第 70 至 78 行原文）：「只有以下三条全部成立时，才提议创建 ADR」：一，难以逆转（以后改主意的代价不小）；二，缺了背景会让人费解（未来的读者会纳闷「他们为什么这么做？」）；三，真实取舍的结果（确实存在别的选项，出于具体的理由选了这一个）。「三条缺任何一条，就跳过 ADR。格式用 [ADR-FORMAT.md](./ADR-FORMAT.md) 里的。」注意措辞是「提议创建」，docs 第 39 行补充：ADR「只提出建议，不擅自写」。
100. ADR-FORMAT.md 机制（`skills/engineering/domain-modeling/ADR-FORMAT.md`，被 SKILL.md 第 78 行引用）：ADR 放 `docs/adr/`，按顺序编号 `0001-slug.md`、`0002-slug.md`；目录延迟创建；模板原文：
```md
# {Short title of the decision}

{1-3 sentences: what's the context, what did we decide, and why.}
```
「一份 ADR 可以只有一个段落。价值在于记下*做过*这个决定和*为什么*，不在于填满小节」；可选小节只有两个：Considered Options（只有被否掉的备选值得记住时才写）、Consequences（只有不明显的下游影响需要点名时才写）；决定变了怎么办（第 26 行原文要点）：「代码说的是应用做_什么_，这一点永远以代码为准。ADR 补的是_为什么_」，代码走出某份 ADR 的范围时为新决定写新 ADR、在 Considered Options 里列出旧做法、然后删掉旧 ADR（「Git 里存着它」），达不到标准的 ADR 同样要删；编号规则（第 30 行）：扫描 `docs/adr/` 找到已有最大编号加一；第 42 至 51 行列出七类够格的决定：架构形态（monorepo、事件溯源写模型加 Postgres 读模型投影）、上下文之间的集成模式（领域事件通信而非同步 HTTP）、带锁定效应的技术选择（数据库、消息总线、认证提供方、部署目标；「不是每个库都算：只算那些换一个要花一个季度的」）、边界与范围决定（客户数据归 Customer 上下文所有，其他上下文只按 ID 引用；「明确的不做，和做一样有价值」）、对显而易见路径的刻意偏离（手写 SQL 而不是 ORM；「这些能阻止下一位工程师去『修正』一个刻意为之的东西」）、代码里看不出来的约束（合规不能用 AWS、合作方 API 合同要求响应低于 200ms）、否决理由不明显的备选方案（考虑过 GraphQL 因微妙理由选了 REST，「否则六个月后会有人再提 GraphQL」）。
101. GLOSSARY-FORMAT.md 机制（`skills/engineering/domain-modeling/GLOSSARY-FORMAT.md`，被 SKILL.md 第 66 行引用）：结构模板：一级标题是上下文名，接一两句上下文描述，`## Language` 小节下每个词条是粗体术语加冒号、一两句定义、一行 `_Avoid_` 列出被否决的同义词（模板示例词条：Order、Invoice、Customer，其中 Invoice 的定义引用了 **Order** 和 **Customer**）。五条规则（第 27 至 31 行）：要有立场（同一概念多个叫法时选出最好的一个，其余列进 `_Avoid_`）；定义要短（最多一两句，「定义它是什么，不是它做什么」）；定义里提到其他术语表词条时加粗；只收本项目上下文特有的术语（「通用编程概念（超时、错误类型、工具模式）不够格，哪怕项目大量使用它们」）；出现自然聚类时把术语分组到子标题下。多上下文时根目录放 `GLOSSARY-MAP.md`，含 `## Contexts`（每个上下文一条：链接加一句职责描述，示例是 Ordering、Billing、Fulfillment 三个上下文）和 `## Relationships`（上下文之间的事件传递关系与共享类型，示例含 OrderPlaced 与 ShipmentDispatched 两个事件名及共享的 CustomerId、Money 类型）（第 39 至 53 行）。结构推断规则（第 55 至 61 行）：`GLOSSARY-MAP.md` 存在就读它找到各上下文；只有根目录一个 `GLOSSARY.md` 就是单上下文；两者都不存在就在第一个术语敲定时延迟创建根目录 `GLOSSARY.md`；存在多个上下文时推断当前话题关联哪一个，推断不出来就问。
102. docs 页对两种产物的门槛对比（`docs/engineering/domain-modeling.md` 第 35 至 40 行表格）：GLOSSARY.md 装「词」，写入门槛是「一个含糊的词定成了标准词」，随写随记，永远不装实现细节、规格、草稿笔记、通用编程概念；ADR 装「一个决定，一到三句话：背景、选择、理由」，门槛是三条全中，只提出建议不擅自写，永远不装「本次会话每个选择的流水账」。「词汇表和 ADR 的门槛不一样。这个技能的大部分麻烦都来自把两者搞混。」（第 33 行）
103. docs 第 5 行的产出观：「最后写出来的词汇表只是一个会话的摘要；随写随记的版本才是会话的产出。」第 85 行的正常工作表现：「`GLOSSARY.md` 变短的次数和变长的次数差不多。」
104. 词汇表该不该值的争论（docs 第 72 至 73 行，教程可作为选型提示）：DDD 离实现越近越没用，回报在上游的命名和概念对齐；同义词管控在命名边界上最要紧（模块名、表名、状态枚举、issue 标题、CLI 命令）；「没人评审、由代理写出的词汇表比没有更糟，它会充满自信的断言，后续会话把它们当成真的」；只有一天的构建就跳过它。
105. 不能做的事（docs 第 75 至 76 行）：不能把用户含糊的提示词转成领域语言，「你自己都不懂的领域语言，写下来也没有意义」；相关陷阱是不做建模却用领域词，「正确的名词盖在错误的概念上，产出的东西读起来对，其实不对」。

### 3.6 grill-with-docs 的委派机制与盘问技能族的关系

106. 整个 SKILL.md 正文只有一行（`skills/engineering/grill-with-docs/SKILL.md` 第 7 行原文）：「调用 Skill 工具两次，分别传入 "grilling" 和 "domain-modeling"。」组合关系（`docs/engineering/grill-with-docs.md` 第 27 行）：「grilling 提供盘问，domain-modeling 提供写入。」
107. grilling 技能位于 `skills/productivity/grilling/SKILL.md`（productivity 分类，不在 engineering 下），frontmatter：name: grilling；description：「围绕一个计划、决策或想法对用户不留情面地连续追问。当用户想给自己的思路做压力测试，或者用了任何带 grill 字样的触发说法时使用。」其机制（同文件第 6 至 30 行）：把过程组织成一棵设计树，每个决策分叉出挂在它下面的后续决策；按轮次推进，前沿是所有前置条件已定下来的决策；一轮把整个前沿问完，给每个问题编号并给出推荐答案，然后等用户回答完再进下一轮；每轮格式带固定的问题标记和推荐答案标记（原文第 12 至 22 行是格式模板）；「每个问题的措辞要让用户回答『是』就等于接受你的推荐答案」；查事实是智能体的工作（派带全新上下文窗口的子智能体去环境里查），决策归用户；前沿清空时会话才算结束，且在用户确认达成一致理解之前不要照着结论动手做事。
108. grill-me 与 grill-with-docs 的分界（`skills/engineering/ask-matt/SKILL.md` 第 19、85 行；`docs/engineering/grill-with-docs.md` 第 3 至 5、15 行）：两者跑同一个 `/grilling` 原语；grill-me 无状态（「本地什么都不存，也不建 `GLOSSARY.md`」），用于不在工作目录里的场合（打磨计划、设计、稿子）；grill-with-docs 有状态、在磁盘留文件；「只要有仓库可留，它就严格优于另一个」（ask-matt 第 19 行原文）。
109. 同一委派模式出现在另外三个技能（grep 全仓核实，原文均为「调用 Skill 工具两次，分别传入 "grilling" 和 "domain-modeling"」或其变体）：`skills/engineering/triage/SKILL.md` 第 76 行（连环追问阶段，「一轮问题接一轮问题地把它追问成型」）；`skills/engineering/wayfinder/SKILL.md` 第 79、111、124 行；`skills/engineering/improve-codebase-architecture/SKILL.md` 第 64 行（用户选定候选项后）。加上 grilling 本体的说明（`skills/engineering/ask-matt/SKILL.md` 第 86 行：「`/triage`、`/wayfinder` 和 `/improve-codebase-architecture` 也都在内部跑它」），grill-with-docs 不是唯一的委派者，但它是唯一把「grilling 加 domain-modeling」组合作为全部正文的技能。
110. 主链位置（`docs/engineering/grill-with-docs.md` 第 76 至 82 行）：grill-with-docs 是主构建链的起点，链条为 grill-with-docs 然后 to-spec 然后 to-tickets 然后 implement 然后 code-review 然后 retro；「它在任何东西被写成规格之前运行。它产出共享理解和定下来的词汇，to-spec 随后据此合成规格，不再重新盘问你」；上游 wayfinder 负责单会话装不下的工作，并可以把地图的一部分交回给它。
111. 词汇表是主要产出（docs 第 41 行）：技能构建的是领域语言（项目自己的用词，商定一次后你、代理和同事不用再反复推敲）；docs 同时记录最强反对意见：「一个术语和它的大白话展开从模型那里拿到同样的结果，词汇主要缩短的是共享它的人与人之间的沟通。按这种看法，词汇表仍然有价值，只是价值归了人。」

### 3.7 diagnosing-bugs 六阶段与门禁

112. 总纲（`skills/engineering/diagnosing-bugs/SKILL.md` 第 8 至 10 行）：「对付疑难 bug 的一套纪律。只有理由明确成立时才允许跳过阶段。」开头即要求：「探索代码库时，读 `GLOSSARY.md`（如果存在），建立对相关模块的清晰认识，并检查你要动的区域里的 ADR。」
113. 脱敏段（第 12 至 17 行原文要点）：「这个技能要求你展示命令、输出和收集的产物。**先脱敏每一个机密**：在原位写 `<REDACTED>`。回路要建立在环境变量上，让凭据留在环境里，而不是出现在你展示的内容里。收集的产物带有认证头：只引用携带信号的那几行。」「如果脱敏后的输出不足以诊断 bug，明说，并问用户。」
114. 阶段 1 构建反馈回路（第 19 至 66 行）：「**这就是这个技能的本体。**其余全是机械动作。」（第 20 行）核心定义：一个对这个 bug 紧密的通过失败信号（一条能对这个 bug 变红的命令）；「在这一步花不成比例的力气。**要大胆。要用尽办法。不许放弃。**」（第 22 行）。构建方法按顺序 10 种（第 24 至 35 行）：失败测试（任何够得到 bug 的接缝：单元、集成、e2e）；Curl/HTTP 脚本打向运行中的开发服务器；CLI 调用用固定输入把 stdout 与已知正确的快照做 diff；无头浏览器脚本（Playwright/Puppeteer）驱动 UI 并对 DOM/console/network 做断言；重放收集的 trace（把真实网络请求、载荷、事件日志存到磁盘，在隔离环境里重走代码路径）；一次性 harness（拉起系统最小子集，一个服务、依赖用 mock，一次函数调用走到出 bug 的代码路径）；属性/模糊测试循环（bug 是「有时输出不对」时跑 1000 个随机输入找失败模式）；二分 harness（bug 出现在两个已知状态之间时，把「在状态 X 启动、检查、重复」自动化交给 `git bisect run`）；差分循环（同一输入分别跑旧版本和新版本或两种配置，diff 两边输出）；HITL bash 脚本（最后手段，原文：「必须由人来点时，用 `scripts/hitl-loop.template.sh` 驱动_人_，让回路仍然有结构。收集到的输出回流给你。」）。「建对了反馈回路，bug 就修好了 90%。」（第 37 行）
115. 收紧回路（第 39 至 47 行）：「把这个回路当产品对待」，三个方向：更快（缓存准备工作、跳过无关初始化、缩小测试范围）；信号更锐利（断言具体症状，不是「没崩」）；更确定（钉死时间、给 RNG 固定种子、隔离文件系统、冻结网络）。原文：「一个 30 秒还不稳定的回路，比没有回路好不了多少；一个 2 秒且确定的回路才叫紧密，才是调试的超能力。」
116. 非确定性 bug（第 49 至 51 行）：「目标不是干净复现，而是**更高的复现率**」；手段：把触发器循环跑 100 次、并行化、加压力、收窄时序窗口、注入 sleep；「50% 概率失败的 bug 可以调试；1% 的不行」。
117. 实在建不出回路时（第 53 至 55 行）：停下来明确说出来，列出试过的东西，向用户要三样之一：(a) 能复现它的环境的访问权限，(b) 一份脱敏的收集产物（HAR 文件、日志转储、core dump、带时间戳的录屏），(c) 添加临时生产插桩的许可；「**不要**在没有回路的情况下进入提假设环节」。
118. 阶段 1 完成判据（第 57 至 66 行）：能报出一条命令（脚本路径、测试调用或 curl），已经至少跑过一次并展示调用方式和脱敏后的输出，且满足四条勾选：能变红（驱动真实出 bug 代码路径、断言用户描述的原样症状，「不是『跑起来不报错』」）；确定（每次运行同样判定）；快（「秒级，不是分钟级」）；智能体可运行（能无人值守跑，「人只能通过 `scripts/hitl-loop.template.sh` 介入」）。第 66 行原文：「如果你发现自己在拥有这条命令之前就开始读代码建理论，**停下：直接跳到假设正是这个技能要防的失误。**没有能变红的命令，就没有阶段 2。」
119. 阶段 2 复现加最小化（第 68 至 86 行）：跑回路看它变红；确认三条勾选：失败模式是用户描述的那个（「错的 bug 换来错的修复」）、多次运行可复现、已抓下确切症状（报错信息、错误输出、耗时数据）。最小化：「一次只砍一样」（输入、调用方、配置、数据、步骤），每砍一样重跑一次回路，只留对失败起承重作用的元素；价值：缩小阶段 3 的假设空间，并在阶段 5 变成干净的回归测试；完成标志：「每个剩余元素都在承重：拿掉任何一个，回路就变绿」；「在复现**并且**最小化都完成之前，不要往下走」。
120. 阶段 3 提假设（第 88 至 98 行）：验证任何假设之前先生成 3 到 5 个排好序的假设；「一次只生成一个假设，会让你锚死在第一个说得通的想法上」；每个假设必须可证伪，预测格式原文：
```
If <X> is the cause, then <changing Y> will make the bug disappear / <changing Z> will make it worse.
```
「说不出预测，这个假设就是一种感觉：要么丢弃，要么磨锐」；验证之前把排序清单给用户看（「他们常有能瞬间重排的领域知识」，例子原文：「我们刚部署了一个和 #3 有关的改动」）；「别卡在这里等；用户 AFK 就按你的排序继续」。
121. 阶段 4 插桩（第 100 至 112 行）：每个探针必须对应阶段 3 的一个具体预测，一次只改一个变量；工具优先级：调试器/REPL 检查第一（「一个断点顶十条日志」），定向日志第二（打在能区分假设的边界上），「绝不『全量打日志再 grep』」；每条调试日志打唯一前缀标签（示例 `[DEBUG-a4f2]`），「最后清理就是一次 grep。没打标签的日志会活下来；打了标签的日志会被清掉」；性能分支：「性能退化问题，日志通常是错误工具」，改为先建立基线测量（计时 harness、`performance.now()`、profiler、查询计划）再二分，「先测量，后修复」。
122. 阶段 5 修复加回归测试（第 114 至 128 行）：「回归测试**先于修复**写，但前提是存在一个**正确的接缝**」；正确接缝的定义（第 118 行原文）：「测试能在调用点行使**真实 bug 模式**、且该模式确实在调用点发生」；接缝太浅的两种情形：bug 需要多个调用方而接缝上只能测单调用方，或单元测试复现不了触发 bug 的调用链，此时写回归测试「给的是假信心」；「**如果不存在正确的接缝，这本身就是发现。**记下来。是代码库架构在阻止这个 bug 被锁死。为下一阶段标记这一点」（第 120 行，对应 docs 第 22 行把这种情况路由给 improve-codebase-architecture）；接缝存在时五步（第 122 至 128 行）：把最小化后的复现变成该接缝上的失败测试；看着它失败（「如果你是靠改代码或改固定数据强行弄红的，先 `diff` 一份原始拷贝，证明改动确实生效，再信这个红」）；应用修复；看着它通过；对原始的未最小化场景重跑阶段 1 的反馈回路。
123. 阶段 6 清理（第 130 至 138 行）五条勾选：原始复现步骤不再复现（重跑阶段 1 的回路）；回归测试通过（或接缝缺失已记录在案）；所有 `[DEBUG-...]` 插桩已移除（grep 那个前缀）；一次性原型已删除（或移进明确标记的调试位置）；最终被证实的那个假设写进了提交/PR 说明，「让下一个调试的人学到东西」。
124. docs 页的门禁表（`docs/engineering/diagnosing-bugs.md` 第 43 至 55 行）：「这些阶段是门禁，不是清单。某个具体条件成立之前，代理不能进入下一阶段。」五行：进入阶段 2 要有一条点名的命令、已跑过并贴出输出、遇到这个缺陷能报红；进入阶段 3 要复现成功且已最小化；进入阶段 4 要有 3 到 5 个排好序、可证伪、写明预测的假设且测试前给用户过目；进入阶段 5 要探针对应具体预测、一次只动一个变量、日志带 `[DEBUG-a4f2]` 式标签；完成要原始复现不再复现、插桩全移除、提交信息点名被证实的假设。阶段 5 的例外：回归测试先于修复只在存在正确接缝时成立。
125. 文档不一致（核对结论，教程引用时注意）：`docs/engineering/diagnosing-bugs.md` 第 71 至 72 行说「没有任何指令要求代理做脱敏」并引 issue #674 称打码护栏「还开着，没实现」；但 `skills/engineering/diagnosing-bugs/SKILL.md` 第 12 至 17 行有完整脱敏段，上游英文仓库 `workspace/repos/mattpocock-skills/skills/engineering/diagnosing-bugs/SKILL.md` 第 14 行也有对应英文指令（原文以 "Redact every secret first" 开头）。即 docs 页在脱敏这一点上落后于 SKILL.md，两处说法矛盾，应以 SKILL.md 为准。
126. 与 retro、triage 的关系（docs 第 92 至 94 行）：ask-matt 会把「有东西坏了」路由到这里；修复落地后在同一会话跑 retro，「`diagnosing-bugs` 自己从不调用 `retro`，因为 `retro` 是由用户调用的」；triage 在它之前，用于以原始报告形式从别人那里进来的缺陷，做的是同样前两个阶段的更浅版本。主动巡查版本（「代码库瓶颈在哪」）曾被提议后关闭（issue #431），现在没有技能做这件事（docs 第 62 至 63 行）。

### 3.8 hitl-loop.template.sh 附属文件机制

127. 位置与规模：`skills/engineering/diagnosing-bugs/scripts/hitl-loop.template.sh`，共 45 行，bash 脚本。
128. 被主 SKILL.md 引用的两处：第 35 行（阶段 1 构建方法第 10 项，最后手段）和第 64 行（阶段 1 完成判据第四条，人只能通过它介入）。docs 页第 37 行的说明：「代理运行脚本，你在自己的终端里按提示操作，你的回答以可解析的输出形式回传。」
129. 头部注释原文要点（第 2 至 16 行）：「Human-in-the-loop reproduction loop.」「Copy this file, edit the steps below, and run it.」「The agent runs the script; the user follows prompts in their terminal.」用法：`bash hitl-loop.template.sh`；两个辅助函数：`step "<instruction>"` 显示指令并等待回车，`capture VAR "<question>"` 显示问题并把回答读进 VAR；结尾把捕获的值按 KEY=VALUE 打印供代理解析；注释特别提醒：capture 会把值回显到终端供代理读取，所以只用 capture 收集观察结果，登录这类操作留给用户、用 step 承载。
130. 脚本骨架原样摘录（第 18 至 30 行）：
```bash
set -euo pipefail

step() {
  printf '\n>>> %s\n' "$1"
  read -r -p "    [Enter when done] " _
}

capture() {
  local var="$1" question="$2" answer
  printf '\n>>> %s\n' "$question"
  read -r -p "    > " answer
  printf -v "$var" '%s' "$answer"
}
```
131. 模板示例段原样摘录（第 32 至 44 行，注释标记了可编辑区 `# --- edit below ---` 与 `# --- edit above ---`）：
```bash
step "Open the app at http://localhost:3000 and sign in."

capture ERRORED "Click the 'Export' button. Did it throw an error? (y/n)"

capture ERROR_MSG "Paste the error message (or 'none'):"
```
结尾用 printf 输出 `ERRORED=` 与 `ERROR_MSG=` 两行。脚本注释和示例文本保持英文未翻译，是全批六个技能里唯一随附可执行脚本的文件（docs/engineering/diagnosing-bugs.md 第 75 行佐证「整套技能里唯一一个随附可执行 shell 脚本」）。

### 3.9 agents/openai.yaml 结构与六份文件差异

132. 代表文件 `skills/engineering/ask-matt/agents/openai.yaml` 全文原样：
```yaml
interface:
  display_name: "Ask Matt"
  short_description: "Find the right skill or workflow"
policy:
  allow_implicit_invocation: false
```
133. 字段含义（依据 `.agents/invocation.md` 第 10 行与 `CHANGELOG.md` 第 127 至 128、137 至 138 行，不是猜测）：这份文件「存放 Codex 的界面元数据」；`interface.display_name` 和 `interface.short_description` 供 Codex 的技能选择器使用；`policy.allow_implicit_invocation: false` 是 `disable-model-invocation: true` 在 Codex 侧的配对开关，Codex 会把该技能「从模型可见的技能列表里过滤掉」，模型无法隐式触发，但显式的 `$skill` 调用仍然有效；「两边要保持同步：一个技能在两个宿主环境里要么都是用户调用，要么都不是」（`.agents/invocation.md` 第 10 行原文）。模型调用的技能「`agents/openai.yaml` 里不写 `policy` 块」（同文件第 6 行）。
134. 本批其余五份的差异（六份全文均已读取）：grill-with-docs 与 ask-matt 结构相同（有 policy 块），display_name "Grill with Docs"，short_description "Grill a design and write its docs"；code-review、codebase-design、diagnosing-bugs、domain-modeling 四份只有 interface 块、无 policy 块，short_description 依次为 "Review a diff on standards and spec"、"Vocabulary for deep-module design"、"Diagnose hard bugs and regressions"、"Build and sharpen a domain model"。六份的 display_name 和 short_description 全部保持英文，中文仓库未翻译这两个值；policy 块的有无与各自 SKILL.md 的 disable-model-invocation 标记一一对应，无失配。
135. 一个历史事实（`CHANGELOG.md` 第 127 至 128 行）：曾有技能因误留 `policy.allow_implicit_invocation: false` 导致 Codex 把它从模型可见列表过滤掉、描述无法触发它，修复时删掉该块并同步更新过时的 display_name 和 short_description。这解释了两个开关必须与调用类型严格同步的原因。

### 3.10 技能间引用与配合关系（grep 全仓核实）

136. 引用 codebase-design 的技能（原文均为「用 Skill 工具调用 "codebase-design"」或词汇要求）：`skills/engineering/tdd/SKILL.md` 第 26 行（「当接口本身的形状存疑时（模块该多深、接缝该放在哪、接口该暴露什么），用 Skill 工具调用 "codebase-design" 拿词汇表。它是 module、interface、depth、seam、adapter、leverage、locality 这些词的共同出处，它是一份供查阅的参考，不是一场要跑的会话」）；`skills/engineering/improve-codebase-architecture/SKILL.md` 第 13 行（调用它拿架构词汇表和原则，「每条建议都必须原样使用这些词，不要漂移成 "component"、"service"、"API"、"boundary"」）、第 54 行（「领域词汇用 GLOSSARY.md 的，架构词汇用 `codebase-design` 技能的」）、第 71 行（探索接口方案时用它的 design-it-twice 并行子代理模式）；`skills/engineering/improve-codebase-architecture/HTML-REPORT.md` 第 42、108、123 行（报告用词必须直接取自 codebase-design 词汇表，「一个词不在 `codebase-design` 的词汇表里，就先从词汇表里找，别自己发明新词」）；`skills/in-progress/setup-ts-deep-modules/SKILL.md` 第 11 行；`skills/engineering/ask-matt/SKILL.md` 第 60、67 行（improve-codebase-architecture 是找候选的勘测，codebase-design 是设计选中候选的工作台）。
137. domain-modeling 被谁驱动：grill-with-docs（`skills/engineering/grill-with-docs/SKILL.md` 第 7 行）；triage（`skills/engineering/triage/SKILL.md` 第 76 行）；wayfinder（`skills/engineering/wayfinder/SKILL.md` 第 79、111、124 行）；improve-codebase-architecture（`skills/engineering/improve-codebase-architecture/SKILL.md` 第 64 行）。docs 总结（`docs/engineering/domain-modeling.md` 第 89 行原文）：「grill-with-docs 在盘问会话里驱动它，wayfinder 绘图时加载它，triage 用它让工单保持项目自己的用词，improve-codebase-architecture 在决定落定时调用它。」
138. domain-modeling 与 codebase-design 的平行关系：前者管领域用词，后者管模块形状（`docs/engineering/codebase-design.md` 第 88 行、`docs/engineering/domain-modeling.md` 第 89 行）；两者「通常要一起用，因为给一个深模块起好名字两样都需要」（codebase-design docs 第 88 行）。
139. setup-matt-pocock-skills 与 domain-modeling 的衔接：`skills/engineering/setup-matt-pocock-skills/domain.md` 第 11 行（GLOSSARY 文件不存在时默默继续，「`/domain-modeling` 技能（经由 `/grill-with-docs` 和 `/improve-codebase-architecture` 触达）会在术语或决策真正敲定时顺手创建它们」）、第 45 行（概念不在术语表里时记下来交给 `/domain-modeling`）。code-review 与 setup-matt-pocock-skills 的衔接：跟踪器文档由后者写出，code-review 找规格的第 1 步依赖它（`skills/engineering/code-review/SKILL.md` 第 13 行、`docs/engineering/code-review.md` 第 33 行）。
140. diagnosing-bugs 读取 domain-modeling 维护的文件：`skills/engineering/diagnosing-bugs/SKILL.md` 第 10 行要求读 `GLOSSARY.md` 和相关区域的 ADR，这是两个技能在文件层面的配合（diagnosing-bugs 只读，不写这两个文件）。
141. AGENTS.md 第 21 行规定 ask-matt 的同步义务：每当新增、重命名、移除用户可用技能或改变其流程位置时，都要重读并更新 ask-matt 的 SKILL.md，「一张漏掉新技能、或仍指向旧技能的路由地图就是在说假话」。这解释了 docs/engineering/ask-matt.md 第 53 行承认的滞后现象（「路由器靠手工维护，会落后于仓库。`/grilling` 上线很久之后，路由器才开始提它」）和第 77 行的改名清单（writing-great-skills 改名 writing-for-agents 未留别名；to-prd 改名 to-spec；pathfinder 改名 wayfinder；ubiquitous-language、design-an-interface、qa、request-refactor-plan 四个技能被退役并入吸收它们的技能）。

### 3.11 中文版两套译名并存（教程写作需要统一时注意）

142. 同一英文词在 `skills/` 与 `docs/` 两侧译名不同（均经原文核对）：agent 在 SKILL.md 侧译「智能体」（如 `skills/engineering/code-review/SKILL.md` 第 11 行「并行子智能体」），在 docs 侧译「代理」「子代理」（如 `docs/engineering/code-review.md` 第 3 行）；smart zone 在 `skills/engineering/ask-matt/SKILL.md` 第 40 行和 `PHASE-BOUNDARIES.md` 第 21 行译「聪明区」，在 `docs/engineering/ask-matt.md` 第 41 行译「高效区」；loop 在 `skills/engineering/diagnosing-bugs/SKILL.md` 译「回路」，在 `docs/engineering/diagnosing-bugs.md` 译「循环」；grilling 的动作在 `docs/engineering/grill-with-docs.md` 译「盘问」，仓库根 `README.md` 第 167 行译「拷问」。教程应各选一个并全篇统一。

---

## 第四部分：原始术语直白清单

以下每条给出：术语（源文件里的原样写法）、一句大白话解释、出处路径。

143. frontmatter（文件头部用 `---` 包围的 YAML 配置区）：SKILL.md 开头的配置块，装 name、description 和开关。出处：`.agents/invocation.md` 第 5 行（括号内解释为原文自带）。
144. `disable-model-invocation: true`：Claude Code 的 frontmatter 开关，设置后模型不能自动触发该技能，只有用户亲自输入才生效。出处：`skills/engineering/README.md` 第 7 行、`.agents/invocation.md` 第 5 行。
145. `agents/openai.yaml`：每个 SKILL.md 旁边给 OpenAI Codex 用的界面元数据文件。出处：`.agents/invocation.md` 第 10 行。
146. `policy.allow_implicit_invocation: false`：Codex 侧开关，把技能从模型可见列表里过滤掉，显式 `$skill` 调用仍有效；与 `disable-model-invocation: true` 配对，两边必须同步。出处：`CHANGELOG.md` 第 137 至 138 行、`.agents/invocation.md` 第 10 行。
147. harness（运行代理的工具环境）：承载并运行智能体的外部程序，例如 Claude Code、Codex。出处：`docs/engineering/code-review.md` 第 57 行括号注。
148. Skill 工具：技能内部用来调用另一个技能的工具；grill-with-docs 靠它调 grilling 和 domain-modeling。出处：`skills/engineering/grill-with-docs/SKILL.md` 第 7 行。
149. 子智能体（docs 侧写作「子代理」，subagent）：派出去在独立的全新上下文窗口里干一个收窄任务、拿回一份报告的智能体。出处：`skills/engineering/ask-matt/PHASE-BOUNDARIES.md` 第 14 行、`skills/engineering/code-review/SKILL.md` 第 11 行。
150. 聪明区（smart zone，docs 侧一处写作「高效区」）：模型仍能敏锐推理的上下文窗口范围，最先进模型约 150k token。出处：`skills/engineering/ask-matt/SKILL.md` 第 40 行（链接指向 aihero.dev 词典）。
151. 阶段（phase）：会话内的一块工作，例如盘问、实现、QA；心想「这块算完了」时结束。出处：`skills/engineering/ask-matt/PHASE-BOUNDARIES.md` 第 3 行。
152. 阶段边界（phase boundary）：两个阶段之间的空隙，处理上下文的决定唯一该做的位置。出处：同上第 5 行。
153. 第一手资料与第二手资料：会话发生时的原貌，与它的摘要；除 Continue 外每个选项都把前者换成后者（有损、少噪音、大腾挪空间）。出处：同上第 42 至 51 行。
154. AFK（离开键盘）：用户不在场、无人引导；阶段 3 里用户 AFK 时代理按自己的排序继续，决策树问题四用它判断任务能否送进子智能体。出处：`skills/engineering/diagnosing-bugs/SKILL.md` 第 98 行、`PHASE-BOUNDARIES.md` 第 36 行、`docs/engineering/ask-matt.md` 第 44 行括号注。
155. 流程（flow）：穿过多个技能的一条路径，区别于单个技能。出处：`skills/engineering/ask-matt/SKILL.md` 第 13 行、`docs/engineering/ask-matt.md` 第 27 行。
156. 入口（on-ramp）：会产生工作、然后汇入主流程的起始局面，共三个（triage、diagnosing-bugs、wayfinder）。出处：`skills/engineering/ask-matt/SKILL.md` 第 42 至 44 行、`docs/engineering/ask-matt.md` 第 30 行。
157. tracer bullet（tracer-bullet 工单）：先打通全链路的小任务。出处：`skills/engineering/README.md` 第 15 行括号注、`skills/engineering/ask-matt/SKILL.md` 第 25 行。
158. 阻塞边：工单上声明的「哪些其他工单必须先完成」的依赖关系；本地跟踪器里是文字声明，真实跟踪器上变成原生阻塞链接。出处：`skills/engineering/README.md` 第 15 行、`skills/engineering/ask-matt/SKILL.md` 第 25 至 26 行。
159. 任务图、就绪前沿、集成分支：implement-spec 把工单读成任务图，在阻塞者已全部完成的那批工单（前沿）上并行运行实现者子智能体，成果落到一条集成分支。出处：`skills/engineering/ask-matt/SKILL.md` 第 27 行。
160. 固定点（fixed point）：评审 diff 的锚点：提交 SHA、分支名、标签、`main`、`HEAD~5` 等。出处：`skills/engineering/code-review/SKILL.md` 第 19 行。
161. merge-base：git 两个引用的共同祖先；`git diff --merge-base <固定点>` 列出自共同祖先以来的全部变更，包含未提交内容。出处：`skills/engineering/code-review/SKILL.md` 第 3、21 行、`docs/engineering/code-review.md` 第 81 行。
162. Standards 轴与 Spec 轴：评审的两条轴，前者问「代码是否遵循本仓库成文的编码规范」，后者问「代码是否忠实实现了源头 issue/规格」；两轴刻意分开、不合并、不跨轴排序。出处：`skills/engineering/code-review/SKILL.md` 第 8 至 9、78 至 89 行。
163. 坏味道基线：固定取自 Fowler《重构》第 3 章的 12 种代码坏味道，仓库什么都没写也适用；仓库成文规范优先于基线；每条永远是带标签的启发式判断，不是硬性违规。出处：同上第 38 至 41 行。
164. 12 种坏味道及修法（`skills/engineering/code-review/SKILL.md` 第 45 至 56 行原文归纳）：Mysterious Name（名字说不清：名字没揭示用途；修法是改名，想不出诚实的名字说明设计浑浊）；Duplicated Code（重复代码：同样逻辑形状出现在多个 hunk 或文件；修法是提取共同形状两边调用）；Feature Envy（依恋情结：一个方法摸别的对象的数据比摸自己的多；修法是把方法移到它依恋的数据上）；Data Clumps（数据泥团：同几个字段或参数总是结伴出现；修法是捆成一个类型来传）；Primitive Obsession（基本类型偏执：用基本类型或字符串顶替值得有自己类型的领域概念；修法是给概念建小类型）；Repeated Switches（重复的 switch：同一类型的同一套 switch/if 级联反复出现；修法是换多态或共用映射）；Shotgun Surgery（霰弹式修改：一个逻辑变更迫使许多文件到处改；修法是把一起变的东西收进一个模块）；Divergent Change（发散式变化：一个模块因多个互不相关的原因被改；修法是拆开让每个模块只因一个原因而变）；Speculative Generality（夸夸其谈的通用性：为规格里没有的需求加的抽象、参数或钩子；修法是删掉内联回去等真实需求出现）；Message Chains（消息链：长长的 `a.b().c().d()` 导航；修法是把这串行走藏进第一个对象的一个方法后面）；Middle Man（中间人：基本只做转发的类或函数；修法是砍掉直接调用真正目标）；Refused Bequest（被拒绝的遗赠：子类无视或覆盖继承来的大部分东西；修法是放弃继承改用组合）。
165. 深模块（deep module）：小接口后面藏大量行为、放在干净接缝上、透过接口可测试的模块。出处：`skills/engineering/codebase-design/SKILL.md` 第 8、32 行。
166. Module（模块）：任何有接口和实现的东西，刻意不限大小（函数、类、包、跨层切片都算）；避免用 unit、component、service。出处：同上第 14 行。
167. Interface（接口）：调用方要正确使用模块必须知道的一切：类型签名，还包括不变量、顺序约束、错误模式、必需配置和性能特征；避免用 API、signature（太窄）。出处：同上第 16 行。
168. Implementation（实现）：模块内部的代码主体；与 Adapter 的区别是话题在接缝时用 adapter、其他时候用 implementation。出处：同上第 18 行。
169. Depth（深度）：接口处的杠杆，调用方或测试每学一单位接口能驱动的行为量；接口几乎和实现一样复杂就是浅。出处：同上第 20 行。
170. Seam（接缝）：Michael Feathers 的术语，不编辑某个位置就能改变该处行为的地方，即模块接口所在的位置；接缝放哪和接缝后面放什么是两个独立决定；避免用 boundary。出处：同上第 22 行。
171. Adapter（适配器）：在某个接缝上满足接口的具体东西；描述的是角色（占哪个位置）不是实质（里面装什么）。出处：同上第 24 行。
172. Leverage（杠杆）：深度给调用方的东西，每学一单位接口换到更多能力，一份实现在 N 个调用点和 M 个测试里回本。出处：同上第 26 行。
173. Locality（局部性）：深度给维护者的东西，变更、bug、知识和验证集中在一处，修一次处处修好。出处：同上第 28 行。
174. 内部接缝与外部接缝：内部接缝对实现私有、只被自己的测试使用；外部接缝在接口处；不要因测试在用内部接缝就把它暴露到接口上。出处：同上第 62 行、`DEEPENING.md` 第 30 行。
175. 删除测试：想象删掉这个模块，复杂度随之消失说明它只是过一遍手，复杂度在 N 个调用方重新出现说明它配得上存在。出处：`skills/engineering/codebase-design/SKILL.md` 第 63 行。
176. port（端口）：远端但自有依赖在接缝处定义的接口；生产实现 HTTP/gRPC/队列适配器，测试实现内存适配器。出处：`skills/engineering/codebase-design/DEEPENING.md` 第 17 至 21 行。
177. Ports & Adapters：处理跨网络边界自家服务的依赖类别名，逻辑集中在深模块、传输方式作为适配器注入。出处：同上第 17 行。
178. Design It Twice：Ousterhout 提出的方法，同一模块由并行子智能体各出一版根本不同的接口设计再比较；名字直译是「设计两遍」。出处：`skills/engineering/codebase-design/DESIGN-IT-TWICE.md` 第 3 行。
179. 测试替身（test double 的中文写法，源文件写「替身」与「假件」）：本地顶替真实依赖的东西，例如 PGLite 顶替 Postgres、内存文件系统顶替真实文件系统、内存假件顶替 Postgres 仓储。出处：`skills/engineering/codebase-design/DEEPENING.md` 第 13 至 15 行、`SKILL.md` 第 18 行。
180. bounded context（限界上下文）：DDD（领域驱动设计）里一块业务概念的边界，模型和用词在边界内自洽。出处：`skills/engineering/domain-modeling/SKILL.md` 第 12 行括号注、`docs/engineering/domain-modeling.md` 第 58 行括号注。
181. ubiquitous language（统一语言）：团队和代理共用的固定用词。出处：`docs/engineering/domain-modeling.md` 第 3 行括号注。
182. GLOSSARY.md：仓库根目录或各上下文目录的术语表文件，只装「一个东西是什么」的一两句定义和被否决同义词，完全不含实现细节，不当规格和草稿本用；延迟创建。出处：`skills/engineering/domain-modeling/SKILL.md` 第 64 至 68 行、`GLOSSARY-FORMAT.md` 全文。
183. GLOSSARY-MAP.md：多上下文仓库根目录的地图文件，列出各上下文位置、职责和上下文之间的事件与共享类型关系；它存在即表示仓库是多上下文的。出处：`skills/engineering/domain-modeling/SKILL.md` 第 24 行、`GLOSSARY-FORMAT.md` 第 37 至 53 行。
184. `_Avoid_` 列表：术语表词条下被否决的同义词清单，规则是「要有立场」，选出最好的一个叫法、其余全列进去。出处：`skills/engineering/domain-modeling/GLOSSARY-FORMAT.md` 第 27 行。
185. ADR（Architecture Decision Record，架构决定记录）：一到三句话记下背景、决定和理由的文件，放 `docs/adr/`，编号 `0001-slug.md` 递增；写入门槛是难以逆转、缺背景会让人费解、真实取舍三条全中；决定变了写新 ADR 删旧 ADR。出处：`skills/engineering/domain-modeling/ADR-FORMAT.md` 全文、`SKILL.md` 第 70 至 78 行。
186. Considered Options 与 Consequences：ADR 的两个可选小节，前者只记值得记住的被否备选，后者只点不明显的下游影响，多数 ADR 用不上。出处：`skills/engineering/domain-modeling/ADR-FORMAT.md` 第 17 至 22 行。
187. 反馈回路（feedback loop，docs 侧写作「反馈循环」）：能对这个 bug 变红、修好变绿的通过失败信号；紧密的标准是秒级、每次运行同样判定、断言确切症状、智能体可无人值守运行。出处：`skills/engineering/diagnosing-bugs/SKILL.md` 第 20、41 至 47、57 至 64 行。
188. HITL（Human-in-the-loop，人在回路，docs 括号注原文「每一步需要人确认或输入」）：必须由人操作的复现环节；本技能用 bash 脚本把人的介入结构化，人回答以 KEY=VALUE 形式回传给代理解析。出处：`docs/engineering/diagnosing-bugs.md` 第 37 行、`skills/engineering/diagnosing-bugs/scripts/hitl-loop.template.sh` 第 2 至 16 行。
189. 脱敏（源文件英文对应 Redact）：展示命令和输出之前把每个机密在原位替换成 `<REDACTED>`，凭据留在环境变量里不进展示内容。出处：`skills/engineering/diagnosing-bugs/SKILL.md` 第 12 至 17 行。
190. 正确的接缝：回归测试该写的位置，条件是测试能在调用点行使真实 bug 模式、且该模式确实在调用点发生；不存在时不写浅测试，缺失本身就是发现。出处：同上第 116 至 120 行。
191. 可证伪假设：写出预测的假设，格式是「If X is the cause, then changing Y will make the bug disappear / changing Z will make it worse.」；说不出预测就丢弃或磨锐。出处：同上第 92 至 96 行。
192. 插桩（instrumentation）：往代码里加探针（断点或定向日志）来区分假设；每条调试日志带唯一前缀标签如 `[DEBUG-a4f2]`，清理是一次 grep。出处：同上第 100 至 110 行。
193. 差分循环：同一输入分别跑旧版本和新版本（或两种配置），diff 两边输出来定位退化。出处：同上第 34 行。
194. HAR 文件、core dump：收集产物的两种例子，HAR 是浏览器导出的网络请求存档，core dump 是程序崩溃时的内存转储（docs 括号注原文「崩溃转储」）。出处：`skills/engineering/diagnosing-bugs/SKILL.md` 第 55 行、`docs/engineering/diagnosing-bugs.md` 第 72 行。
195. grilling（盘问原语）：围绕设计树按轮次不留情面连续追问的技能；前沿是前置条件已定下来的决策集合，一轮问完整个前沿、每题带编号和推荐答案，事实归智能体查、决定归用户拍板；grill-me 和 grill-with-docs 是它的两个有名字入口，triage、wayfinder、improve-codebase-architecture 也在内部跑它。出处：`skills/productivity/grilling/SKILL.md` 第 2 至 30 行、`skills/engineering/ask-matt/SKILL.md` 第 86 行。
196. 设计树、前沿、轮次：grilling 的组织方式：每个决策分叉出挂在它下面的后续决策构成树；前沿是现在就能问、不用靠猜的问题集合；每答完一轮树就重排、前沿外推。出处：`skills/productivity/grilling/SKILL.md` 第 6 至 8、26 行。
197. 有状态（stateful）：会话在磁盘上留下文件；grill-with-docs 边盘问边写 GLOSSARY.md 和 ADR，grill-me 无状态、本地什么都不存。出处：`docs/engineering/grill-with-docs.md` 第 5 行、`skills/engineering/ask-matt/SKILL.md` 第 19、85 行。
198. 第二手来源（用于路由器语境）：ask-matt 对其他技能行为的描述是第二手的，和 SKILL.md 不一致时以 SKILL.md 为准。出处：`docs/engineering/ask-matt.md` 第 91 行。
199. `disableBundledSkills`：Claude Code 配置文件 `~/.claude/settings.json` 里的键，设为 `true` 关掉内置技能，用于解决内置 `/code-review` 与本技能同名冲突并节省上下文。出处：`docs/engineering/code-review.md` 第 57 行。
200. `mattpocock-skills:` 前缀：以插件市场方式安装时加在每个技能名前的命名空间前缀。出处：同上第 54 行。
201. `$skill`：Codex 里显式调用技能的写法；对设了 `allow_implicit_invocation: false` 的技能仍然有效。出处：`CHANGELOG.md` 第 138 行。
202. effort（推理投入程度）：模型的推理投入档位，影响 grill-with-docs 依赖加载失败的发生频率。出处：`docs/engineering/grill-with-docs.md` 第 52 行括号注。
203. Snyk：安全扫描工具，把 diagnosing-bugs 标成高风险；docs 判定为误报，原因是随附 `.sh` 加运行指令加对外 HTTP 请求的组合触发静态扫描规则。出处：`docs/engineering/diagnosing-bugs.md` 第 74 至 75 行。
204. Ousterhout：《A Philosophy of Software Design》的作者，deep module 与 Design It Twice 两个概念的出处；他的「深度等于实现行数与接口行数之比」被本仓库明确否决，理由是奖励往实现里注水。出处：`skills/engineering/codebase-design/SKILL.md` 第 107 行、`DESIGN-IT-TWICE.md` 第 3 行。
205. Michael Feathers：seam（接缝）一词的出处，SKILL.md 在定义里直接署名。出处：`skills/engineering/codebase-design/SKILL.md` 第 22 行。
206. Fowler：坏味道基线的出处，《重构》第 3 章的 12 种代码坏味道。出处：`skills/engineering/code-review/SKILL.md` 第 38 行。
207. IIFE（立即执行函数）、monorepo（单仓多包）、dependency-cruiser：docs 讨论「TypeScript 里怎么强制深模块」时给出的三个执行机制选项涉及的词，括号注为 docs 原文自带。出处：`docs/engineering/codebase-design.md` 第 52 行。
208. `git bisect run`：git 的二分查找自动化入口，diagnosing-bugs 用它把「在状态 X 启动、检查、重复」自动化。出处：`skills/engineering/diagnosing-bugs/SKILL.md` 第 33 行。
209. stash（暂存收起）：把未提交改动临时收起的 git 操作；跑 code-review 前先收起无关改动。出处：`docs/engineering/code-review.md` 第 81 行括号注。
210. e2e：端到端测试，diagnosing-bugs 构建失败测试时可选的三种接缝之一（单元、集成、e2e）。出处：`skills/engineering/diagnosing-bugs/SKILL.md` 第 26 行。
211. Playwright / Puppeteer：两个无头浏览器脚本工具，用于驱动 UI 并对 DOM/console/network 做断言。出处：同上第 29 行。
212. RNG 固定种子：给随机数生成器设固定种子让回路变确定的手段之一。出处：同上第 45 行。
