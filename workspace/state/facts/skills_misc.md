# skills_misc 事实笔记

批次 id：skills_misc
分析根目录：`workspace/output/mattpocock-skills-zh`
下文所有路径都是相对该根目录的相对路径。所有引号内的文字都是中文版源文件原文摘录。

本批实际存在的文件（用 Glob 全量列出，无遗漏）：

- `skills/misc/README.md`
- `skills/misc/git-guardrails-claude-code/SKILL.md`
- `skills/misc/git-guardrails-claude-code/scripts/block-dangerous-git.sh`
- `skills/misc/git-guardrails-claude-code/agents/openai.yaml`
- `skills/misc/migrate-to-shoehorn/SKILL.md`
- `skills/misc/migrate-to-shoehorn/agents/openai.yaml`
- `skills/misc/scaffold-exercises/SKILL.md`
- `skills/misc/scaffold-exercises/agents/openai.yaml`
- `skills/deprecated/README.md`

三个 misc 技能目录下都没有测试文件、没有 `package.json`、没有 `docs/` 文档页，只有上面列出的这些文件。

---

## 一、模块定位与入口

### 1.1 `skills/misc/README.md`：杂项分类的自我说明

全文只有 8 行。标题是「# 杂项」，正文第一句原文：

> 我留着但很少用的工具，插件里没有推广它们。

后面是一个平铺列表，三条，每条把技能名链接到对应的 `SKILL.md`（`skills/misc/README.md` 第 5 到 7 行）：

- `git-guardrails-claude-code`：设置 Claude Code 的 hook（钩子：在工具执行前后自动运行的脚本），在危险 git 命令（push、reset --hard、clean 等）执行前拦截它们。
- `migrate-to-shoehorn`：把测试文件里的 `as` 类型断言迁移到 @total-typescript/shoehorn。
- `scaffold-exercises`：创建练习的目录结构，包含章节、题目、答案和讲解。

这个「平铺列表、不分组」的写法是仓库规定。`AGENTS.md` 第 15 行原文：

> 正式发布目录的 `README.md` 和顶层 `README.md` 把条目分成**用户调用**与**模型调用**两组；非正式发布目录（`misc/`、`in-progress/`）的 `README.md` 用一个平铺列表。

### 1.2 `skills/deprecated/README.md`：已废弃分类的自我说明

全文只有 3 行，原文如下：

> # 已废弃
>
> 我不再使用的技能。这个分类目前是空的：技能废弃后直接删除，删除它的那次改动里会写明由什么替代。

也就是说这个分类的定位是「不留旧技能」：技能一旦废弃就直接删掉，只在删除它的那次提交说明里写清替代品。目录下目前除了这个 `README.md` 没有任何技能目录（Glob 结果只有 `skills/deprecated/README.md` 一个文件）。

`AGENTS.md` 第 7 行给 `deprecated/` 的一行定义是：「已不再使用」。

### 1.3 「冻结、不再新增」这两件事在仓库里的原文出处

misc 分类的定位不止写在它自己的 `README.md` 里，还散落在下面这些文件，教程引用时应以这些为准：

1. `.out-of-scope/frozen-misc-skills.md` 第 3 行原文：

   > `skills/misc/` 下的技能（`git-guardrails-claude-code`、`migrate-to-shoehorn`、`scaffold-exercises`，以及以后放进这个目录的任何技能）已冻结。针对它们的 bug 报告、功能请求和 PR 一律关闭。

   第 7 行给出理由原文：

   > `misc/` 存放的是我保留但很少使用的技能。它们不是正式发布技能：不随 Claude Code 插件发布，没有文档页，我自己也不在日常使用，所以我没法判断一个修复对不对，也没法发现一个修复弄坏了别的东西。按正式发布技能同样的标准维护它们，要付出和正式发布技能一样的成本，换来的使用量却只有零头。

   第 9 行给使用者的办法原文：

   > 它们留在仓库里不维护，因为有些人按现状还能用。如果某个技能对你不管用，用 skills.sh 安装后修改你自己的那份副本：那些文件归你，随便改。

   第 11 行原文：

   > 如果以后某个 `misc/` 技能被移回 `engineering/` 或 `productivity/` 正式发布，从那时起它重新回到收录范围内。

2. `SCOPE.md` 第 17 行：「**`misc/`**：已冻结、不维护。所有 issue 一律关闭。」第 18 行：「**新技能**：不再接受提案和贡献。如果这个行为能用现有技能组合出来，就不新建技能。」
3. `.out-of-scope/new-skills.md` 第 3 行原文：「本仓库不接受新技能的提案或贡献，包括带着现成分支或分支仓库（fork）前来的贡献。」这条针对整个仓库，不只针对 misc。
4. `.github/ISSUE_TEMPLATE/bug.yml` 第 10 行：「Bugs in `skills/misc/` are not fixed」。`.github/ISSUE_TEMPLATE/idea.yml` 第 13 行：「New skills are not accepted. `misc/` skills are frozen.」（这两处 issue 模板正文保持英文原文未翻译。）

### 1.4 「插件里没有推广」的具体证据链

`skills/misc/README.md` 说「插件里没有推广它们」，可核实的落点有五处：

