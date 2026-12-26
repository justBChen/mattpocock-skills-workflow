# 事实笔记：skills_engineering_d（to-spec、to-tickets、triage、wayfinder、wizard 及配套文档）

本笔记所有相对路径均以中文版技能仓根目录为基准：
`/home/chenbing/git/mattpocock-skills-workflow/workspace/output/mattpocock-skills-zh`

本批覆盖的源文件：
- `skills/engineering/to-spec/SKILL.md`、`skills/engineering/to-spec/agents/openai.yaml`
- `skills/engineering/to-tickets/SKILL.md`、`skills/engineering/to-tickets/agents/openai.yaml`
- `skills/engineering/triage/SKILL.md`、`skills/engineering/triage/AGENT-BRIEF.md`、`skills/engineering/triage/OUT-OF-SCOPE.md`、`skills/engineering/triage/agents/openai.yaml`
- `skills/engineering/wayfinder/SKILL.md`、`skills/engineering/wayfinder/agents/openai.yaml`
- `skills/engineering/wizard/SKILL.md`、`skills/engineering/wizard/template.sh`、`skills/engineering/wizard/agents/openai.yaml`
- `docs/engineering/to-spec.md`、`docs/engineering/to-tickets.md`、`docs/engineering/triage.md`、`docs/engineering/wayfinder.md`、`docs/engineering/wizard.md`、`docs/engineering/resolving-merge-conflicts.md`
- `docs/agents/triage-labels.md`
- 交叉核对用：`skills/engineering/setup-matt-pocock-skills/triage-labels.md`、`skills/engineering/setup-matt-pocock-skills/SKILL.md`

---

## 第一部分：模块定位与入口

### 1.1 五个技能的 frontmatter 原文（SKILL.md 文件头部）

以下内容逐字摘自各 SKILL.md 的 frontmatter（frontmatter 指 Markdown 文件开头两条 `---` 之间的配置区）。

**to-spec**（源：`skills/engineering/to-spec/SKILL.md` 第 1 至 5 行）
```yaml
---
name: to-spec
description: "把当前对话整理成一份规格文档（spec）并发布到项目 issue 跟踪器：不做访谈，只综合你们已经讨论过的内容。"
disable-model-invocation: true
---
```

**to-tickets**（源：`skills/engineering/to-tickets/SKILL.md` 第 1 至 5 行）
```yaml
---
name: to-tickets
description: 把一份计划、规格文档或当前对话拆成一组 tracer-bullet 工单（每张都是窄而完整、贯穿所有层次的纵向切片），每张工单声明自己的阻塞边，并发布到已配置的跟踪器（本地模式下阻塞边以文字形式写在每张工单一个文件里，真实跟踪器上则用原生阻塞链接）。
disable-model-invocation: true
---
```

**triage**（源：`skills/engineering/triage/SKILL.md` 第 1 至 5 行）
```yaml
---
name: triage
description: 让 issue 和外部 PR 走一套由分诊角色组成的状态机：分类、核实、必要时连环追问，并写出可直接交给代理执行的 agent brief（任务说明）。
disable-model-invocation: true
---
```

**wayfinder**（源：`skills/engineering/wayfinder/SKILL.md` 第 1 至 5 行）
```yaml
---
name: wayfinder
description: 把超出单个代理会话所能承载的大块工作，规划成 issue 跟踪器上由决策工单组成的共享地图，然后逐个解决这些工单，直到通往目的地的路径清晰为止。
disable-model-invocation: true
---
```

**wizard**（源：`skills/engineering/wizard/SKILL.md` 第 1 至 4 行）
```yaml
---
name: wizard
description: 生成一个交互式 bash 向导脚本，带人一步步完成只有人才能做的操作。适用场景：开通基础设施、配置凭据或 CI 密钥、在不熟悉的第三方控制台里操作、执行一次性迁移或切换。代理自己能完成的步骤不要调用本技能。
---
```

### 1.2 disable-model-invocation 键的差别（重要事实）

- to-spec、to-tickets、triage、wayfinder 四个技能的 frontmatter 都带 `disable-model-invocation: true`。配套文档的说法是"你输入 `/to-spec` 来调用；代理不会主动使用它"（源：`docs/engineering/to-spec.md` 第 9 行）、"你输入 `/to-tickets` 来调用。代理不会主动使用它"（源：`docs/engineering/to-tickets.md` 第 9 行）、"你输入 `/triage`，然后用大白话说你想要什么。代理不会主动使用它"（源：`docs/engineering/triage.md` 第 11 行）、"你输入 `/wayfinder` 来调用；代理不会主动使用它"（源：`docs/engineering/wayfinder.md` 第 9 行）。
- wizard 的 frontmatter 没有 `disable-model-invocation` 键。`docs/engineering/wizard.md` 第 9 行写明："你可以输入 `/wizard`，代理也可以主动使用它。当它撞上一个必须由你完成的步骤（一个它铸不出来的密钥、一个它点不了的仪表盘）时，它给你建一个向导，而不是把说明写进聊天记录里滚走。"同文档"常见问题"一节（第 77 至 79 行）说明它以前是用户调用的，现在改成模型调用（模型调用指代理自己决定触发这个技能），改动修掉的失败是：构建中途撞上凭据墙的代理以前会把六条编号步骤倒进聊天里让人手工照做，现在它写一个向导。

### 1.3 agents/openai.yaml 的内容与差别

前四个技能的 `agents/openai.yaml` 结构完全一致，只有两处文字不同，均含 `policy.allow_implicit_invocation: false`（禁止隐式调用，与 frontmatter 的 `disable-model-invocation: true` 对应）：

- `skills/engineering/to-spec/agents/openai.yaml`：`display_name: "To Spec"`，`short_description: "Turn a conversation into a spec"`
- `skills/engineering/to-tickets/agents/openai.yaml`：`display_name: "To Tickets"`，`short_description: "Split a plan into tracer-bullet tickets"`
- `skills/engineering/triage/agents/openai.yaml`：`display_name: "Triage"`，`short_description: "Move issues through triage roles"`
- `skills/engineering/wayfinder/agents/openai.yaml`：`display_name: "Wayfinder"`，`short_description: "Map a large effort as decision tickets"`

wizard 的 `skills/engineering/wizard/agents/openai.yaml` 只有 interface 段，没有 policy 段：
```yaml
interface:
  display_name: "Wizard"
  short_description: "Generate an interactive setup wizard"
```
这与 wizard 可被模型调用的定位一致。注意：这五个 yaml 里的 display_name 和 short_description 保持英文原文，未翻译成中文。

### 1.4 docs/engineering 六篇文档的定位

`docs/engineering/` 下每篇文档是对应技能的讲解页，结构固定为："它的功能"、"什么时候用它"（含一张"你处在什么位置、该跑什么"的决策表）、"前置条件"、若干机制小节、"常见问题"（收录真实用户报告过的缺陷和上游 issue 编号）、"正常工作的表现"（一份可核对的行为清单）、"它在体系中的位置"（说明上下游技能）。六篇分别是：

1. `docs/engineering/to-spec.md`
2. `docs/engineering/to-tickets.md`
3. `docs/engineering/triage.md`
4. `docs/engineering/wayfinder.md`
5. `docs/engineering/wizard.md`
6. `docs/engineering/resolving-merge-conflicts.md`

### 1.5 resolving-merge-conflicts 没有对应技能目录（事实核查结论）

- 用 Glob 遍历 `skills/engineering/**` 的全部结果中不存在 `resolving-merge-conflicts` 目录，本批五个技能目录之外也没有任何以它命名的文件。
- `docs/engineering/resolving-merge-conflicts.md` 第 1 行就是归档声明，原文："> **已归档。** 这个技能在 v1.3.0 里从插件中移除，不再维护。没有任何东西替代它：代理在没有专门技能的情况下处理合并或变基冲突。本页保留作参考。"
- 它的定位：纯历史参考文档。正文仍完整描述了该技能当年的机制：处理进行中的 git 合并或变基，逐个代码块解决冲突，把两边各自追溯到第一手来源（提交信息、PR、原始 issue），在两个意图之间做选择而不是在两段文本之间做选择，解决后运行仓库自己的自动化检查，最后用一次提交完成整个操作，从不使用 `--abort`（源：`docs/engineering/resolving-merge-conflicts.md` 第 5 至 7 行、第 39 至 41 行）。
- 教程编写结论：这个条目只能作为"已移除技能"的事实来讲，不能给出 `/resolving-merge-conflicts` 的可安装用法。

### 1.6 docs/agents/triage-labels.md 与 setup-matt-pocock-skills/triage-labels.md 的关系（事实核查结论）

两者是"种子模板"与"生成实例"的关系：

- `skills/engineering/setup-matt-pocock-skills/triage-labels.md` 是 setup 技能自带的种子模板，标题为 "# Triage 标签"，末行是操作指示："把\"本跟踪器中的标签\"一列改成你们实际使用的词汇。"
- `skills/engineering/setup-matt-pocock-skills/SKILL.md` 第 110 至 116 行写明生成机制："然后以本技能文件夹里的种子模板为起点写入各文档文件"，列表中包括 "[triage-labels.md](./triage-labels.md)：标签映射（仅当 `triage` 已安装）"。同文件第 106 行："只有 `triage` 装了、B 部分跑过，才写入 `### Triage labels` 子块和 `docs/agents/triage-labels.md`。没装时两者都省略。"第 70 行还说明写入前会给用户看草稿："docs/agents/issue-tracker.md、docs/agents/domain.md、docs/agents/triage-labels.md 的内容（最后一个只在 triage 装了的时候有）"。
- `docs/agents/triage-labels.md` 就是本仓库（中文版技能仓自己）跑过 setup 之后生成的实例文件，标题为 "# 分诊标签"。它与模板的差异：末尾多了一段模板里没有的定制内容（第 15 行）："给 issue 选状态之前，先对照 [`SCOPE.md`](../../SCOPE.md) 评判每个 issue。被拒绝的 issue 以 \"not planned\" 状态关闭。"仓库根目录确实存在 `SCOPE.md`（Glob 验证）。
- 补充事实：本仓库 `docs/agents/` 目录下只有 `triage-labels.md` 一个文件，没有 `issue-tracker.md` 和 `domain.md`（Glob 验证）。
- 两份文件的映射表内容一致，都是五个标准角色名对五个相同字符串：`needs-triage`、`needs-info`、`ready-for-agent`、`ready-for-human`、`wontfix`。也就是说本仓库跟踪器直接采用标准名，没有改名。