1. `.claude-plugin/plugin.json` 的 `skills` 数组（第 21 到 49 行）只有 27 条，全部是 `./skills/engineering/*`（20 条）和 `./skills/productivity/*`（7 条），没有任何 `./skills/misc/*` 条目。
2. `AGENTS.md` 第 9 行原文：「`misc/`、`in-progress/`、`deprecated/` 下的技能在这两处都不得出现。」这两处指顶层 `README.md` 和 `.claude-plugin/plugin.json` 的 `skills` 数组。
3. `AGENTS.md` 第 17 行原文：「非正式发布目录（`misc/`、`in-progress/`、`deprecated/`）下的技能**没有**文档页。」文档页位置是 `docs/<bucket>/<skill-name>.md`。
4. `scripts/link-skills.sh` 第 31 行的 find 命令带两个排除条件，本地符号链接安装同样跳过这两个目录：

   ```bash
   done < <(find "$REPO/skills" -name SKILL.md -not -path '*/node_modules/*' -not -path '*/deprecated/*' -not -path '*/misc/*' -print0)
   ```

   同文件第 18 到 24 行的英文注释写明原因：`deprecated/` 已退役，`misc/` 保留但很少使用且不推广，两者都不该进日常技能目录；`in-progress/` 仍然会被链接，因为它有意公开收集反馈。脚本第 16 行定义的两个目标目录是 `"$HOME/.claude/skills"` 和 `"$HOME/.agents/skills"`。
5. `.agents/adr/0002-ship-as-a-claude-code-plugin.md` 第 9 行：「`engineering/` 和 `productivity/` 是**正式发布**（随插件发布）的；`misc/`、`personal/`、`in-progress/`、`deprecated/` **不是**。」第 14 行：指向 `./skills/` 会把 `deprecated/`、`in-progress/`、`personal/`、`misc/` 也一起发布，而这些是有意不对外发布的。第 47 行：「在 Codex 0.161.0 上，从 `@mattpocock` 市场安装会加载正式发布的模型调用技能，`misc/` 和 `in-progress/` 里的一个都不装。」

`.agents/install-block.md` 第 91 行还补了一条：优先用 skills.sh，而不是各代理工具自己的仓库安装器（例如 `amp skill add`），因为那些安装器会把 `misc/` 和 `in-progress/` 也一起装进来。

### 1.5 三个 misc 技能的调用方式：都是「模型调用」

判定依据是 `.agents/invocation.md` 第 6 行的定义原文：

> **模型调用**：**模型或用户都能**触发。这是默认情况：frontmatter 里不写 `disable-model-invocation`，`agents/openai.yaml` 里不写 `policy` 块。

实测三个技能的 `SKILL.md` frontmatter 都只有 `name` 和 `description` 两个字段，没有 `disable-model-invocation: true`；三个 `agents/openai.yaml` 都只有 `interface` 块，没有 `policy` 块。所以这三个技能在 Claude Code 和 Codex 里都属于模型调用，模型可以按 `description` 里的触发措辞自动调用它们。

`.agents/invocation.md` 第 10 行说明 `agents/openai.yaml` 的作用原文：

> 每个技能还在 `SKILL.md` 旁边带一个 `agents/openai.yaml`。它存放 Codex 的界面元数据：供技能选择器使用的 `interface.display_name` 和 `interface.short_description`，以及对用户调用的技能而言，与 `disable-model-invocation` 配对的 `policy.allow_implicit_invocation: false`。

三个 `agents/openai.yaml` 的完整原文（每个都只有 3 行，字符串保持英文未翻译）：

`skills/misc/git-guardrails-claude-code/agents/openai.yaml`：

```yaml
interface:
  display_name: "Git Guardrails for Claude Code"
  short_description: "Block dangerous git commands"
```

`skills/misc/migrate-to-shoehorn/agents/openai.yaml`：

```yaml
interface:
  display_name: "Migrate to Shoehorn"
  short_description: "Replace test assertions with shoehorn"
```

`skills/misc/scaffold-exercises/agents/openai.yaml`：

```yaml
interface:
  display_name: "Scaffold Exercises"
  short_description: "Scaffold lint-ready course exercises"
```

### 1.6 教程可直接引用的安装入口（针对 misc 技能）

`.agents/install-block.md` 第 103 行规定：「凡是单独提到某一个技能的地方，用单技能安装格式。」该格式在第 105 到 115 行原文：

```bash
npx skills@latest add mattpocock/skills --skill=<name>
```

```bash
npx skills@latest update <name>
```

第 117 行：「`skills@latest` 是所有地方统一使用的固定写法。」第 121 行原文：「插件是托管的只读技能包，你订阅使用。skills.sh 写出的文件归你所有、由你编辑。两种方式同时安装会让每个技能装出两份：所以永远告诉用户"只选一种"。」

写教程时的硬事实：插件路线（`claude plugin install mattpocock-skills@claude-plugins-official`，`.agents/install-block.md` 第 29 行）装不到这三个 misc 技能，因为 `.claude-plugin/plugin.json` 的 `skills` 数组里没有它们。

---

## 二、具体用法

### 2.1 git-guardrails-claude-code

#### frontmatter 原文（`skills/misc/git-guardrails-claude-code/SKILL.md` 第 1 到 4 行）

```yaml
---
name: git-guardrails-claude-code
description: 设置 Claude Code hook，在危险 git 命令（push、reset --hard、clean、branch -D 等）执行前拦截它们。当用户想阻止破坏性 git 操作、添加 git 安全 hook，或想在 Claude Code 里拦截 git push/reset 时使用。
---
```

#### 该用的场景

`description` 后半句列了三种：用户想阻止破坏性 git 操作、想添加 git 安全 hook、想在 Claude Code 里拦截 git push/reset。

#### 不该用的场景

`SKILL.md` 里没有「不要用」小节，也没有列出任何排除场景。这一点如实写进教程即可。仓库里唯一相关的负面事实是 `.out-of-scope/frozen-misc-skills.md` 第 15 到 18 行「过往请求」列出的两个已关闭 issue 标题，它们直接说明这个技能的已知缺陷：