### 1.7 共同前置条件

- to-spec、to-tickets、triage、wayfinder 四个技能的 SKILL.md 里都写了同一句话的变体："issue 跟踪器和分诊标签词表应当已经提供给你。如果没有，告诉用户运行 `/setup-matt-pocock-skills`。"（源：`skills/engineering/to-spec/SKILL.md` 第 9 行、`skills/engineering/to-tickets/SKILL.md` 第 11 行、`skills/engineering/triage/SKILL.md` 第 43 行、`skills/engineering/wayfinder/SKILL.md` 第 25 行）
- wayfinder 多一句："如果没有提供任何跟踪器，默认使用 local-markdown 跟踪器。"（源：`skills/engineering/wayfinder/SKILL.md` 第 25 行）
- wizard 无任何前置条件。"生成向导不需要任何前置条件。它写出的向导在 bash 上运行，某个环节要设置 GitHub 秘密值或变量时用 `gh`。`gh` 缺失或未认证时，运行不会失败。"（源：`docs/engineering/wizard.md` 第 24 行）
- 跟踪器两种形态在多篇文档中反复出现：GitHub 或 Linear 这样的真实跟踪器，或者 `.scratch/` 下的本地 markdown 文件（源：`docs/engineering/to-spec.md` 第 22 行、`docs/engineering/to-tickets.md` 第 23 行）。

---

## 第二部分：具体用法

### 2.1 调用命令一览

| 技能 | 调用方式 | 可带参数 | 源 |
| --- | --- | --- | --- |
| to-spec | 用户输入 `/to-spec` | `/to-spec #<map_issue>`（wayfinder 地图清空后，喂主地图 issue） | `docs/engineering/to-spec.md` 第 9、18、48 行 |
| to-tickets | 用户输入 `/to-tickets` | `/to-tickets #<spec_issue>`（传规格 issue 编号或 URL，技能会获取它并通读正文和全部评论） | `docs/engineering/to-tickets.md` 第 13 行、`skills/engineering/to-tickets/SKILL.md` 第 17 行 |
| triage | 用户输入 `/triage` 加自然语言 | 无固定参数，例子里直接写 issue 编号如 `#42` | `docs/engineering/triage.md` 第 11 行、`skills/engineering/triage/SKILL.md` 第 49 至 54 行 |
| wayfinder | 用户输入 `/wayfinder` | 沿地图推进模式带地图 URL 或编号；工单可选 | `skills/engineering/wayfinder/SKILL.md` 第 120 行 |
| wizard | Claude Code 里 `/wizard`，Codex 里 `$wizard`，或直接描述卡住的配置；代理也会主动触发 | 无 | `docs/engineering/wizard.md` 第 9、75 行 |

### 2.2 triage 的调用示例话术（原文）

源：`skills/engineering/triage/SKILL.md` 第 49 至 54 行：
- "给我看看有什么需要我关注的"
- "我们看看 #42"（issue 或 PR）
- "把 #42 移到 ready-for-agent"
- "有哪些是可以让代理领取的？"

### 2.3 to-spec 文档里的选用决策表（源：`docs/engineering/to-spec.md` 第 13 至 18 行）

| 你处在什么位置 | 该跑什么 |
| --- | --- |
| 你什么都还没决定 | 先 grill-with-docs |
| 已决定，工作量装得进一个上下文窗口 | implement：跳过规格 |
| 已决定，工作要跨多个会话 | `/to-spec`，然后 to-tickets |
| 一张 wayfinder 地图已经清空 | `/to-spec #<map_issue>` |

### 2.4 to-tickets 文档里的选用决策表（源：`docs/engineering/to-tickets.md` 第 11 至 17 行）

| 你处在什么位置 | 该跑什么 |
| --- | --- |
| 你有一个规格 issue，构建要跨多个会话 | `/to-tickets`，或者 `/to-tickets #<spec_issue>` |
| 计划只在对话里，从没写下来 | `/to-tickets` 直接读对话串，不需要规格 |
| 整个改动装得进一个上下文窗口 | implement，跳过工单 |
| 什么都还没决定 | grill-with-docs，然后 to-spec |
| 一张 wayfinder 地图已经清空 | 先 to-spec 收拢地图，然后 `/to-tickets` |

同文档第 19 行明确禁令："`to-tickets` 产出的工单天生就是代理可接的状态。别再对它们跑 triage。triage 是给从别人那里进来的工作用的。"

### 2.5 wayfinder 文档里的选用决策表（源：`docs/engineering/wayfinder.md` 第 13 至 19 行）

| 你面前有什么 | 该跑什么 |
| --- | --- |
| 一个范围清楚、一次就能定下来的功能 | grill-me；有代码库就用 grill-with-docs |
| 一个全新项目，或者一场跨很多会话的构建，路线还不清楚 | `/wayfinder` |
| 一个决定已经做完的对话串 | to-spec：直接跳过地图 |
| 一张已清空的 wayfinder 地图 | to-spec，然后 to-tickets 和 implement |
| 一个已经长得太大的现有会话 | 说"交接给 `/wayfinder`"（handoff 既能往地图外交接，也能往地图里交接） |

触发分界线（源：`docs/engineering/wayfinder.md` 第 11 行）："工作量必须大到一个代理会话装不下，而且通往目的地的路线必须不清楚。分界是会话数：单会话规划用 `/grill-with-docs`，多会话规划用 `/wayfinder`。"

### 2.6 wizard 的适用场景表（源：`docs/engineering/wizard.md` 第 13 至 18 行）

| 情况 | 向导做什么 |
| --- | --- |
| 一个新开发者要配好六个服务应用才能启动 | 按顺序打开每个仪表盘，接住密钥，写进 `.env` 和 CI |
| 一次一次性迁移需要按特定顺序拨开关 | 把不可逆的步骤排在确认门之后 |
| 一个项目要从状态 A 挪到状态 B，仅此一次 | 走完整个过渡，报告它做不了的部分 |
| 你正要把那些步骤写进 README | 改为写一个可执行版本，某一步过时的时候它会明着失败 |

同文档第 20 行的反例："不要用它来决定构建什么；那件事的工具是 grill-with-docs 和 to-spec。"SKILL.md 的 description 也写明："代理自己能完成的步骤不要调用本技能。"（源：`skills/engineering/wizard/SKILL.md` 第 3 行）

### 2.7 可直接抄进教程的命令与路径

以下命令全部原样摘自源文件：

- 本地工单文件路径格式：`.scratch/<feature-slug>/issues/<NN>-<slug>.md`，按依赖顺序（阻塞者在前）从 `01` 开始编号（源：`skills/engineering/to-tickets/SKILL.md` 第 62 行）。`docs/engineering/to-tickets.md` 第 71 行补充："`NN` 前缀是一个真正的工单 ID，所以 `/implement 03` 可以用，不用重打一长串标题。"
- GitHub 上创建子 issue：`gh issue create --parent <n>`，需要 `gh` 2.94 以上（源：`docs/engineering/to-tickets.md` 第 65 行）。
- GitHub 上创建原生阻塞关系：`gh issue create --blocked-by 12,15`（源：`docs/engineering/to-tickets.md` 第 68 行）。
- 查询待分诊 issue：`gh issue list --label needs-triage`（源：`skills/engineering/triage/AGENT-BRIEF.md` 第 32 行，作为验收标准示例出现）。
- 手工建标签：`gh label create` 或跟踪器界面（源：`docs/engineering/triage.md` 第 78 行，针对已知缺陷 #616：setup 只写 `docs/agents/triage-labels.md` 词汇表，不在跟踪器里创建标签）。
- wizard 校验命令：`bash -n <script>`；有 `shellcheck` 就跑一遍；`chmod +x <script>`（源：`skills/engineering/wizard/SKILL.md` 第 41 至 42 行）。
- wizard 脚本内部用到的 gh 命令：`gh secret set "$name"`、`gh variable set "$name" --body "$value"`、`gh auth status`（源：`skills/engineering/wizard/template.sh` 第 169 至 190 行）。

### 2.8 triage 发布的每条评论的强制开头（原文，不翻译）

源：`skills/engineering/triage/SKILL.md` 第 13 至 17 行："分诊期间发布到 issue 跟踪器上的每条评论或 issue，必须以这条免责声明开头："
```
> *This was generated by AI during triage.*
```

### 2.9 needs-info 分诊记录模板（原文，模板本身保持英文）

源：`skills/engineering/triage/SKILL.md` 第 92 至 108 行：
```markdown
## Triage Notes

**What we've established so far:**

- point 1
- point 2

**What we still need from you (@reporter):**

- question 1
- question 2
```
附加要求（第 108 行）："把追问期间已解决的全部内容记到 \"What we've established so far\"（目前已确认的内容）下面，避免工作成果丢失。问题必须具体、可行动，不许写\"请提供更多信息\"。"

### 2.10 wizard 的 template.sh 示例阶段（原文摘录，可直接进教程当示例）