- #301：「`block-dangerous-git.sh` 能被任何 git 全局选项绕过（例如 `git -C <dir> push`）」
- #465：「git-guardrails-claude-code 的文档没写它相对 Claude Code 内置 deny 规则的优势」
- #898：「git-guardrails-claude-code：缺少 jq 时钩子会放行，且漏掉常见的 git 写法」

（#14 是另一个技能的 issue，与本技能无关。）这三条都是原文标题，按第 3 行规定「一律关闭」，所以教程必须提示读者：这个脚本已知能被 git 全局选项绕过，且在缺少 `jq` 时会放行，作者不会修。

#### 执行流程（`SKILL.md` 第 20 到 95 行，共 5 步）

1. **询问作用范围**（第 22 到 24 行）。时机：技能一开始。动作：问用户只给当前项目安装（`.claude/settings.json`）还是给所有项目安装（`~/.claude/settings.json`）。产出：确定后续两个文件的目标位置。
2. **复制 hook 脚本**（第 26 到 35 行）。时机：范围确定后。读的源文件是技能自带的 `scripts/block-dangerous-git.sh`。动作：按范围复制到 `.claude/hooks/block-dangerous-git.sh`（项目级）或 `~/.claude/hooks/block-dangerous-git.sh`（全局级），然后用 `chmod +x` 加上可执行权限。产出：目标位置一个可执行的脚本文件。
3. **把 hook 加进设置文件**（第 37 到 81 行）。时机：脚本就位后。动作：往对应设置文件写入 hook 配置。产出：`hooks.PreToolUse` 数组里多一条 `matcher: "Bash"` 的配置。第 81 行还有一条合并要求原文：「如果设置文件已经存在，把这个 hook 合并进已有的 `hooks.PreToolUse` 数组里。不要覆盖其他设置。」
4. **询问是否要自定义**（第 83 到 85 行）。动作：问用户要不要往拦截列表里增加或删除某些匹配模式，按需修改复制出来的脚本（注意是改副本，不是改仓库里的原脚本）。产出：按用户要求调整过的 `DANGEROUS_PATTERNS` 数组。
5. **验证**（第 87 到 95 行）。动作：跑一条快速测试命令。产出：退出码 2 加 stderr 上的 BLOCKED 消息。

#### 会被拦截的命令（`SKILL.md` 第 10 到 18 行原文）

- `git push`（所有变体，包括 `--force`）
- `git reset --hard`
- `git clean -f` / `git clean -fd`
- `git branch -D`
- `git checkout .` / `git restore .`

第 18 行原文：「被拦截时，Claude 会看到一条消息，告诉它没有权限执行这些命令。」

#### hook 配置示例（可直接进教程，`SKILL.md` 第 43 到 79 行原样）

项目级，写进 `.claude/settings.json`：

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/block-dangerous-git.sh"
          }
        ]
      }
    ]
  }
}
```

全局级，写进 `~/.claude/settings.json`：

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "~/.claude/hooks/block-dangerous-git.sh"
          }
        ]
      }
    ]
  }
}
```

#### 验证命令（`SKILL.md` 第 91 到 95 行原样）

```bash
echo '{"tool_input":{"command":"git push origin main"}}' | <path-to-script>
```

第 95 行原文：「脚本应该以退出码 2 结束，并向 stderr 打印一条 BLOCKED 消息。」

### 2.2 migrate-to-shoehorn

#### frontmatter 原文（`skills/misc/migrate-to-shoehorn/SKILL.md` 第 1 到 4 行）

```yaml
---
name: migrate-to-shoehorn
description: 把测试文件里的 `as` 类型断言迁移到 @total-typescript/shoehorn。当用户提到 shoehorn、想替换测试里的 `as`，或者需要传部分测试数据时使用。
---
```

#### shoehorn 是什么（按文内解释摘录，第 10 行原文）

> `shoehorn` 让你在测试里只传一部分数据，同时让 TypeScript 的类型检查照常通过。它用类型安全的替代写法换掉 `as` 断言。

包名是 `@total-typescript/shoehorn`（第 23 行的安装命令里给出）。

#### 不该用的场景（第 12 行原文，加粗写在文件里）

> **只用于测试代码。** 绝对不要在生产代码里使用 shoehorn。

#### 文内给出的「测试里用 `as` 的问题」三条（第 16 到 18 行原文）

- 模型被训练成不使用它
- 必须手动指定目标类型
- 故意传错误数据时要写双重断言（`as unknown as Type`）

#### 安装命令（第 22 到 24 行原样）

```bash
npm i @total-typescript/shoehorn
```

#### 三种迁移写法（第 28 到 95 行代码原样摘录）

场景一，大对象但只需要少数属性。迁移前：

```ts
type Request = {
  body: { id: string };
  headers: Record<string, string>;
  cookies: Record<string, string>;
  // ...20 more properties
};

it("gets user by id", () => {
  // Only care about body.id but must fake entire Request
  getUser({
    body: { id: "123" },
    headers: {},
    cookies: {},
    // ...fake all 20 properties
  });
});
```

迁移后：

```ts
import { fromPartial } from "@total-typescript/shoehorn";

it("gets user by id", () => {
  getUser(
    fromPartial({
      body: { id: "123" },
    }),
  );
});
```

场景二，把 `as Type` 改为 `fromPartial()`。迁移前：

```ts
getUser({ body: { id: "123" } } as Request);
```

迁移后：

```ts
import { fromPartial } from "@total-typescript/shoehorn";

getUser(fromPartial({ body: { id: "123" } }));
```