源：`skills/engineering/wizard/template.sh` 第 213 至 233 行：
```bash
run_wizard() {

TOTAL_STAGES=1

banner "Stripe setup"

# ── Example stage: replace with your real steps ───────────────────────────
stage "Stripe: API keys"
say "We'll grab your Stripe test keys and store them for local dev + CI."
open_url "https://dashboard.stripe.com/test/apikeys"
step "On the API keys page, copy the Publishable key (starts pk_test_)."
ask STRIPE_PUBLISHABLE_KEY "Paste the publishable key:"
step "Click 'Reveal test key' on the Secret key row, then copy it."
ask_secret STRIPE_SECRET_KEY "Paste the secret key:"
write_env STRIPE_PUBLISHABLE_KEY "$STRIPE_PUBLISHABLE_KEY"
write_env STRIPE_SECRET_KEY "$STRIPE_SECRET_KEY"
set_secret STRIPE_SECRET_KEY "$STRIPE_SECRET_KEY"   # CI needs this one
# ──────────────────────────────────────────────────────────────────────────

finish
}

run_wizard "$@"; exit
```
这个示例演示了一个完整阶段的固定顺序：`stage` 报幕，`say` 说明，`open_url` 打开页面，`step` 指导点击和复制，`ask` 或 `ask_secret` 采集值，`write_env` 写入 `.env`，`set_secret` 写入 GitHub Actions 秘密值，最后 `finish` 输出总结。

### 2.11 各技能的产出物形态（教程示例输出可用）

- to-spec 产出：发布到 issue 跟踪器的一份规格文档 issue，带 `ready-for-agent` 标签，规格正文按模板含七节（见 3.1）。
- to-tickets 产出：本地模式为 `.scratch/<feature-slug>/issues/` 下每工单一个 markdown 文件；真实跟踪器模式为每工单一个 issue（GitHub 上是源头 issue 的子 issue），带 `ready-for-agent` 标签（源：`skills/engineering/to-tickets/SKILL.md` 第 58 至 67 行）。
- triage 产出：类别标签加状态标签、`ready-for-agent` 时的 agent brief 评论、`needs-info` 时的分诊记录评论、`wontfix`（拒绝的 enhancement）时的 `.out-of-scope/<concept>.md` 文件（源：`skills/engineering/triage/SKILL.md` 第 78 至 86 行）。
- wayfinder 产出：一个带 `wayfinder:map` 标签的地图 issue，其子 issue 是决策工单，每张带 `wayfinder:<type>` 标签；每张工单解决时留一条解决评论然后关闭（源：`skills/engineering/wayfinder/SKILL.md` 第 21、65、125 行）。
- wizard 产出：一个 bash 脚本文件。默认用完即弃："为一次运行而构建，存到临时目录或 `scripts/` 路径，活干完就删。只有当用户想要一条可重复执行、应留在仓库里的安装配置路径时，才提交它。"（源：`skills/engineering/wizard/SKILL.md` 第 12 行）

---

## 第三部分：内部机制

### 3.1 to-spec：流程与规格模板

源：`skills/engineering/to-spec/SKILL.md`。

流程三步（第 11 至 19 行）：
1. 如果还没探索过仓库，先探索仓库。整份规格文档使用项目领域词表（domain glossary）里的词汇，遵守所改动区域的 ADR（Architecture Decision Record，架构决策记录）。
2. 勾勒打算在哪些接缝（seam，代码里可以插入测试的边界位置）上测试这个功能。规则：优先复用已有接缝，少建新接缝；用尽可能高层的接缝；确实需要新接缝时放在能放到的最高层；整个代码库的接缝越少越好，理想数量是一个。这一步要向用户确认接缝符合预期。
3. 按模板写规格文档，发布到项目 issue 跟踪器，打上 `ready-for-agent` 分诊标签，无需再走额外分诊。

规格模板 `<spec-template>` 的七节（第 21 至 75 行）：问题陈述、解决方案、用户故事（很长的带编号列表，每条格式为"作为<某类角色>，我想要<某个功能>，以便<获得某种好处>"，模板内附一个手机银行客户看余额的示例）、实现决策（可含模块、接口、技术澄清、架构决策、schema 变更、API 契约、具体交互；不要写具体文件路径或代码片段，例外是原型产出的、比文字更精确固化决策的代码片段可以内联并注明来自原型）、测试决策（什么是好测试：只测外部行为不测实现细节；哪些模块被测；测试先例）、范围之外、补充说明。

核心纪律（第 7 行）："不要向用户做访谈；只综合你已经掌握的信息。"文档版补充（`docs/engineering/to-spec.md` 第 28 行）："规格不验证也不决定任何东西。它用你项目自己的词汇记录你决定过的东西，让一个全新会话能接手工作而不用你再解释一遍。规格里写了一句你从没说过的话，那就是缺陷。"

接缝的下游影响（源：`docs/engineering/to-spec.md` 第 34 行）：tdd 技能只在事先商定的接缝上工作；code-review 拿差异对照规格评审，没人商定过的接缝会以评审发现的形式冒出来。

文档版记录的已知问题（`docs/engineering/to-spec.md` 第 41 至 42 行）：规格被打上 `ready-for-agent` 的本意是"不需要再分诊"，但轮询该标签的 AFK 代理（AFK 指无人盯着、自主运行的代理）会把整份规格当成一次运行要构建的东西，而不是领取工单切片。规避办法：在无人值守代理的提示词里明确排除父级规格，或者在 `/to-tickets` 跑完之后把标签摘掉。这是该技能被报告最多的问题。

历史沿革（源：`docs/engineering/to-spec.md` 第 38 至 39 行）：本技能原名 `/to-prd`，v1.1 改名，旧标识不再有效。

### 3.2 to-tickets：流程、纵向切片规则、阻塞边

源：`skills/engineering/to-tickets/SKILL.md`。

流程五步：
1. **收集上下文**（第 15 至 17 行）：基于对话上下文里已有内容。用户以参数传入引用（规格文档路径、issue 编号或 URL）时，获取它并通读正文和全部评论。
2. **探索代码库（可选）**（第 19 至 23 行）：工单标题和描述使用领域词表词汇，遵守 ADR。留意预重构（prefactor，先整理现有代码让后面的实现更简单）机会，原文说法："先让改动变得容易，再做那个容易的改动。"
3. **起草纵向切片**（第 25 至 40 行）：把工作拆成 tracer-bullet 工单。`<vertical-slice-rules>` 四条规则原文要点：每个切片切出窄但完整的路径，贯穿所有层次（schema、API、UI、测试），是纵向切片不是只覆盖某一层的横向切片；完成的切片可独立演示或独立验证；每个切片体量要能装进一个全新的上下文窗口；任何预重构都应当最先做。每张工单标出阻塞边（blocking edges）：必须先完成它才能开工的其他工单；没有阻塞者的工单可立即开工。
4. **向用户核对**（第 42 至 56 行）：以编号列表呈现拆分，每张工单展示标题、被谁阻塞、交付什么（这张工单让哪条端到端行为跑通）。向用户确认粒度、阻塞边正确性、有无该合并或继续拆分的工单。反复迭代直到用户认可。
5. **发布到已配置的跟踪器**（第 58 至 67 行）：本地文件模式下在 `.scratch/<feature-slug>/issues/<NN>-<slug>.md` 每工单一个文件，使用 `<local-ticket-template>`（含"要构建什么"、"被谁阻塞"、"状态：ready-for-agent"、复选框式验收标准），一个文件只放一张工单。真实跟踪器模式下按依赖顺序每工单发一个 issue，平台有原生阻塞关系就用原生的，源头是已有 issue 时把每张工单作为它的子 issue，除非另有指示打上 `ready-for-agent` 标签。不要关闭或修改任何父 issue。发布顺序按前沿（frontier）推进：所有阻塞者都已完成的工单都算前沿；纯线性链就是从上往下做。

大范围重构例外（第 40 行，机制完整）：大范围重构（wide refactor）指一次机械性改动（重命名一个列、改一个共享符号的类型），影响范围（blast radius）覆盖整个代码库，一次编辑同时打破成千上万个调用点，任何纵向切片都无法在绿色（测试全部通过）状态下落地。处理办法按 expand-contract（先扩展再收缩）排序：第一步扩展，在旧形式旁边加上新形式，什么都不破坏；第二步分批迁移调用点，每批体量按影响范围定（按包、按目录），每批是独立工单、被扩展那一步阻塞，因为旧形式还在，每批之间 CI（持续集成）都能保持绿色；最后一步收缩，没有任何调用方剩下时删除旧形式，这个工单被所有迁移批次阻塞。如果连单批都无法独立保持绿色，让这些批次共用一个集成分支，全部批次共同阻塞最后一张"集成并验证"工单，绿色只在那里承诺。

写作纪律（第 105 行）：无论哪种形态都避免写具体文件路径或代码片段，例外同样是原型产出的决策密集型代码片段。