场景三，把 `as unknown as Type` 改为 `fromAny()`。迁移前：

```ts
getUser({ body: { id: 123 } } as unknown as Request); // wrong type on purpose
```

迁移后：

```ts
import { fromAny } from "@total-typescript/shoehorn";

getUser(fromAny({ body: { id: 123 } }));
```

#### 函数选择表（第 99 到 103 行原文）

| 函数 | 适用场景 |
| --- | --- |
| `fromPartial()` | 传部分数据，且仍能通过类型检查 |
| `fromAny()` | 故意传错误数据（保留自动补全） |
| `fromExact()` | 强制要求完整对象（之后可换成 fromPartial） |

#### 工作流程（第 107 到 118 行原文，两大步）

第一步「收集需求」，问用户三个问题：哪些测试文件里的 `as` 断言造成了问题；是否在处理只需要部分属性的大对象；是否需要为错误场景测试故意传入错误数据。

第二步「安装并迁移」，六个复选框，顺序如下：

- 安装：`npm i @total-typescript/shoehorn`
- 找出含 `as` 断言的测试文件：`grep -r " as [A-Z]" --include="*.test.ts" --include="*.spec.ts"`
- 把 `as Type` 替换为 `fromPartial()`
- 把 `as unknown as Type` 替换为 `fromAny()`
- 加上 `@total-typescript/shoehorn` 的 import 语句
- 运行类型检查来验证

### 2.3 scaffold-exercises

#### frontmatter 原文（`skills/misc/scaffold-exercises/SKILL.md` 第 1 到 4 行）

```yaml
---
name: scaffold-exercises
description: 创建能通过 lint（静态检查）的练习目录结构，包含章节、题目、答案和讲解。当用户想搭建练习骨架、创建练习占位文件，或新开一个课程章节时使用。
---
```

第 8 行给出总目标原文：「创建能通过 `pnpm ai-hero-cli internal lint` 检查的练习目录结构，然后用 `git commit` 提交。」

#### 目录命名规则（第 11 到 15 行原文）

- **章节**：`exercises/` 下的 `XX-section-name/`（例如 `01-retrieval-skill-building`）
- **练习**：章节目录下的 `XX.YY-exercise-name/`（例如 `01.03-retrieval-with-bm25`）
- 章节编号是 `XX`，练习编号是 `XX.YY`
- 名称用 dash-case（短横线命名：全小写，单词间用连字符）

#### 三种组成变体（第 17 到 25 行原文）

每个练习至少要有下面这些子目录中的一个：

- `problem/`：学生工作区，里面放着留给学生完成的待办项
- `solution/`：参考答案实现
- `explainer/`：概念讲解材料，没有待办项

第 25 行原文：「搭骨架时，除非计划里另有说明，默认用 `explainer/`。」

#### 必备文件规则（第 27 到 42 行）

每个子目录（`problem/`、`solution/`、`explainer/`）都需要一个 `readme.md`，要求两条：不能为空（必须有真实内容，哪怕只有一行标题也行）；没有失效链接。

搭骨架时创建一个最小 readme，模板原文（第 36 到 40 行）：

```md
# Exercise Title

Description here
```

第 42 行原文：「如果子目录里有代码，还需要一个 `main.ts`（超过 1 行）。但对于骨架来说，只有 readme 的练习也可以。」

#### 工作流程（第 44 到 50 行原文，5 步）

1. **解析计划**：提取章节名、练习名和变体类型
2. **创建目录**：对每个路径执行 `mkdir -p`
3. **创建占位 readme**：每个变体目录放一个带标题的 `readme.md`
4. **运行 lint**：用 `pnpm ai-hero-cli internal lint` 校验
5. **修复错误**：反复修改直到 lint 通过

#### lint 规则摘要（第 52 到 63 行原文，8 条）

lint 工具（`pnpm ai-hero-cli internal lint`）会检查：

- 每个练习都有子目录（`problem/`、`solution/`、`explainer/`）
- `problem/`、`explainer/`、`explainer.1/` 至少存在一个
- 主子目录里的 `readme.md` 存在且非空
- 没有 `.gitkeep` 文件
- 没有 `speaker-notes.md` 文件
- readme 里没有失效链接
- readme 里没有 `pnpm run exercise` 命令
- 每个子目录都需要 `main.ts`，除非它只有 readme

#### 移动或重命名练习（第 65 到 77 行）

三条规则原文：用 `git mv`（不要用 `mv`）重命名目录，保留 git 历史；更新数字前缀以保持顺序；移动之后重新运行 lint。示例命令原样：

```bash
git mv exercises/01-retrieval/01.03-embeddings exercises/01-retrieval/01.04-embeddings
```

#### 生成的目录结构（第 79 到 106 行示例，命令原样）

给定的计划文本原文：

```
Section 05: Memory Skill Building
- 05.01 Introduction to Memory
- 05.02 Short-term Memory (explainer + problem + solution)
- 05.03 Long-term Memory
```

对应创建的三条命令原文：

```bash
mkdir -p exercises/05-memory-skill-building/05.01-introduction-to-memory/explainer
mkdir -p exercises/05-memory-skill-building/05.02-short-term-memory/{explainer,problem,solution}
mkdir -p exercises/05-memory-skill-building/05.03-long-term-memory/explainer
```

第二条用了 shell 的花括号展开，一次建出 `explainer`、`problem`、`solution` 三个子目录。

然后创建的 5 个 readme 占位文件，路径与各自的标题内容（源文件里用箭头符号连接路径和内容，这里改写成文字表述，内容原样保留）：

- `exercises/05-memory-skill-building/05.01-introduction-to-memory/explainer/readme.md`，内容标题 `# Introduction to Memory`
- `exercises/05-memory-skill-building/05.02-short-term-memory/explainer/readme.md`，内容标题 `# Short-term Memory`
- `exercises/05-memory-skill-building/05.02-short-term-memory/problem/readme.md`，内容标题 `# Short-term Memory`
- `exercises/05-memory-skill-building/05.02-short-term-memory/solution/readme.md`，内容标题 `# Short-term Memory`
- `exercises/05-memory-skill-building/05.03-long-term-memory/explainer/readme.md`，内容标题 `# Long-term Memory`

由此得到的完整目录树（把上面 5 个 readme 路径按层级还原）：

```
exercises/
└── 05-memory-skill-building/
    ├── 05.01-introduction-to-memory/
    │   └── explainer/
    │       └── readme.md
    ├── 05.02-short-term-memory/
    │   ├── explainer/
    │   │   └── readme.md
    │   ├── problem/
    │   │   └── readme.md
    │   └── solution/
    │       └── readme.md
    └── 05.03-long-term-memory/
        └── explainer/
            └── readme.md
```

说明：上面这棵树是把 `SKILL.md` 第 93 到 105 行的 `mkdir -p` 路径和 readme 路径逐条还原出来的，源文件里没有画这棵树。

---

## 三、内部机制

### 3.1 git-guardrails-claude-code：靠 Claude Code 的 hook 机制挂载

#### 挂载点在哪里

配置写在 Claude Code 的设置文件里，两个可选位置（`SKILL.md` 第 24、32、33、41、61 行）：

- 项目级：`.claude/settings.json`，脚本放 `.claude/hooks/block-dangerous-git.sh`
- 全局级：`~/.claude/settings.json`，脚本放 `~/.claude/hooks/block-dangerous-git.sh`

配置结构里的三个原生键名及其作用（来自 `SKILL.md` 第 43 到 79 行的 JSON 原文）：

- `hooks.PreToolUse`：hook 事件名的数组。`SKILL.md` 第 8 行给出的中文解释是「PreToolUse hook（在工具调用前自动运行的钩子脚本）」。
- `matcher`：值是 `"Bash"`，表示这条 hook 只在 Bash 工具被调用时生效。
- `hooks[].type` 与 `hooks[].command`：`type` 是 `"command"`，`command` 是要执行的外部脚本路径。

项目级的 `command` 值里用了环境变量 `"$CLAUDE_PROJECT_DIR"`，并且用反斜杠转义的双引号把它包起来（`SKILL.md` 第 52 行原文：`"\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/block-dangerous-git.sh"`）。全局级的 `command` 值直接写 `~/.claude/hooks/block-dangerous-git.sh`，不含环境变量（第 72 行）。

安装动作共三个：复制脚本、`chmod +x`、往设置文件写入或合并配置。合并规则在第 81 行，要求合进已有的 `hooks.PreToolUse` 数组，不覆盖其他设置。

#### 脚本逐行机制（`skills/misc/git-guardrails-claude-code/scripts/block-dangerous-git.sh` 全文 25 行）

```bash
#!/bin/bash

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command')

DANGEROUS_PATTERNS=(
  "git push"
  "git reset --hard"
  "git clean -fd"
  "git clean -f"
  "git branch -D"
  "git checkout \."
  "git restore \."
  "push --force"
  "reset --hard"
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    echo "BLOCKED: '$COMMAND' matches dangerous pattern '$pattern'. The user has prevented you from doing this." >&2
    exit 2
  fi
done

exit 0
```

逐步说明：

1. 第 1 行 shebang 指定用 `bash` 执行。
2. 第 3 行 `INPUT=$(cat)`：从标准输入读进全部内容。这就是 Claude Code 在 PreToolUse 时刻喂给 hook 的 JSON 文本。
3. 第 4 行 `COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command')`：用 `jq`（命令行 JSON 处理工具）按路径 `.tool_input.command` 取值，`-r` 表示输出裸字符串不带引号。取出来的就是 Claude 准备执行的那条 Bash 命令文本。
4. 第 6 到 16 行定义数组 `DANGEROUS_PATTERNS`，共 9 条模式，按数组里的先后顺序是：`git push`、`git reset --hard`、`git clean -fd`、`git clean -f`、`git branch -D`、`git checkout \.`、`git restore \.`、`push --force`、`reset --hard`。
   - `git clean -fd` 排在 `git clean -f` 前面，所以两条 `-fd` 的命令会先命中 `-fd` 这条。
   - `git checkout \.` 和 `git restore \.` 里的 `\.` 是正则转义，只匹配字面的一个点号。
   - 最后两条 `push --force` 和 `reset --hard` 没有 `git` 前缀，所以任何命令文本里只要出现这两个连续片段就会命中。
5. 第 18 到 23 行循环：对每条模式跑 `echo "$COMMAND" | grep -qE "$pattern"`。`-q` 是安静模式，不打印匹配内容只看退出码；`-E` 是扩展正则。命中就执行第 20 行：往 stderr（`>&2`）打印 `BLOCKED: '<命令>' matches dangerous pattern '<模式>'. The user has prevented you from doing this.`，然后第 21 行 `exit 2` 立即结束脚本。
6. 第 25 行 `exit 0`：9 条模式全不命中就以退出码 0 结束，命令放行。

#### SKILL.md 与脚本如何配合

分工很明确：