文档版补充的实操事实（`docs/engineering/to-tickets.md`）：
- 第 29 行：横向切片失败案例，一个团队跑过一叠按层切的 26 张工单，每关一张平均花约二十次代理运行，其中约四分之三是返工。
- 第 31 行：发布前有两件事发生，先找预重构排在最前，然后把拆分作为编号清单考问用户，用户点头之前没有任何东西到达跟踪器。
- 第 59 行：过度拆分是被报告最多的问题（一个三行改动产出十二张工单），修的地方是考问环节；整个改动装得进一个上下文窗口时根本不需要本技能。
- 第 62 行：检查横向切片的单问法："这张做完我能演示什么？"答不上来的工单就是横向切片。
- 第 65、68 行：两个已修复的上游缺陷，#554（工单没被创建成子 issue，修复后 GitHub 跟踪器模板给出 `gh issue create --parent <n>` 命令）和 #513（"Blocked by"被写进正文而不是原生阻塞链接，GitHub 实际有 `gh issue create --blocked-by 12,15`）。
- 第 74 行：大规格截断问题，办法是别在 `/to-spec` 和 `/to-tickets` 之间清空或压缩上下文，在同一个上下文窗口里连着跑。
- 第 77 行：验收标准可能"在任何工作开始之前就通过"，手工检查法是对每条标准说出能证明它为假的观察结果，并确认它在实现者起步的提交上是失败的。
- 第 80 行：技能到产物为止，没有自动派发模式；派发是手工的，数出没有未完成阻塞项的工单有几张就开几个代理会话，每张工单给全新上下文；implement 跑完时不能可靠地关闭或勾选工单，工单状态由用户自己更新。
- 第 99 行：另一条下游路是 implement-spec，它把同样的阻塞边读成一张任务图，在一条集成分支上并行构建每张就绪的工单。

### 3.3 triage：状态机、五步流程、两个附属文件

源：`skills/engineering/triage/SKILL.md`。

**角色词表**（第 26 至 43 行）：
- 两个类别角色：`bug`（有东西坏了）、`enhancement`（新功能或改进）。
- 五个状态角色：`needs-triage`（等待维护者评估）、`needs-info`（等待报告人补充信息）、`ready-for-agent`（规格已完整，可交给 AFK 代理）、`ready-for-human`（需要人来实施）、`wontfix`（不会处理）。
- 每个完成分诊的 issue 恰好带一个类别角色和一个状态角色；状态角色互相冲突时先标记出来问维护者。
- 这些是规范角色名，issue 跟踪器里实际使用的标签字符串可能不同，映射关系由 setup 提供（这就是 `docs/agents/triage-labels.md` 的作用）。
- 状态流转（第 45 行）：无标签的 issue 通常先进入 `needs-triage`；从那里再流向 `needs-info`、`ready-for-agent`、`ready-for-human` 或 `wontfix`；报告人回复后 `needs-info` 回到 `needs-triage`；维护者随时可以覆盖。

**PR 处理**（第 11、39、64 行）：如果本仓库把外部 pull request 也当作请求入口（见 issue 跟踪器配置），PR 按"附带了代码的 issue"走同一套状态机；对 PR，`ready-for-agent` 表示已附上 brief、代理应当对 diff（代码差异）做下一步，`ready-for-human` 表示可以由人来合并。发现环节只列出外部 PR 并给每行标注 `[PR]` 或 `[issue]`，协作者进行中的 PR 不算分诊工作；这个过滤只用于发现环节，被点名的 PR 无论作者是谁都照常分诊。`docs/engineering/triage.md` 第 25 行补充：外部 PR 开关默认关着，setup 现在也不再问它，要启用需在 `docs/agents/issue-tracker.md` 里打开。

**展示需要关注的内容**（第 56 至 66 行）：查询 issue 跟踪器，按最旧优先展示三个分组：无标签（从未分诊过）、`needs-triage`（评估进行中）、`needs-info` 且报告人在上次分诊记录之后有新动作（需要重新评估）。展示数量，每项配一行摘要，让维护者来挑。

**分诊单个 issue 或 PR 的五步**（第 68 至 86 行）：
1. 收集上下文：通读整个 issue 或 PR（正文、评论、标签、作者、日期；PR 还要读 diff），解析之前的分诊记录避免重问已解决的问题，用领域词表探索代码库并遵守 ADR。对代码库跑两项检查：(a) 重复实现，按领域概念（不只是请求的措辞）搜索所请求的行为是否已有实现，并报告查过哪些地方，找到了就是"已实现"型的 `wontfix`；(b) 先前拒绝，读取 `.out-of-scope/*.md`，把与本请求相近的记录亮出来。
2. 给出建议：告诉维护者类别与状态建议和理由，外加一段相关代码库简述（包括是否已实现），然后等待指示。
3. 核实说法：连环追问之前先检查说法是否站得住。对 bug 按报告人的步骤复现；对 PR 检出代码、运行相关测试或命令确认 diff 做到了它声称的事。报告三种结果之一：已确认（附代码路径）、复现失败、细节不足（强烈的 `needs-info` 信号）。
4. 连环追问（如有需要）：调用 Skill 工具两次，分别传入 "grilling" 和 "domain-modeling"，一轮问题接一轮问题地追问成型；期间打磨领域术语，随决策敲定同步更新 `GLOSSARY.md` 和 ADR。
5. 落实结果：`ready-for-agent` 发 agent brief 评论（按 AGENT-BRIEF.md）；`ready-for-human` 结构相同但注明为什么不能委派（需要人为判断、外部访问权限、设计决策、手工测试）；`needs-info` 发分诊记录（模板见 2.9）；`wontfix` 关闭 issue，评论内容取决于原因，分三种（见下）；`needs-triage` 打上该角色，可选发部分进展评论。

**wontfix 的三种原因与不同处理**（第 82 至 85 行）：
- 已实现：指出功能在哪里，不要写 `.out-of-scope/`（那个知识库只收被拒绝的请求，不收已建成的功能）。
- 拒绝（bug）：礼貌地给出解释，然后关闭。
- 拒绝（enhancement）：写入 `.out-of-scope/`，在评论里链接过去，然后关闭。

**快速改状态**（第 88 至 90 行）：维护者说"把 #42 移到 ready-for-agent"时，相信他们，直接应用该角色；先确认将要做什么（改角色、发评论、关闭）再执行；跳过连环追问；如果在没有连环追问的情况下移到 `ready-for-agent`，问一声是否需要写 agent brief。

**恢复之前的会话**（第 110 至 112 行）：issue 或 PR 上已有之前的分诊记录时先读它们，检查报告人是否已回答未决问题，继续之前给出更新后的全貌，不重问已解决的问题。

**只用于外部进来的工作**（源：`docs/engineering/triage.md` 第 5 行）："它只用于不是你创建的 issue。也就是原始的缺陷报告、进来的功能请求，或者不打招呼就出现的外部拉取请求。"第 72 行："triage 是从外部进来的工作的入口。规格流程是你自己发起的工作的车道。两条车道在 ready-for-agent 汇合，不在更早的地方。"

#### 3.3.1 附属文件 AGENT-BRIEF.md 的作用与引用环节

源：`skills/engineering/triage/AGENT-BRIEF.md`。

- 作用：定义 agent brief（代理任务说明）的写法。第 3 行："agent brief 是 issue 或 PR 进入 `ready-for-agent` 状态时，发布在 GitHub issue 或 PR 上的一条结构化评论。它是 AFK 代理执行工作时依据的权威规格。原始正文和讨论只是上下文：agent brief 才是契约。"
- 引用环节：SKILL.md 第 21 行的"参考文档"一节列出它；第 79 行落实结果 `ready-for-agent` 分支要求按它发评论。
- 覆盖两种对象（第 5 行）：对 issue 是从零构建这项改动；对 PR 是对现有 diff 还剩什么要做（完成它、补齐缺口、处理评审意见）。
- 四条原则：耐久性优先于精确性（issue 可能在 `ready-for-agent` 停留几周，代码库会变；要描述接口、类型和行为契约，要点名具体类型、函数签名或配置形状；不要引用文件路径、行号，不要假设当前实现结构不变）；写行为不写操作步骤（描述系统应该做什么，不描述怎么实现，附好与坏的对照例子）；完整的验收标准（每条具体、可测试、可独立验证）；明确的范围边界（写明什么在范围之外，防止代理过度加工）。
- 模板（第 41 至 68 行，英文原文）字段：`## Agent Brief` 标题，`**Category:**`（bug 或 enhancement），`**Summary:**`，`**Current behavior:**`，`**Desired behavior:**`，`**Key interfaces:**`，`**Acceptance criteria:**`（复选框列表），`**Out of scope:**`。
- 文件内含四个完整示例：好的 bug brief（技能描述在 1024 字符处截断断在词中间）、好的 enhancement brief（给 `.out-of-scope/` 加目录支持）、好的 PR brief（完成贡献者的 `--json` 输出标志）、坏的 brief（引用文件路径和行号、无验收标准、无范围边界），坏示例后逐条列出它坏在哪（第 201 至 207 行）。

#### 3.3.2 附属文件 OUT-OF-SCOPE.md 的作用与引用环节

源：`skills/engineering/triage/OUT-OF-SCOPE.md`。