- `SKILL.md` 里没有任何拦截逻辑，它是一份安装施工单，只负责问范围、复制脚本、写配置、问是否自定义、跑验证。
- 全部匹配逻辑都在 `scripts/block-dangerous-git.sh` 里。仓库里的这个脚本是母本，实际生效的是第 2 步复制出去的那份副本；第 85 行的自定义也是改副本。
- `SKILL.md` 第 10 到 18 行的「会被拦截的命令」清单是给人读的说明，与脚本第 6 到 16 行的数组内容对应但不逐条同构。举例：说明里写「`git push`（所有变体，包括 `--force`）」一条，脚本里对应 `git push` 和 `push --force` 两条独立模式；说明里写「`git clean -f` / `git clean -fd`」，脚本里是两条分开的模式且顺序相反。
- 拦截结果如何回到模型：脚本用退出码 2 加 stderr 文本表达拒绝。`SKILL.md` 第 95 行明确验证预期是「以退出码 2 结束，并向 stderr 打印一条 BLOCKED 消息」，第 18 行明确「被拦截时，Claude 会看到一条消息，告诉它没有权限执行这些命令」。stderr 上那句英文原文里的 `The user has prevented you from doing this.` 就是给模型看的那句话。

#### 外部依赖与已知缺陷（都有原文出处）

- 依赖 `jq`：脚本第 4 行。`.out-of-scope/frozen-misc-skills.md` 第 18 行的 issue #898 标题原文指出「缺少 jq 时钩子会放行，且漏掉常见的 git 写法」。
- 已知绕过：同文件第 16 行的 issue #301 标题原文指出「`block-dangerous-git.sh` 能被任何 git 全局选项绕过（例如 `git -C <dir> push`）」。
- 这两条都属于第 3 行声明的「已冻结」范围，作者不会修（`.out-of-scope/frozen-misc-skills.md` 第 3 行、`SCOPE.md` 第 17 行）。
- 第 9 行给出的官方处理方式：用 skills.sh 安装后改自己那份副本。

### 3.2 migrate-to-shoehorn：纯文字指令型技能

这个技能目录下只有 `SKILL.md` 和 `agents/openai.yaml` 两个文件，没有脚本、没有参考文档。全部机制就是 `SKILL.md` 里的文字指令加代码对照，由模型读完之后自己去改用户的测试文件。

机制要点：

1. 定位待改文件靠一条 grep 命令（第 114 行原文）：`grep -r " as [A-Z]" --include="*.test.ts" --include="*.spec.ts"`。它递归搜索，只扫文件名匹配 `*.test.ts` 和 `*.spec.ts` 的文件，匹配模式是「空格 + as + 空格 + 一个大写字母」，也就是 `as Type` 这种写法。
2. 替换规则两条：`as Type` 换成 `fromPartial()`；`as unknown as Type` 换成 `fromAny()`（第 115 到 116 行）。
3. 每次替换都要补 import 语句（第 117 行），import 来源固定是 `@total-typescript/shoehorn`（第 54、76、92 行的代码里可见 `import { fromPartial } from "@total-typescript/shoehorn";` 和 `import { fromAny } from "@total-typescript/shoehorn";`）。
4. 收尾是运行类型检查验证（第 118 行）。`SKILL.md` 没写具体命令名。
5. 三个函数的分工由第 99 到 103 行的表格定义，`fromExact()` 只在表格里出现，正文没有给它的迁移示例代码。

### 3.3 scaffold-exercises：靠外部 lint 命令闭环

这个技能目录下也只有 `SKILL.md` 和 `agents/openai.yaml`，不带任何脚本或 lint 实现。校验能力全部来自外部命令 `pnpm ai-hero-cli internal lint`（第 8、49、54 行三处出现）。`SKILL.md` 第 52 到 63 行只是「lint 规则摘要」，是给人和模型看的说明，不是可执行代码。

机制闭环是：`mkdir -p` 建目录，写占位 `readme.md`，跑 lint，按报错反复修，直到通过（第 44 到 50 行的 5 步），最后按第 8 行用 `git commit` 提交。

两条约束值得单独点出：

- 第 59 行 lint 规则要求「没有 `.gitkeep` 文件」。这意味着不能靠空占位文件骗过 lint，必须写有内容的 `readme.md`（第 31 行「不能为空」）。
- 第 63 行 lint 规则要求「每个子目录都需要 `main.ts`，除非它只有 readme」。这条和第 42 行「对于骨架来说，只有 readme 的练习也可以」互为因果：骨架阶段只放 readme 就合法，一旦放了代码就必须补 `main.ts` 且超过 1 行。

重命名机制的关键点是第 69 行：用 `git mv` 而不是 `mv`，理由是保留 git 历史。改完编号后第 71 行要求重新跑 lint。

### 3.4 三个技能共同的仓库级机制

1. 目录形态统一：每个技能一个目录，目录里有 `SKILL.md`（frontmatter 加正文指令）和 `agents/openai.yaml`（Codex 界面元数据）。只有 `git-guardrails-claude-code` 多了一个 `scripts/` 目录，因为它需要交付一个真实脚本文件。
2. 都不在插件里：`.claude-plugin/plugin.json` 的 `skills` 数组不含它们（第 21 到 49 行）。
3. 都没有文档页：`AGENTS.md` 第 17 行。
4. 都不被 `scripts/link-skills.sh` 链接进本地技能目录：该脚本第 31 行的 `-not -path '*/misc/*'`。
5. 都是模型调用：见 1.5 节的判定。
6. 都受「冻结」约束：`.out-of-scope/frozen-misc-skills.md` 第 3 行。

---

## 四、原始术语直白清单

下面每条都给出术语、源文件里的原话解释（或原话出处）、以及在本批文件里的具体落点。

| 术语 | 直白说明 | 原文出处 |
| --- | --- | --- |
| misc | 目录名，中文标题写作「杂项」。存放保留但很少使用、不对外发布的技能 | `skills/misc/README.md` 第 1、3 行；`AGENTS.md` 第 5 行 |
| deprecated | 目录名，中文标题写作「已废弃」。不再使用的技能放这里，实际做法是直接删除，删除那次改动写明替代品 | `skills/deprecated/README.md` 第 1、3 行；`AGENTS.md` 第 7 行 |
| frozen（冻结） | 不再维护，针对它的 bug 报告、功能请求和 PR 一律关闭 | `.out-of-scope/frozen-misc-skills.md` 第 3 行；`SCOPE.md` 第 17 行 |
| SKILL.md | 技能本体文件，头部是 frontmatter，正文是给模型读的指令 | `AGENTS.md` 第 19 行 |
| frontmatter | 文件头部用 `---` 包围的 YAML 配置区 | `.agents/invocation.md` 第 5 行括号内原文 |
| name | frontmatter 里的技能标识名，本批三个分别是 `git-guardrails-claude-code`、`migrate-to-shoehorn`、`scaffold-exercises` | 三个 `SKILL.md` 第 2 行 |
| description | frontmatter 里的一句话说明。模型调用的技能，这段文字是给模型看的，负责触发自动调用 | `.agents/invocation.md` 第 6 行 |
| 模型调用 | 模型或用户都能触发的技能，默认情况，frontmatter 不写 `disable-model-invocation` | `.agents/invocation.md` 第 6 行 |
| 用户调用 | 只有人输入名字才能触发的技能，需要 `disable-model-invocation: true` 加 `policy.allow_implicit_invocation: false`。本批三个技能都不是这种 | `.agents/invocation.md` 第 5 行 |
| agents/openai.yaml | 技能目录里给 Codex 用的界面元数据文件，含 `interface.display_name` 和 `interface.short_description` | `.agents/invocation.md` 第 10 行 |
| harness（宿主环境） | 运行技能的 AI 工具，例如 Claude Code、Codex、Copilot | `.agents/invocation.md` 第 8 行；`AGENTS.md` 第 11 行 |
| hook（钩子） | 在工具执行前后自动运行的脚本 | `skills/misc/README.md` 第 5 行括号内原文 |
| PreToolUse | Claude Code 的 hook 事件名，在工具调用前触发 | `git-guardrails-claude-code/SKILL.md` 第 8、46 行 |
| matcher | hook 配置里的字段，值填工具名，`"Bash"` 表示只对 Bash 工具生效 | `git-guardrails-claude-code/SKILL.md` 第 48 行 |
| `$CLAUDE_PROJECT_DIR` | 项目级 hook 命令路径里用的环境变量，指向当前项目目录 | `git-guardrails-claude-code/SKILL.md` 第 52 行 |
| `.claude/settings.json` | 项目级 Claude Code 设置文件 | `git-guardrails-claude-code/SKILL.md` 第 24、41 行 |
| `~/.claude/settings.json` | 全局级 Claude Code 设置文件，对所有项目生效 | `git-guardrails-claude-code/SKILL.md` 第 24、61 行 |
| `chmod +x` | 给文件加可执行权限的命令 | `git-guardrails-claude-code/SKILL.md` 第 35 行 |
| `DANGEROUS_PATTERNS` | 脚本里存 9 条危险命令匹配模式的 bash 数组名 | `scripts/block-dangerous-git.sh` 第 6 行 |
| jq | 命令行 JSON 处理工具，脚本用它的 `-r` 参数取出 `.tool_input.command` 的裸字符串 | `scripts/block-dangerous-git.sh` 第 4 行 |
| `.tool_input.command` | hook 收到的 JSON 里存放待执行 Bash 命令的字段路径 | `scripts/block-dangerous-git.sh` 第 4 行；`SKILL.md` 第 92 行的验证输入 |
| `grep -qE` | `-q` 安静模式只看退出码，`-E` 启用扩展正则 | `scripts/block-dangerous-git.sh` 第 19 行 |
| stderr | 标准错误输出流，脚本用 `>&2` 把 BLOCKED 消息写到这里 | `scripts/block-dangerous-git.sh` 第 20 行；`SKILL.md` 第 95 行 |
| 退出码 2 | 脚本表示「拦截」的返回码；退出码 0 表示放行 | `scripts/block-dangerous-git.sh` 第 21、25 行；`SKILL.md` 第 95 行 |
| BLOCKED | 脚本拦截时输出到 stderr 的消息前缀词，原文保持英文 | `scripts/block-dangerous-git.sh` 第 20 行 |
| shoehorn | npm 包 `@total-typescript/shoehorn`，让你在测试里只传一部分数据，同时让 TypeScript 的类型检查照常通过 | `migrate-to-shoehorn/SKILL.md` 第 10、23 行 |
| `as` 类型断言 | TypeScript 语法，把一个值强行标成某个类型 | `migrate-to-shoehorn/SKILL.md` 第 3 行 |
| 双重断言 | 写法是 `as unknown as Type`，故意传错误数据时用 | `migrate-to-shoehorn/SKILL.md` 第 18、81、86 行 |
| `fromPartial()` | shoehorn 的函数，传部分数据且仍能通过类型检查 | `migrate-to-shoehorn/SKILL.md` 第 101 行 |
| `fromAny()` | shoehorn 的函数，故意传错误数据，保留自动补全 | `migrate-to-shoehorn/SKILL.md` 第 102 行 |
| `fromExact()` | shoehorn 的函数，强制要求完整对象，之后可换成 fromPartial | `migrate-to-shoehorn/SKILL.md` 第 103 行 |
| lint（静态检查） | 不运行程序就检查代码或文件是否合规。`scaffold-exercises` 的 description 里给出了这个中文括号解释 | `scaffold-exercises/SKILL.md` 第 3 行 |
| `pnpm ai-hero-cli internal lint` | 校验练习目录结构的外部命令 | `scaffold-exercises/SKILL.md` 第 8、49、54 行 |
| dash-case | 短横线命名：全小写，单词间用连字符 | `scaffold-exercises/SKILL.md` 第 15 行 |
| `problem/` | 练习的学生工作区，里面放着留给学生完成的待办项 | `scaffold-exercises/SKILL.md` 第 21 行 |
| `solution/` | 练习的参考答案实现 | `scaffold-exercises/SKILL.md` 第 22 行 |
| `explainer/` | 练习的概念讲解材料，没有待办项。搭骨架时的默认变体 | `scaffold-exercises/SKILL.md` 第 23、25 行 |
| `explainer.1/` | lint 规则里与 `problem/`、`explainer/` 并列的另一种合法子目录名 | `scaffold-exercises/SKILL.md` 第 57 行 |
| `main.ts` | 子目录里有代码时必须存在的文件，要求超过 1 行 | `scaffold-exercises/SKILL.md` 第 42、63 行 |
| `readme.md` | 每个变体子目录都必须有的文件，不能为空，不能有失效链接 | `scaffold-exercises/SKILL.md` 第 29 到 33 行 |
| `.gitkeep` | 常用来让 git 跟踪空目录的空文件。lint 规则明确不允许它存在 | `scaffold-exercises/SKILL.md` 第 59 行 |
| `git mv` | git 自带的重命名命令，保留 git 历史。技能要求用它而不是 `mv` | `scaffold-exercises/SKILL.md` 第 69、76 行 |
| plugin.json | `.claude-plugin/plugin.json`，Claude Code 插件清单，`skills` 数组列出随插件发布的技能目录 | `AGENTS.md` 第 9 行；`.claude-plugin/plugin.json` 第 21 到 49 行 |
| marketplace.json | `.claude-plugin/marketplace.json`，仓库自带的插件市场清单，Claude Code 之外的代理工具从它安装 | `AGENTS.md` 第 11 行 |
| skills.sh | 一种安装路线，命令形如 `npx skills@latest add mattpocock/skills --skill=<name>`，写出的文件归用户所有、可编辑、不自动更新 | `.agents/install-block.md` 第 18、103 到 117、121 行 |
| link-skills.sh | 仓库维护者用的开发脚本，把技能符号链接进 `~/.claude/skills` 和 `~/.agents/skills`，明确排除 `deprecated/` 和 `misc/` | `scripts/link-skills.sh` 第 16、31 行；`AGENTS.md` 第 23 行 |
| ADR | 架构决策记录，本仓库放在 `.agents/adr/` 下 | `AGENTS.md` 第 11 行括号内原文 |
| issue（问题单） | GitHub 上的问题跟踪条目 | `SCOPE.md` 第 3 行括号内原文 |
| 正式发布 | 指技能位于 `engineering/` 或 `productivity/`，随插件发布、有文档页、在顶层 README 和 plugin.json 里都有条目 | `AGENTS.md` 第 9、17 行；`.agents/adr/0002-ship-as-a-claude-code-plugin.md` 第 9 行 |