- 作用：定义 `.out-of-scope/` 知识库的运作方式。两个用途（第 5 至 6 行）：组织记忆（记下某个功能为什么被拒绝，issue 关闭后理由不丢失）；去重（新 issue 与之前某次拒绝相符时直接亮出先前的决定，不必重新争论）。
- 引用环节：SKILL.md 第 22 行"参考文档"列出它；第 70 行收集上下文步骤要求读取 `.out-of-scope/*.md`；第 85 行 wontfix（拒绝的 enhancement）分支要求按它写入。
- 目录结构（第 10 至 17 行）：仓库根的 `.out-of-scope/` 目录，每个概念一个文件（示例：`dark-mode.md`、`plugin-system.md`、`graphql-api.md`），不是每个 issue 一个文件；多个请求同一件事的 issue 归入同一个文件。
- 文件格式（第 21 至 54 行）：按短设计文档的写法，用段落、代码示例和例子讲清理由；文件内示例含 `# Dark Mode` 标题、`## Why this is out of scope` 一节（含 TypeScript 接口代码块）、`## Prior requests` 一节（列出 `#42`、`#87`、`#134` 三个历史 issue）。
- 文件命名（第 58 行）：概念用简短、有描述性的 kebab-case 名称（全小写、单词间用连字符），名称要做到不打开文件就知道拒绝的是什么。
- 写理由的标准（第 62 至 68 行）：要有实质内容，好的理由引用项目范围或理念、技术约束、战略决策；理由要经得起时间，避免引用临时情况（"我们现在太忙"是推迟不是拒绝）。
- 什么时候查（第 70 至 82 行）：分诊第 1 步收集上下文时读取 `.out-of-scope/` 下所有文件；匹配按概念相似度不按关键词（"night theme"与 `dark-mode.md` 相符）；匹配上时呈给维护者并问是否还是同样看法；维护者可能确认（新 issue 追加到已有文件的 "Prior requests" 列表然后关闭）、重新考虑（删除或更新该文件，issue 走正常分诊）、不认同（继续正常分诊）。
- 什么时候写（第 84 至 97 行）：只有 enhancement（不是 bug）被拒绝并标为 `wontfix` 时才写；对 enhancement PR 与对 issue 规则相同；因"已经实现"而关闭的不写（会用假拒绝污染去重检查）。流程六步：维护者判定范围外，检查是否已有匹配文件，有则追加 "Prior requests"，没有则新建文件写入概念名、决定、理由和第一条历史请求，在 issue 上发评论解释决定并提到对应文件，打上 `wontfix` 标签并关闭。
- 更新或删除（第 99 至 105 行）：维护者改变主意时删除对应文件；不需要重开旧 issue（它们是历史记录）；触发重新考虑的新 issue 走正常分诊。

#### 3.3.3 triage 文档版补充的已知缺口（源：`docs/engineering/triage.md`）

- 第 78 行：已知未修复缺陷 #616，代理想套用 `ready-for-agent` 时 `gh` 报标签不存在，因为 setup 只写词汇表文件不建标签；解法是用 `gh label create` 或跟踪器界面一次性建好五个状态标签和两个类别标签。
- 第 80 至 87 行：五个状态不够用是被提得最多的缺口，三种形式：已完整定义但被另一个 issue 阻塞（#139）、等触发条件的延后工作（#297）、"已实现待验证"终态。都没发布。绕开办法是加仓库本地的额外标签，但技能不认识它。
- 第 90 行：triage 的核实步骤故意做得浅，回答"这是真的吗、大概住在哪里"，不找根因；需要根因用 diagnosing-bugs；两个技能的文本目前都没提到对方，这个缺口还开着。
- 第 93 行：可以要求它跑整个积压队列，但要盯住它读了什么；便宜的列表返回 issue 正文但不返回评论，批量跑时明确说必须读每个 issue 的评论。
- 第 96 行：跟踪器是配置不是写死的假设，人们对着 Linear（通过 `linear` CLI）、GitLab 和本地 markdown 跑它；本地 markdown 跟踪器有未修复的模板缺陷 #200（验收标准可能出现两次）。

### 3.4 wayfinder：地图、工单类型、迷雾、两种模式

源：`skills/engineering/wayfinder/SKILL.md`。

**基本设定**（第 7 至 9 行）：寻路（wayfinding）针对的是大到一次代理会话装不下、而且裹在迷雾里的工作：从这里到目的地（destination）的路还看不见。本技能把路绘制成 issue 跟踪器上的一张共享地图（shared map），然后逐个处理它的决策工单（decision ticket，要解决的问题，产出是一个决定而不是待执行的构建切片），直到路线清晰。目的地可能是一份可交接、可迭代的规格文档，可能是规划开始前必须锁定的一项决定，也可能是一次就地完成的改动（比如数据结构迁移）。地图与领域无关：工程工作、课程内容都行。

**只做规划不做执行**（第 13 行）：每张工单解决一个决定，当路径清晰、动手做事之前再无任何悬而未决的决定时地图就完成了。"想直接动手干活的冲动，通常正是你已到达地图边缘、该交接出去的信号。"某次工作可以在地图的 Notes 一节里覆盖这一默认把执行也纳入地图；没有这种说明时产出决定不产出交付物。

**用名字指代**（第 17 行）：在人要读的一切内容里用标题（名字）指代地图和工单，绝不要只写 id、编号或 slug；id 和 URL 藏在名字的链接里面，绝不用来代替名字。

**地图结构**（第 21 至 25 行）：地图是本仓库 issue 跟踪器上的一个 issue，打 `wayfinder:map` 标签，是唯一权威产物；地图的工单是它的子 issue。地图是索引不是存储：一个决定只存在于一处即它的工单，地图从不复述决定，只给一句话要点加链接。地图、子工单、阻塞关系和前沿查询具体存放在哪里因跟踪器而异，要查阅跟踪器文档的 "Wayfinding operations" 一节；没有提供任何跟踪器时默认使用 local-markdown 跟踪器。

**地图正文模板**（第 31 至 53 行，五个小节，模板占位文字保持英文原文）：
```markdown
## Destination
## Notes
## Decisions so far
## Not yet specified
## Out of scope
```
其中 Destination 写"到达这张地图终点时长什么样"，每个会话选工单前先对齐它；Notes 写领域、每个会话该查的技能、本次工作的常设偏好；Decisions so far 是索引，每张已关闭工单一行（链接加一句话答案要点）；Not yet specified 记录还开不出工单的范围内迷雾；Out of scope 记录被判定超出目的地的工作。未关闭的工单不列在地图正文里，它们是打开状态的子 issue，通过查询获得（第 29 行）。

**工单**（第 57 至 71 行）：每张工单是地图的子 issue，正文只有一个 `## Question` 小节（写这张工单解决的决定或调查），体量以一次 100K token 的代理会话为限。每张工单带一个 `wayfinder:<type>` 标签，取值 `research`、`prototype`、`grilling`、`task` 之一。`wayfinder:` 标签是地图及其工单唯一携带的标签，绝不带 `ready-for-agent` 之类的分诊标签：它们是决策不是实现工作。认领（claim）机制：会话通过把工单指派给驱动这张地图的开发者来认领，先认领再干活，指派人就是认领标记，打开着且无指派人的工单就是未认领的。阻塞使用跟踪器的原生依赖关系，因为原生关系能在跟踪器自己的界面里可视化呈现前沿；只有跟踪器缺少原生阻塞时才退回到在正文里写约定。阻塞某张工单的所有工单都关闭后该工单解除阻塞；前沿（frontier）是打开着、未被阻塞、未被认领的子工单。答案不写在工单正文里，在解决时记录；解决工单期间创建的资产以链接形式挂在 issue 上，不要粘贴进去。

**四种工单类型**（第 75 至 80 行）：每张工单要么是 HITL（human in the loop，人在回路中：与一位能自己表态的人一起完成），要么是 AFK（由代理单独驱动）。HITL 工单只能通过那场实时交流来解决，代理绝不代替人回答人那一侧的问题（一个自问自答的 grilling 代理已经违反了这条）。
- Research（调研，AFK）：阅读文档、第三方 API 或本地资源，挖出某个决定所等待的事实。由一个子代理（subagent，独立启动的下级代理）解决，该子代理以 "research" 调用 Skill 工具。它总是阻塞一张 grilling 工单，调研结果在那张工单里讨论。当需要当前工作目录之外的知识时使用。
- Prototype（原型，HITL）：以 "prototype" 调用 Skill 工具，把原型作为资产链接挂上。当关键问题是"它该长什么样"或"它该如何表现"时使用。
- Grilling（连环追问，HITL）：对话，默认情形。总是调用 Skill 工具两次，分别传入 "grilling" 和 "domain-modeling"。
- Task（杂务，HITL 或 AFK）：在某个决定能做出来之前必须完成的手工活（注册服务以便评估其 API、开通访问权限、搬动数据以便看清其形状）。这是唯一一种做事而非决策的类型，它存在的理由是为某个决定解除阻塞，而不是交付目的地。能由代理单独完成时 AFK，否则给人一份精确的清单（HITL）。活干完即解决，答案记录做了什么以及后续工单依赖的事实结果（凭据放在哪、新的 URL、数据行数）。

**战争迷雾**（第 84 至 93 行）：地图故意不完整，看不见的东西不要画。战争迷雾（fog of war，源文件术语，指还看不清、暂时开不出工单的部分）是那些能看出迟早要来但还无法确定的决定和调查。解决一张工单会驱散它前方的迷雾，把此时能说清的内容升级成新工单，一次一张。判断"记迷雾还是开工单"的标准：你现在能不能把问题精确地说出来，而不是能不能回答它。问题已足够清晰就开工单（哪怕被阻塞）；还说不清晰就记入 Not yet specified，不要把迷雾预先切成工单大小的块（一片迷雾可能升级成好几张工单，也可能一张都没有）。Not yet specified 不包含已决定的内容、已是活跃工单的内容、范围外的内容。

**范围外**（第 97 至 101 行）：目的地固定了范围，超出它的工作是范围外（out of scope），它不是迷雾，不进 Not yet specified，在地图上有自己的 Out of scope 一节。范围外的工作永远不会升级；只有目的地被重新划定它才会作为一次全新的工作回来。已存在的工单被发现落在目的地之外时，关闭它，并在 Out of scope 一节留一行（要点、为什么在范围外、链接已关闭的工单）；它不进 Decisions so far，因为范围边界不是路线上的一步。

**调用方式一：绘制地图**（第 107 至 116 行，六步）：
1. 说出目的地：调用 Skill 工具两次，分别传入 "grilling" 和 "domain-modeling"，确定地图通往什么（规格文档、决定还是改动）。目的地固定范围，先定它。
2. 绘出前沿：再追问一轮，这次广度优先，横向扫过整个空间，不在任何一条线上深挖。如果这一步没有暴露出任何迷雾（路已清晰、整段旅程一次会话装得下），就不需要地图，停下来问用户想怎么继续。
3. 创建地图（打 `wayfinder:map` 标签）：填好 Destination 和 Notes，Decisions so far 留空，把迷雾勾画进 Not yet specified。
4. 创建现在就能明确的工单作为子 issue，然后第二遍再连阻塞边（issue 要先有 id 才能互相引用）；交叉引用也在这一遍用真实 id 写，占位的 `#<n>` 会自动链接到不相干的 issue。
5. 放出 research 子代理：对每张 research 工单启动一个带全新上下文窗口的子代理，让它以 "research" 调用 Skill 工具并行解决，把发现记录在一次性分支 `research/<name>` 上，从工单留一个指向该分支的上下文指针；推送分支但不开 PR，它永远不会被合并。
6. 停止：绘图是一个会话的工作量，它不亲手解决任何工单。

**调用方式二：沿地图推进**（第 118 至 128 行，五步）：
1. 加载地图（低分辨率视图，不是每张工单的正文）。
2. 选定工单：用户点名了就用那张，否则按顺序取前沿的第一张；一张不剩时问用户如何把 Not yet specified 变成工单（地图没清空就不算完成）。认领它：动手之前先指派给自己。
3. 按 `wayfinder:<type>` 标签指明的类型解决它。读标签别只看正文，正文从不写明类型。按需放大：随时获取任何相关或已关闭工单的完整正文；Notes 区块点名的技能用 Skill 工具调用；拿不准时调用 Skill 工具两次传入 "grilling" 和 "domain-modeling"。
4. 记录解决结果：把答案发成一条解决评论（resolution comment），关闭 issue，在地图的 `## Decisions so far` 标题下添加一条上下文指针。
5. 添加新浮现的工单（先创建再连线）；把答案已经使其可明确的迷雾升级成工单，并把升级出去的迷雾从 Not yet specified 清掉；答案揭示某张工单落在目的地之外时把它划出范围；决定让地图其他部分失效时更新或删除那些工单。

会话级硬限制（第 105 行）："无论哪种，每个会话解决的工单绝不超过一张，research 工单除外。"并发预期（第 128 行）："用户可能并行处理多张未阻塞的工单，所以要预期其他会话在同时编辑跟踪器。"

**文档版补充事实**（`docs/engineering/wayfinder.md`）：
- 第 25 行：wayfinder 通过 `CLAUDE.md` 或 `AGENTS.md` 里的指针找到跟踪器文档，不是靠固定路径；setup 写的那个 "Wayfinding operations" 小节描述在 GitHub、GitLab 或本地 markdown 上怎么表达地图、子工单、阻塞边和前沿查询。
- 第 27 行：在没有原生依赖链接的跟踪器上（比如自托管的 Gitea），wayfinder 从地图文字里推断阻塞关系，能用但必须盯得更紧。
- 第 69 行：被报告最多的失败是代理在会话中间开始写生产代码，起因是真实缺口：Notes 覆盖机制的约束和豁免住在同一个被约束的代理拥有的文件里，有用户眼看着代理往自己的 Notes 里写"这张地图带执行"，后续会话把那行字读回成许可。技能没有硬性停止；建议读任何不是你自己绘的地图的 Notes，把实现留在单独的会话里，把任何看起来像构建切片的 `wayfinder:task` 当作类型标错了。
- 第 72 行：有用户绘了 27 张工单做到第十三张时剩下的都不成立了；两个对策是把地图范围收到一个有边界的目的地（明确史诗 epic 好于大而散的"实现 V1"），以及大量使用原型。原文口号："Wayfinder 是 prototypamaxxing（原型至上），不是 planmaxxing（计划至上）。"（注：原文此处拼写为 "prototypemaxxing"。）
- 第 78 行：任何事项跟踪器都行，GitHub 支持最好（原生子 issue 和阻塞关系让前沿不用打开地图就可见）；本地 markdown 把产物放进仓库，不被推荐，但开源维护者面对公开跟踪器被代理生成的规划工单塞满的问题时还是经常选它。
- 第 81 行：最尖锐的未解决抱怨是盘问冗长（每个问题三段长），造成决策疲劳；用户试过的缓解是调低推理投入（effort）档位、在全局 `CLAUDE.md` 里写大白话指令。
- 第 87 行：历史沿革，本技能原名 `decision-mapping`，v1.1 改名为 `wayfinder`，以 `/wayfinder` 调用；"决定"一词保留在单位上（一张 wayfinder 工单是一张决定工单），防止被读成实现工单。
- 第 65 至 66 行：地图清空后 wayfinder 没有写规格也没有做工单，决定工单随地图关闭全关了，剩下的是一张装满已链接决定的地图，那不是构建计划；必须走 `/to-spec #<map_issue>` 收拢成规格，再 `/to-tickets` 切成实现工单。

### 3.5 wizard：四步流程与 template.sh 结构

源：`skills/engineering/wizard/SKILL.md` 和 `skills/engineering/wizard/template.sh`。

**定位**（SKILL.md 第 8 至 12 行）：向导是一个 bash 脚本，带人一步一步走完一套手工流程。脚本打开每个 URL，明确说要点击什么、复制什么，采集数值，把数值写到该去的地方（`.env`、GitHub secrets），每个阶段都要求确认，并显示还剩几个阶段。讨喜的使用体验已经由 template.sh 解决，技能的工作只是划定流程范围并编写各个阶段；`STAGES` 标记以上的库代码在每个向导里都一模一样，绝不要手改。向导默认用完即弃。

**流程四步**（SKILL.md 第 14 至 44 行）：
1. 划定流程范围：先读仓库不凭空发问。安装配置类读 `.env`、`.env.example`、`.env.*`、`README`、`docker-compose*`、框架配置以及 `.github/workflows/*`（每一处 `secrets.*` 或 `vars.*` 引用都是向导必须产出的一个值）；迁移或切换类理清当前状态、目标状态以及两者之间不可逆的动作。然后向用户展示按顺序排好的阶段列表和每个阶段产出的值并确认（可增、删、调整顺序）。完成标准：每个阶段按顺序命名，且对每个采集值都知道 (a) 人从哪里拿到它，(b) 它写到哪里（`.env`、某个 GitHub secret、两者、或不写；有些阶段是纯动作），(c) 它是机密（隐藏输入）还是公开。
2. 为每个阶段画出操作路径：写出人要走的精确路径（打开哪个 URL、在那里做什么、值显示在哪里、填进哪个变量），示例原文："依次进入 Dashboard、Developers、API keys，点 Reveal test key，然后复制"。凡是不真正了解当前界面或确切命令的地方如实说明，询问用户或查文档，绝不编造可能不存在的步骤。完成标准：每个阶段都能落到一个陌生人也能照做的具体指令。
3. 编写向导：把 `template.sh` 复制到目标路径，把示例阶段替换为每个步骤一个 `stage`，按依赖顺序排列，使用库里的辅助函数（`stage`、`say`/`step`、`open_url`、`ask`/`ask_secret`、`write_env`、`set_secret`/`set_var`、`pause`/`confirm`），把 `TOTAL_STAGES` 设为阶段数。守则：先打开 URL 再索要其中的值；机密值一律用 `ask_secret`；每个要持久化的值都过 `write_env`；`set_secret` 只写 CI 真正需要的值；任何不可逆动作之前先 `confirm`；一个阶段只放一个专注的任务；标记以上的库代码不要动。
4. 校验并交接：`bash -n <script>`，有 `shellcheck` 就跑一遍，`chmod +x <script>`。不要自己端到端跑它（它会打开浏览器并阻塞等待人的输入），改为静态走查：第 1 步列出的每个值都被采集且落到说好的位置；每个 `set_secret` 的名字与 CI 里的 `secrets.*` 引用逐字一致。告诉用户怎么运行；如果是可重复的安装配置路径就提交它并在 README 里链接它。

**template.sh 结构**（源：`skills/engineering/wizard/template.sh`，共 235 行）：
- 第 9 行：`set -euo pipefail`（bash 严格模式：命令失败即退出、未定义变量报错、管道中任一环节失败即失败）。
- 第 15 至 20 行：终端能力检测，输出是终端且 `tput` 可用且支持 8 色以上时设置 BOLD、DIM、RESET、BLUE、GREEN、YELLOW 颜色变量，否则全部置空字符串。
- 第 23 至 29 行：全局状态变量：`TOTAL_STAGES=0`（作者在阶段区覆盖）、`_STAGE_INDEX=0`、`ENV_FILE="${ENV_FILE:-.env}"`（可用环境变量覆盖目标文件）、`WRITTEN_ENV=()`（本次运行写入的键）、`WRITTEN_SECRET=()`（本次运行设置的秘密值名）、`SKIPPED=()`（做不了的事，例如 gh 缺失）。
- 库函数清单（第 33 至 204 行）：
  - `_clear`：清屏，只留当前步骤；输出不是终端时不做任何事，管道日志保持可读。
  - `banner "Title"`：开场帧，显示标题、总阶段数、说明文字，然后 `pause "Ready to start?"`。
  - `stage "Name"`：清屏，阶段计数加一，打印 "Stage 当前/总数 · 名称" 进度行。
  - `say`、`step`、`note`、`warn`：四种打印辅助（普通说明行、带圆点的浏览器动作行、暗色附注、黄色警告）。
  - `open_url URL`：跨平台打开浏览器，探测顺序为 `wslview`、`explorer.exe`、`xdg-open`、`open`，全部失败时打警告让人手动访问。
  - `pause "msg"`：等回车，确认人已完成手工部分。
  - `confirm "question"`：y/N 确认门，回答 y 或 Y 才返回成功。
  - `_existing KEY`：读 `ENV_FILE` 中 KEY 的当前值，能解 `write_env` 写的单引号形式和普通双引号形式；KEY 未保存返回 1，保存了但无法安全解码（含转义、`$` 或双引号）返回 2，让调用方重新问。
  - `ask KEY "Prompt"`：可见输入（用 Readline 编辑），重跑时把 `.env` 里已有值作为默认值递回（按回车保留）；无法解码的旧值必须重新输入。
  - `ask_secret KEY "Prompt"`：同 `ask`，但用 `read -rs` 隐藏输入。
  - `write_env KEY VALUE`：幂等的 upsert（有则更新、无则新增），把 `KEY='VALUE'` 写进 `ENV_FILE`（先 `grep -vE` 删旧行再追加新行，经临时文件写回），单引号做转义；文件不存在时以 `umask 077` 创建（模式 0600）；通过符号链接写入时保留原文件权限；同时设置 shell 变量 `$KEY` 并把键名记入 `WRITTEN_ENV`。
  - `set_secret NAME VALUE`：`gh` 可用且已认证时用 `printf '%s' "$value" | gh secret set "$name"` 写 GitHub Actions 仓库秘密值；否则记入 `SKIPPED` 并打警告（附手工命令提示），运行不失败。
  - `set_var NAME VALUE`：同上，写非机密仓库变量，用 `gh variable set "$name" --body "$value"`。
  - `finish`：清屏后打印收尾摘要：写入了几个值到哪个文件、设置了几个 GitHub 秘密值、还有哪些要手工补（逐条列出 `SKIPPED`）。