---

## 五、教程可直接取用的素材清单

1. 安装实操素材：`npx skills@latest add mattpocock/skills --skill=git-guardrails-claude-code`（格式出自 `.agents/install-block.md` 第 108 行；`--skill=` 后面的名字换成另外两个技能名同理）。同一文件第 121 行要求告诉读者「只选一种」安装路线。
2. hook 配置示例：本笔记 2.1 节里的两段 JSON，项目级与全局级各一段，出自 `skills/misc/git-guardrails-claude-code/SKILL.md` 第 43 到 79 行，可原样贴进教程。
3. hook 脚本全文：`skills/misc/git-guardrails-claude-code/scripts/block-dangerous-git.sh` 共 25 行，可整段贴出并逐行讲解，讲解顺序见本笔记 3.1 节。
4. 自测命令：`echo '{"tool_input":{"command":"git push origin main"}}' | <path-to-script>`，出自 `SKILL.md` 第 92 行。教程里要把 `<path-to-script>` 换成读者实际的脚本路径，例如 `.claude/hooks/block-dangerous-git.sh`。
5. 风险提示素材：issue #301（git 全局选项可绕过）与 #898（缺 jq 会放行）的原文标题，出自 `.out-of-scope/frozen-misc-skills.md` 第 16、18 行。
6. TypeScript 测试改造素材：`migrate-to-shoehorn/SKILL.md` 第 28 到 95 行的三组迁移前后代码，以及第 99 到 103 行的函数选择表，可整段贴出。
7. 目录结构素材：`scaffold-exercises/SKILL.md` 第 79 到 106 行的计划文本、三条 `mkdir -p` 命令和 5 个 readme 路径；本笔记 2.3 节末尾还原了完整目录树。
8. 分类定位素材：`skills/misc/README.md` 第 3 行「我留着但很少用的工具，插件里没有推广它们」，`skills/deprecated/README.md` 第 3 行「这个分类目前是空的：技能废弃后直接删除」，`.out-of-scope/frozen-misc-skills.md` 第 3 行的冻结声明。
9. 术语表素材：本笔记第四节的表格可直接作为教程附录术语表的一部分。