- 第 206 至 211 行注释是分界：`STAGES` 标记以下为作者编写区，每步一个人工操作对应一个 `stage()`，替换示例，`TOTAL_STAGES` 与实际阶段数一致；所有阶段保持在 `run_wizard` 函数内、最后一行保持原样，因为 bash 在第一个提示出现前就解析完整个文件，运行中途的编辑不会破坏正在跑的脚本。
- 第 213 至 235 行：`run_wizard()` 函数体（Stripe 示例，见 2.10）加最后一行 `run_wizard "$@"; exit`。

**密钥安全机制**（源：`docs/engineering/wizard.md` 第 57 至 59 行）："我的 API 密钥会进模型的上下文吗？不会。代理写脚本；它不运行脚本。你自己运行脚本，它用终端隐藏输入接住密钥，直接写进 `.env` 或 `gh secret`。向导是一个命令行程序，模型没有连到它上面。"附带的例外：如果在摸流程范围时把密钥粘进聊天，它就进了上下文。

**交互限制**（源：`docs/engineering/wizard.md` 第 61 至 63 行）：运行中途不能回头改输错的值，没有回退键，环节只往前走；答错就 Ctrl-C 重跑，重跑便宜因为已写进 `.env` 的值都会作为默认值递回来，答对的环节一路按回车，只重输错的那一个。

**值的去向决策表**（源：`docs/engineering/wizard.md` 第 34 至 40 行）：只进 `.env`（本地开发需要、CI 不需要）；GitHub 秘密值（CI 读它且敏感）；GitHub 变量（CI 读它且公开）；两者都进（本地和 CI 都需要）；哪儿都不进（纯动作环节：拨开关、升套餐）。

**跨工具可用性**（源：`docs/engineering/wizard.md` 第 73 至 75 行）：脚本是普通 bash，任何 harness（运行代理的工具环境）生成的都一样跑；技能本身可被模型调用，所以在 Claude Code 里输入 `/wizard`，在 Codex 里输入 `$wizard`，或者直接描述卡住的配置。可被模型调用还避开了上游 issue #693（Claude 的桌面和网页应用会把用户调用的技能从模型的列表里拿掉，报告它们未安装）。

**历史沿革**（源：`docs/engineering/wizard.md` 第 81 至 83 行）：它以前在 `in-progress/` 目录（测试目录），v1.2 起移入 `engineering/` 随插件发布，毕业没有改变行为。

### 3.6 任务流水线全景（问题 4 的完整答案）

**主构建链**（源：`docs/engineering/to-spec.md` 第 77 至 81 行、`docs/engineering/to-tickets.md` 第 95 至 99 行，两处的链式图原文用箭头符号连接，此处按规则改写成文字顺序）：
grill-with-docs，然后 to-spec，然后 to-tickets，然后 implement，然后 code-review，最后 retro。

**各环节输入输出**：
1. grill-with-docs（本批范围外，仅在链条中被引用）：输入是一个粗想法和代码库，输出是做完了的决定（同时记进 `GLOSSARY.md` 和 ADR）。
2. to-spec：输入是已经做完决定的当前对话（不访谈），输出是一份规格 issue，打 `ready-for-agent` 标签。只在多会话分支上才需要这一步；单会话装得下时直接 implement（源：`docs/engineering/to-spec.md` 第 11、45 行）。
3. to-tickets：输入是规格 issue（`/to-tickets #<spec_issue>`）或对话本身，输出是一组带阻塞边的 tracer-bullet 工单（本地 markdown 文件或真实 issue），打 `ready-for-agent` 标签，天生代理可接，不再过 triage（源：`skills/engineering/to-tickets/SKILL.md` 第 63 行、`docs/engineering/to-tickets.md` 第 19 行）。
4. implement（本批范围外）：输入是一张工单加全新上下文窗口，输出是实现。派发是手工的：数出前沿上有几张无未完成阻塞项的工单，就开几个代理会话（源：`docs/engineering/to-tickets.md` 第 80 行）。另一条并行下游是 implement-spec：把同样的阻塞边读成任务图，在一条集成分支上并行构建每张就绪的工单（源：`docs/engineering/to-tickets.md` 第 99 行）。

**wayfinder 支线（多会话规划入口）**（源：`docs/engineering/wayfinder.md` 第 99 至 103 行、`docs/engineering/to-spec.md` 第 18、48 行）：
1. 输入是一个大到一个会话装不下、路线不清楚的模糊想法。
2. 输出是 `wayfinder:map` 地图 issue 加一组 `wayfinder:<type>` 决策工单（子 issue）。
3. 地图逐张解决工单直到清空；清空后 wayfinder 交棒，不构建。
4. 汇入主链的方式：`/to-spec #<map_issue>` 把散在地图上的决定收拢成一份规格，然后照常 to-tickets 和 implement。把地图直接灌进 implement 会丢掉收拢这一步。

**triage 平行车道（外部进来的工作入口）**（源：`docs/engineering/triage.md` 第 5、72、107 至 109 行）：
1. 输入是别人提交的 issue、功能请求或外部 PR（保持报告者留下的原始形状）。
2. 走状态机后输出三选一：带 agent brief 评论的 `ready-for-agent` issue、带具体问题的 `needs-info`、记录了原因的已关闭 `wontfix`（拒绝的 enhancement 另产出 `.out-of-scope/` 文件）。
3. 汇合点："两条车道终点相同：一个标着 ready-for-agent、带着工作说明的 issue。implement 领取它的方式和领取一张 to-tickets 工单完全一样。"
4. triage 需要更多细节时把 grilling 和 domain-modeling 放在一起跑，做决定的同时把决定记进 `GLOSSARY.md` 和 ADR。

**wizard 的位置**（源：`docs/engineering/wizard.md` 第 69 至 71、94 至 96 行）：不是链条步骤，是独立技能，触发条件是一套手工流程冒出来，可能发生在任何时点（开工之前、构建中途、上线很久之后）；它还能当发现工具用，摸范围会在承诺开工之前找出任务藏起来的前置条件。最近的邻居是 setup-matt-pocock-skills（两者的存在都是为了让一个仓库进入可用状态），也和 implement 搭配（构建落地的功能需要凭据或手工切换时，向导覆盖只有人能做的步骤）。

**路由技能**：四篇文档的"它在体系中的位置"一节末尾都提到，拿不准该用哪个技能或哪条流程时，ask-matt 为你路由（源：`docs/engineering/to-spec.md` 第 81 行、`docs/engineering/to-tickets.md` 第 99 行、`docs/engineering/triage.md` 第 109 行、`docs/engineering/wayfinder.md` 第 103 行）。

### 3.7 五个技能之间的调用关系（Skill 工具层面的组合）

- triage 的第 4 步连环追问：调用 Skill 工具两次，分别传入 "grilling" 和 "domain-modeling"（源：`skills/engineering/triage/SKILL.md` 第 76 行）。
- wayfinder 的工单解决：grilling 类型工单总是调用 Skill 工具两次传入 "grilling" 和 "domain-modeling"；prototype 类型以 "prototype" 调用 Skill 工具；research 类型由子代理以 "research" 调用 Skill 工具；推进模式第 3 步里 Notes 点名的技能用 Skill 工具调用，拿不准时同样调 "grilling" 和 "domain-modeling"（源：`skills/engineering/wayfinder/SKILL.md` 第 77 至 79、124 行）。
- to-spec 和 to-tickets 不调用其他技能，但都要求读取 setup 产出的跟踪器配置和标签词表，并遵守 `GLOSSARY.md` 与 ADR（源：`skills/engineering/to-spec/SKILL.md` 第 9、13 行，`skills/engineering/to-tickets/SKILL.md` 第 11、21 行）。
- wizard 不调用其他技能，是纯生成脚本的技能。

---

## 第四部分：原始术语直白清单

以下每个术语首次出现处均已在源文件中带中文解释或本清单给出直白解释；"源"列为该术语在本批文件中的出处。

| 原始术语 | 直白解释 | 源 |
| --- | --- | --- |
| spec（规格文档） | 写明要做什么、怎么验收的文档 | `skills/engineering/to-spec/SKILL.md` 第 7 行 |
| seam（接缝） | 代码里可以插入测试的边界位置；另一处解释为"观察行为而不伸进内部的公开边界" | `skills/engineering/to-spec/SKILL.md` 第 15 行、`docs/engineering/to-spec.md` 第 32 行 |
| ADR（Architecture Decision Record） | 架构决策记录 | `skills/engineering/to-spec/SKILL.md` 第 13 行 |
| domain glossary（领域词表） | 项目自己的名词表，规格和工单必须用它的词汇 | `skills/engineering/to-spec/SKILL.md` 第 13 行 |
| issue 跟踪器 | 存放 issue 的系统，可以是 GitHub、Linear、GitLab 这类真实平台，也可以是 `.scratch/` 下的本地 markdown 文件 | `docs/engineering/to-tickets.md` 第 23 行 |
| ticket（工单） | 一件待办工作的记录单元，to-tickets 的产物 | `skills/engineering/to-tickets/SKILL.md` 第 9 行 |
| tracer-bullet（曳光弹） | 源文件使用的英文术语，指窄而完整、贯穿所有层次的工单 | `skills/engineering/to-tickets/SKILL.md` 第 9 行 |
| 纵向切片（vertical slice） | 一条窄但完整的路径，贯穿 schema、API、UI、测试所有层次，可独立演示或验证；反面是只覆盖某一层的横向切片 | `skills/engineering/to-tickets/SKILL.md` 第 31 行 |
| blocking edge（阻塞边） | 必须先完成、这张工单才能开工的其他工单 | `skills/engineering/to-tickets/SKILL.md` 第 38 行 |
| frontier（前沿） | 所有阻塞者都已完成的工单集合，可以立即开工 | `skills/engineering/to-tickets/SKILL.md` 第 65 行 |
| prefactor（预重构） | 先整理现有代码，让后面的实现更简单；原文说法是"先让改动变得容易，再做那个容易的改动" | `skills/engineering/to-tickets/SKILL.md` 第 23 行 |
| wide refactor（大范围重构） | 一次机械性改动，影响范围覆盖整个代码库，一次编辑同时打破成千上万个调用点 | `skills/engineering/to-tickets/SKILL.md` 第 40 行 |
| blast radius（影响范围） | 一次编辑会波及的调用点数量 | `skills/engineering/to-tickets/SKILL.md` 第 40 行 |
| expand-contract（先扩展再收缩） | 三步排序法：先在旧形式旁边加新形式，再分批迁移调用点，最后删除旧形式 | `skills/engineering/to-tickets/SKILL.md` 第 40 行 |
| CI（持续集成） | 自动构建和测试的流水线；"绿色"指测试全部通过 | `skills/engineering/to-tickets/SKILL.md` 第 40 行 |
| 分诊（triage） | 给问题单分类定级 | `docs/agents/triage-labels.md` 第 3 行 |
| 分诊角色（triage role） | 两个类别角色（bug、enhancement）加五个状态角色（needs-triage、needs-info、ready-for-agent、ready-for-human、wontfix） | `skills/engineering/triage/SKILL.md` 第 26 至 37 行 |
| AFK 代理 | 无人盯着、自主运行的代理；AFK 是"离开工位"的英文缩写 | `skills/engineering/triage/SKILL.md` 第 35 行 |
| agent brief（代理任务说明） | issue 或 PR 进入 ready-for-agent 时发布的结构化评论，是代理执行工作依据的权威规格，原始正文只是上下文 | `skills/engineering/triage/AGENT-BRIEF.md` 第 3 行 |
| diff（代码差异） | PR 附带的代码改动内容 | `skills/engineering/triage/SKILL.md` 第 11 行 |
| grilling（连环追问、盘问） | 一轮问题接一轮问题的对话式追问技能名 | `skills/engineering/triage/SKILL.md` 第 76 行 |
| domain-modeling（领域建模） | 与 grilling 配对调用的技能名，期间打磨领域术语并更新 GLOSSARY.md 和 ADR | `skills/engineering/triage/SKILL.md` 第 76 行 |
| `.out-of-scope/` | 仓库存放被拒绝的功能请求的持久记录的目录，每个概念一个 markdown 文件 | `skills/engineering/triage/OUT-OF-SCOPE.md` 第 3 行 |
| kebab-case | 全小写、单词间用连字符的命名方式，如 `dark-mode.md` | `skills/engineering/triage/OUT-OF-SCOPE.md` 第 58 行 |
| wontfix | 不会处理，五种状态角色之一，关闭 issue 时使用 | `skills/engineering/triage/SKILL.md` 第 37 行 |
| destination（目的地） | 一次 wayfinder 工作的终点，可能是一份规格文档、一项要锁定的决定或一次就地改动 | `skills/engineering/wayfinder/SKILL.md` 第 7、9 行 |
| shared map（共享地图） | issue 跟踪器上打了 `wayfinder:map` 标签的那个 issue，是索引不是存储 | `skills/engineering/wayfinder/SKILL.md` 第 7、21、23 行 |
| decision ticket（决策工单） | 要解决的问题，产出是一个决定而不是待执行的构建切片 | `skills/engineering/wayfinder/SKILL.md` 第 7 行 |
| HITL（human in the loop） | 人在回路中：与一位能自己表态的人一起完成的工单 | `skills/engineering/wayfinder/SKILL.md` 第 75 行 |
| fog of war（战争迷雾） | 源文件术语，指还看不清、暂时开不出工单的部分 | `skills/engineering/wayfinder/SKILL.md` 第 84 行 |
| claim（认领） | 把工单指派给自己，先认领再干活，指派人就是认领标记 | `skills/engineering/wayfinder/SKILL.md` 第 67 行 |
| resolution comment（解决评论） | 工单解决时把答案发成的那条评论，随后关闭 issue 并在地图 Decisions so far 加一行指针 | `skills/engineering/wayfinder/SKILL.md` 第 125 行 |
| subagent（子代理） | 独立启动的下级代理，research 工单由它带全新上下文窗口解决 | `skills/engineering/wayfinder/SKILL.md` 第 77、115 行 |
| `research/<name>` 分支 | 一次性分支，research 子代理把发现记录在上面，推送但不开 PR，永远不会被合并 | `skills/engineering/wayfinder/SKILL.md` 第 115 行 |
| wizard（向导） | 一个 bash 脚本，带人一步一步走完一套手工流程 | `skills/engineering/wizard/SKILL.md` 第 8 行 |
| stage（阶段、环节） | 向导里一块屏幕上的一个专注任务，脚本在阶段之间清屏 | `docs/engineering/wizard.md` 第 28 行 |
| upsert | 有则更新、无则新增；`write_env` 对 `.env` 的写入是幂等的 upsert | `skills/engineering/wizard/SKILL.md` 第 10 行 |
| `gh` | GitHub 官方命令行工具，向导用它写仓库秘密值和变量，也用于建 issue、建标签 | `docs/engineering/wizard.md` 第 24 行 |
| GitHub 秘密值（secret）与变量（variable） | CI 读取的键值：秘密值敏感且隐藏输入，变量公开 | `docs/engineering/wizard.md` 第 34 至 40 行 |
| harness | 运行代理的工具环境（如 Claude Code、Codex） | `docs/engineering/wizard.md` 第 75 行 |
| prototype（原型） | 产出的代码片段可以内联进规格或工单，注明来自原型，裁剪到决策密集的部分 | `skills/engineering/to-spec/SKILL.md` 第 57 行 |
| schema | 数据结构定义 | `skills/engineering/to-spec/SKILL.md` 第 51 行 |
| epic（史诗） | 一个有边界的大型工作单元，wayfinder 地图围绕明确史诗划定比大而散的规划表现好 | `docs/engineering/wayfinder.md` 第 72 行 |
| local-markdown 跟踪器 | 没有任何跟踪器配置时 wayfinder 的默认退路，用本地 markdown 文件存产物 | `skills/engineering/wayfinder/SKILL.md` 第 25 行 |
| "Wayfinding operations" 小节 | setup 写进跟踪器文档的一节，描述本仓库如何表达地图、子工单、阻塞边和前沿查询 | `skills/engineering/wayfinder/SKILL.md` 第 25 行、`docs/engineering/wayfinder.md` 第 25 行 |
| disable-model-invocation | SKILL.md frontmatter 的键，为 true 时代理不会主动使用该技能，只能由用户以斜杠命令调用 | `skills/engineering/to-spec/SKILL.md` 第 4 行 |
| allow_implicit_invocation | agents/openai.yaml 里的策略键，false 表示禁止隐式（模型自主）调用 | `skills/engineering/to-spec/agents/openai.yaml` 第 5 行 |

---

## 附：本批核查过的两个专项结论（对应任务问题 5 和问题 6）

1. **问题 5 结论**：`docs/engineering/resolving-merge-conflicts.md` 没有对应技能目录。Glob 遍历 `skills/engineering/**` 无此目录。文档第 1 行自带归档声明（v1.3.0 移除、不再维护、无替代、保留作参考）。教程中它只能作为已移除技能的历史参考来讲。
2. **问题 6 结论**：`skills/engineering/setup-matt-pocock-skills/triage-labels.md` 是种子模板（末行指示把"本跟踪器中的标签"一列改成实际词汇）；`docs/agents/triage-labels.md` 是本仓库跑 setup 后生成的实例（依据 `skills/engineering/setup-matt-pocock-skills/SKILL.md` 第 110 至 116 行的"以种子模板为起点写入各文档文件"机制，且只在 triage 技能已安装时写入）。实例与模板的差异：标题文字不同（"# 分诊标签" 对 "# Triage 标签"），实例末尾多一段对照根目录 `SCOPE.md` 评判 issue、被拒绝的 issue 以 "not planned" 状态关闭的定制内容。本仓库 `docs/agents/` 下只有这一个文件，没有 `issue-tracker.md` 和 `domain.md`。
