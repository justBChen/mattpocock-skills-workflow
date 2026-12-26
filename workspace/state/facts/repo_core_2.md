# repo_core_2 事实笔记：开发脚本、issue 模板、范围外决策记录

分析仓库根目录：`workspace/output/mattpocock-skills-zh`（下文所有路径均相对此目录）。
本批覆盖：`scripts/` 下 4 个脚本、`.github/ISSUE_TEMPLATE/` 下 3 个文件、`.out-of-scope/` 下全部文件。
实测数量说明：任务描述写 `.out-of-scope/` 有 12 个文件，实际目录里只有 11 个 `.md` 文件（已用文件模式匹配确认），本笔记覆盖全部 11 个。

## 一、模块定位与入口

1. `scripts/` 是仓库维护者用的开发脚本目录，共 4 个文件，不属于技能内容，不随技能安装分发：
   - `scripts/check-frontmatter.mjs`：Node 脚本，校验所有 `SKILL.md` 文件头部配置区能否被 YAML 解析器正确解析。
   - `scripts/link-skills.sh`：bash 脚本，把仓库里的技能以符号链接（symlink，指一个指向另一个文件或目录的链接条目）方式装进本机 AI 工具的技能目录。脚本开头注释明确写它是开发专用脚本，不是受支持的安装器，对它的修改请求不会被接受（`scripts/link-skills.sh` 第 4 到 6 行）。
   - `scripts/list-skills.sh`：bash 脚本，列出仓库里全部 `SKILL.md` 的路径。
   - `scripts/sync-plugin-version.mjs`：Node 脚本，把 `package.json` 的版本号复制到插件清单文件里。
2. 脚本的调用入口在 `package.json` 的 `scripts` 字段（`package.json` 第 11 到 16 行）：
   - `"version": "changeset version && node scripts/sync-plugin-version.mjs"`
   - `"check-plugin-version": "node scripts/sync-plugin-version.mjs --check"`
   - `"check-frontmatter": "node scripts/check-frontmatter.mjs"`
   - `"changeset": "changeset"`
3. `.github/ISSUE_TEMPLATE/` 是 GitHub 的 issue 表单模板目录，用户在 GitHub 上点 New issue 时看到的就是这三个文件定义的界面：
   - `bug.yml`：报 bug 的表单。
   - `idea.yml`：给现有技能提改动建议的表单。
   - `config.yml`：模板选择页的配置，决定能不能开空白 issue、附带哪些外部链接。
4. `.out-of-scope/` 是范围外决策记录目录，11 个中文 markdown 文件，每个文件回答同一个问题：某类提议为什么被这个仓库拒绝。它被 `idea.yml` 表单和 `config.yml` 里的 SCOPE.md 链接直接引用，提 issue 前会被引导来读（`.github/ISSUE_TEMPLATE/idea.yml` 第 11 行、`.github/ISSUE_TEMPLATE/config.yml` 第 12 到 14 行）。
5. 本仓库内没有 `.github/workflows/` 目录（已用文件模式匹配确认为空），所以持续集成（CI）里对这些脚本的调用点在本仓库看不到，只能看到 `package.json` 的 npm 脚本入口和文档里的描述。

## 二、具体用法

以下命令都可在仓库根目录直接执行。

1. 校验全部技能文件的头部配置区：
   ```
   npm run check-frontmatter
   ```
   等价于 `node scripts/check-frontmatter.mjs`（`package.json` 第 15 行）。全部通过时打印 `All SKILL.md frontmatter parses.`，退出码 0；有任何一条失败时把所有失败原因打到标准错误输出，退出码 1（`scripts/check-frontmatter.mjs` 第 40 到 47 行）。
2. 本地开发时把技能链接到本机 AI 工具：
   ```
   bash scripts/link-skills.sh
   ```
   目标路径写死在脚本第 16 行：
   ```
   DESTS=("$HOME/.claude/skills" "$HOME/.agents/skills")
   ```
   脚本注释（第 10 到 11 行）说明这两个目录分别对应：`~/.claude/skills` 给 Claude Code 用，`~/.agents/skills` 给 Codex 及其他兼容 Agent Skills 规范的工具用。链接建好后，之后只需在仓库里执行 `git pull`，装好的技能就跟着更新，因为每个条目都是指回仓库的符号链接（第 12 到 13 行注释）。
3. 列出仓库里全部技能文件：
   ```
   bash scripts/list-skills.sh
   ```
4. 发版时同步插件版本号：
   ```
   npm run version
   ```
   实际执行 `changeset version && node scripts/sync-plugin-version.mjs`（`package.json` 第 13 行），即 changeset（一个管理版本号和变更日志的工具）先生成新版本号，紧接着本脚本把新版本号复制进插件清单。
5. 只检查版本号是否一致、不写任何文件：
   ```
   npm run check-plugin-version
   ```
   实际执行 `node scripts/sync-plugin-version.mjs --check`（`package.json` 第 14 行）。发现不一致时打印每个文件的当前版本和 `package.json` 的版本，并提示运行 `node scripts/sync-plugin-version.mjs`，退出码 1（`scripts/sync-plugin-version.mjs` 第 32 到 38、52 行）。
6. 运行前提：`check-frontmatter.mjs` 依赖 `yaml` 这个 npm 包，它在 `package.json` 的 `devDependencies` 里（`"yaml": "^2.9.1"`，第 20 行），所以要先执行过 `npm install`。仓库锁定包管理器为 `"packageManager": "npm@10.9.4"`（第 22 行）。当前仓库版本是 `"version": "1.3.2"`（第 3 行）。

## 三、内部机制

### 1. check-frontmatter.mjs：技能文件头部校验

来源：`scripts/check-frontmatter.mjs`（全文 47 行）。

- 校验对象：仓库根下 `skills/` 目录里所有名为 `SKILL.md` 的文件。扫描用生成器函数 `skillFiles` 递归遍历子目录，目录就继续深入，文件名等于 `SKILL.md` 就产出（第 10 到 16 行、第 20 行）。不做任何目录排除，`deprecated/`、`misc/`、`in-progress/` 里的技能同样被校验。
- 解析器选择：文件头两行注释写明动机，用 `yaml` 包解析，因为这是 `skills` 安装器（指 skills.sh 的安装程序）使用的同一个解析器，"一个会在安装时被跳过的技能，会先在这里失败"（第 1 到 2 行、第 6 行）。
- frontmatter（文件头部用 `---` 包围的 YAML 配置区）提取：用正则 `/^---\r?\n([\s\S]*?)\r?\n---/` 从文件开头匹配第一个 `---` 块（第 22 行）。匹配不到就记一条 "no frontmatter block" 失败（第 23 到 26 行）。
- 解析规则：`parseDocument(match[1], { strict: true, uniqueKeys: true })`，即严格模式且禁止重复键（第 27 行）。解析出错就取第一条错误信息的首行记为失败（第 28 到 31 行）。
- 字段规则：只检查两个字段，`name` 和 `description`，要求是字符串且去掉首尾空白后非空，否则记 "missing \`字段名\`"（第 33 到 37 行）。其他 frontmatter 字段一概不查。
- 退出码约定：失败数大于 0 时，把全部失败按行拼接打到标准错误，再打一条汇总提示（内容是"值里含冒号加空格、或以 YAML 指示字符开头时要加引号"），`process.exit(1)`；全部通过打印成功语并自然结束（退出码 0）（第 40 到 47 行）。
- 谁在什么时机调用：`package.json` 里的 npm 脚本 `check-frontmatter`（第 15 行）。仓库内没有 workflows 目录，看不到 CI 调用点。这条校验对应的真实事故记录在 `CHANGELOG.md` 第 83 行：issue #905 里，清除破折号时留下的未加引号的"冒号加空格"让 6 个技能的 frontmatter 块变成无效 YAML，导致 skills.sh 在发现阶段跳过全部 6 个技能，无法通过 `npx skills` 列出或安装，修复是 PR #911 给 `description` 加引号。

### 2. link-skills.sh：本地开发安装

来源：`scripts/link-skills.sh`（全文 62 行）。

- 严格模式：第 2 行 `set -euo pipefail`，任一命令失败、用到未定义变量、管道中段失败都会让脚本立刻退出。
- 仓库根定位：第 15 行 `REPO="$(cd "$(dirname "$0")/.." && pwd)"`，即脚本所在目录的上一级。
- 技能收集：第 27 到 31 行用 `find "$REPO/skills" -name SKILL.md -not -path '*/node_modules/*' -not -path '*/deprecated/*' -not -path '*/misc/*' -print0` 找出全部技能文件，取每个文件所在目录作为技能源目录。排除规则：`node_modules`、`deprecated/`（已退役）、`misc/`（保留但不推广）都不链接；注释（第 18 到 24 行）明确 `in-progress/` 仍然链接，理由是它有意公开、征求反馈，本地安装正是反馈环节发生的地方。
- 自链接保护：第 33 到 46 行，对每个目标目录先检查它本身是不是一个符号链接、且解析后落在本仓库内部；是的话打印错误并 `exit 1`，防止把每个技能的链接写回仓库自己的 `skills/` 树里污染工作副本。错误信息提示先删掉该链接再重跑，脚本会把它重建为真实目录。
- 链接动作：第 48 行 `mkdir -p "$DEST"` 确保目标目录存在；第 55 到 57 行，若目标位置已存在同名条目且不是符号链接（是真实目录或文件），先 `rm -rf` 删掉；第 59 行 `ln -sfn "$src" "$target"` 建立或覆盖符号链接。每链接一个技能打印一行日志，内容依次是 linked、技能名、源目录、目标目录（第 60 行，技能名与源目录之间用大于号加连字符的两字符组合连接）。
- 最终效果：`~/.claude/skills/<技能名>` 和 `~/.agents/skills/<技能名>` 各有一个符号链接，指向 `<仓库>/skills/<分类>/<技能名>` 目录。

### 3. list-skills.sh：技能清单

来源：`scripts/list-skills.sh`（全文 7 行）。

- 核心就一行（第 7 行）：
  ```
  find . -name SKILL.md -not -path '*/node_modules/*' | sed 's|^\./||' | sort
  ```
- 行为：先 `cd` 到仓库根（第 4 到 6 行），然后从当前目录递归找所有 `SKILL.md`，只排除 `node_modules`，用 `sed` 去掉开头的 `./` 前缀，最后按字典序排序输出。
- 输出内容：每行一个 `SKILL.md` 的相对路径，例如 `skills/engineering/code-review/SKILL.md` 这种形式。与 `link-skills.sh` 不同，它不排除 `deprecated/`、`misc/`、`in-progress/`，是全量清单。

### 4. sync-plugin-version.mjs：插件版本号同步

来源：`scripts/sync-plugin-version.mjs`（全文 52 行）。

- 同步的两处目标（第 15 到 18 行）：
  - `.claude-plugin/plugin.json` 里的顶层 `version` 字段（读取方式 `json.version`）。
  - `.claude-plugin/marketplace.json` 里 `plugins` 数组第一个条目的 `version` 字段（读取方式 `json.plugins[0].version`）。
  版本号的唯一来源是 `package.json` 的 `version` 字段（第 13 行）。
- 默认模式（写入）：对每个目标文件，先用正则 `("version"\s*:\s*")[^"]*(")` 只替换文件里第一个 version 行的值，注释（第 40 行）说明这样做是为了保持 JSON 的键顺序和原有格式不变；替换后重新解析并核对读出的版本，核对不上就报错 `process.exit(1)`（第 43 到 46 行）；核对通过才 `writeFileSync` 写回（第 48 行）。版本已一致时跳过并打印 already in sync（第 27 到 30 行）。
- 检查模式：命令行带 `--check` 时（第 12 行），不写任何文件，只对比；有任一目标不一致就把 `failed` 置真，循环结束后 `process.exit(1)`（第 32 到 38、52 行）。
- 运行时机（文件头注释第 2 到 5 行加仓库文档）：
  - `package.json` 第 13 行把它挂在 `npm run version` 里，紧跟在 `changeset version` 之后执行，即每次发版自动跑。
  - `.agents/install-block.md` 第 9 行写明：Release 工作流会运行 `npm run version`，该命令从 `package.json` 复制版本号字段，所以标题为 "chore: version skills" 的 PR 合并后用户就能拿到新版本；各托管路线只在 `plugin.json` 里的 `version` 变化时才重新安装。
  - `.agents/adr/0002-ship-as-a-claude-code-plugin.md` 第 53 行记录：`npm run version` 已经在通过运行本脚本维护版本不变式，并说明 `marketplace.json` 顶层没有 `version` 字段（脚本读的是 `plugins[0].version`，是插件条目的字段，不是顶层字段）。

### 5. .github/ISSUE_TEMPLATE 三个文件

来源：`.github/ISSUE_TEMPLATE/config.yml`、`bug.yml`、`idea.yml`。GitHub issue 表单用 YAML 定义，`body` 数组里每个条目是一个表单控件，`type` 决定控件种类（`markdown` 是说明文字、`input` 是单行输入、`textarea` 是多行输入、`checkboxes` 是复选框），`validations.required: true` 表示必填。

- `config.yml`（模板选择页配置，共 15 行）：
  - `blank_issues_enabled: false`（第 1 行）：禁止开不带模板的空白 issue。
  - `contact_links` 四条外链（第 2 到 14 行）：
    1. 提问类去 GitHub Discussions 的 Q&A 分类，说明写着 issue 只收 bug 和对现有技能的改动。
    2. 新技能点子或想捐赠技能，去 Discussions 的 Ideas 分类，说明写着新技能不以 issue 形式开始。
    3. 对其他宿主环境（harness，指运行技能的 AI 工具）或问题跟踪器的支持请求，也去 Ideas 分类，说明提示先读范围外笔记，多数跟踪器已被排除。
    4. "我的请求是否超出范围"，链接到仓库根的 `SCOPE.md`，说明写着那里是所有 issue 必须达到的门槛和已决定不接的请求清单。
- `bug.yml`（bug 表单，共 63 行）：
  - 头部声明：`name: Bug`，描述是"某个技能在真实会话里做错了事，一个 issue 只报一个 bug"，自动打标签 `[bug, needs-triage]`（第 1 到 3 行）。
  - 开头 markdown 说明（第 5 到 10 行）：要求内容简短、复现步骤放最前；如果 issue 是代理代写的，发布前先裁剪到只剩复现；`skills/misc/` 的 bug 不修（链接到 `.out-of-scope/frozen-misc-skills.md`）；`npx skills` 安装器本身的问题应报给 skills.sh。
  - 表单字段（全部必填）：`skill`（哪个技能，示例 `to-tickets`、`grilling`）、`version`（插件版本号或安装时的 commit SHA，占位符示例 `1.3.1, or 4588b32`，说明里写很多 bug 在 main 分支上已修复）、`harness`（宿主环境及版本，示例 Claude Code 2.3.1、Codex CLI 0.40、Cursor，要求写明安装方式是插件还是 skills.sh）、`model`（模型及推理力度，示例 Opus、high effort，还要写事发时上下文大约有多满）、`what-happened`（能展示 bug 的最小步骤加技能实际做了什么，粘贴会话相关部分）、`expected`（技能本该做什么，以及 SKILL.md 里哪一行这么规定）。
  - 复选框 `checks`（两项都必选）：本 issue 只讲一个问题；已搜索过开启和关闭的 issue 确认无重复。
- `idea.yml`（改动建议表单，共 46 行）：
  - 头部声明：`name: Idea or feedback`，描述是"对现有技能的改动，必须基于你亲眼看到的失败，一个 issue 只提一个改动"，自动打标签 `[enhancement, needs-triage]`（第 1 到 3 行）。
  - 开头 markdown 说明（第 5 到 13 行）：本仓库是精选维护的，一个点子只有同时过 `SCOPE.md` 的两道门槛才会保持开启：第一，观察到的失败，描述的是真实会话里出的问题，不是假想的改进；第二，符合理念，不命中 `.out-of-scope/` 里任何一条，不是加配置选项，不是宿主环境特定分支，不是个人工作流微调。明确写"新技能不接受，`misc/` 技能已冻结"。
  - 复选框 `read-scope`（三项都必选）：已读 `SCOPE.md` 并查过 `.out-of-scope/`，本请求两者都不覆盖；本 issue 只讲一个问题；已搜索重复。
  - 表单字段（全部必填）：`skill`（要改哪个现有技能）、`observed`（技能表现不足的真实会话：你跑了什么、它做了什么、为什么这是问题，要含宿主环境和模型）、`change`（能修复问题的最小改动，只描述，不要粘贴整份重写后的 SKILL.md）。

### 6. .out-of-scope/ 全部 11 个文件的范围决策

每个文件的结构相同：标题写明被排除的提议类别，"为什么这在收录范围之外"一节给理由，"过往请求"一节列出被这条规则关闭的真实 issue 编号。以下按文件逐个概括。

1. `doc-landing-flow.md`（文档与代码的提交时序）：技能不规定 `GLOSSARY.md` 改动或 ADR（架构决策记录）相对其描述的代码何时提交；"决策压到代码落地后再提交""给 ADR 加 proposed/accepted 状态和升级步骤""交付前把计划文档放别处"都被排除。理由：这是用户自管的流程，各团队做法差别很大（有的要求 ADR 先进主干、有的随开发分支提交、有的完全不进仓库），技能里写死一条只适配一种流程；技能负责把文档写出来，提交到哪里、何时提交由用户的分支策略、评审流程或自己的 `CLAUDE.md` / `AGENTS.md` 决定。过往请求：#299。
2. `frozen-misc-skills.md`（对 misc 技能的修改）：`skills/misc/` 下的技能（`git-guardrails-claude-code`、`migrate-to-shoehorn`、`scaffold-exercises` 及以后放进该目录的任何技能）已冻结，针对它们的 bug 报告、功能请求和 PR 一律关闭。理由：它们不是正式发布技能，不随 Claude Code 插件发布、没有文档页、维护者自己不日常使用，无法判断修复对错也无法发现修复弄坏了别的东西；按正式标准维护的成本和正式技能一样，使用量却只有零头。留在仓库不维护是因为有人按现状还能用；不管用就用 skills.sh 安装后改自己那份副本。若某技能被移回 `engineering/` 或 `productivity/` 正式发布，从那时起重新回到收录范围。过往请求：#14、#301、#465、#898。
3. `grilling-question-metadata.md`（给拷问问题附加元数据）：拷问（grilling）问题只带三样东西，标题、正文、推荐答案；给问题加影响程度、范围、可逆性、优先级，或加代理对推荐答案的信心（图标、标签、分数）都被排除。理由：每轮问题是一小列供人阅读并回答的决定，附元数据会让每轮变长、多一件要权衡的事，而且代理自己对影响或信心的猜测并不比它的推荐答案更可靠；某个决定更重要时应在问题正文里写出原因。想按重要性排序就直接开口问（"这些里面哪些难以撤销？""你有多大把握？"），或在自己的 `CLAUDE.md` / `AGENTS.md` 里写一行让它长期生效。过往请求：#1386、#1430。
4. `harness-name-collisions.md`（为避开宿主环境内置命令而改名）：宿主环境自带同名内置命令或技能（`/prototype`、`/research`、`/code-review` 等）时，仓库不会因此给技能改名，也不加别名。理由：宿主环境一直在新增内置命令且各家自己定名字，追着改名等于在 Claude Code、Copilot、Devin 之间追赶移动目标，且每次改名破坏用户习惯和技能间的全部互相引用；两个同名条目如何取舍是宿主环境的行为，无论选中哪个，技能文本本身都是对的。给出的解决办法：Claude Code 里在 `~/.claude/settings.json` 设 `"disableBundledSkills": true` 关掉内置技能；或用插件命名空间显式调用，文中示例为 `/mattpocock-skills:research` 和 `/mattpocock-skills:code-review`；skills.sh 安装的用户改自己副本的目录名和 `name:` 字段；宿主环境完全无法调用带命名空间技能时，报给该宿主环境。过往请求：#423、#483、#857、#1019、#1037。
5. `lazy-load-writing-for-agents.md`（延迟加载 writing-for-agents）：`retro` 技能每次运行都加载 `writing-for-agents`，把加载推迟到真正要编辑技能文件、`AGENTS.md`/`CLAUDE.md` 或文档那一刻的提议被排除。理由：`writing-for-agents` 不只是风格指南，它定义了什么是无实效指令（no-op，指对模型行为没有实际影响的语句）、什么是好技能，而 `retro` 在写出任何东西之前就要用这些定义评审它读到的引导文件（steering files，指 CLAUDE.md、AGENTS.md 这类给代理定方向的文件）；只读文件、只出报告的 retro 同样需要它；延迟加载会让评审 No-ops 和 Skills 类候选项时没有评判标准。过往请求：#1238（已关闭）。
6. `mainstream-issue-trackers-only.md`（问题跟踪器只支持三家）：`setup-matt-pocock-skills` 只为三种问题跟踪器提供一等支持，每种对应 `skills/engineering/setup-matt-pocock-skills/` 下的一个种子模板：GitHub（`issue-tracker-github.md`，走 `gh` 命令行）、GitLab（`issue-tracker-gitlab.md`，走 `glab` 命令行）、本地 markdown（`issue-tracker-local.md`，`.scratch/` 下的文件）。为 Jira、Linear、Azure DevOps、Trello、YouTrack 及各种新跟踪器加一等后端的请求都被排除。理由：每个后端把一套命令行接口形态（命令、参数、输出解析）硬编码进技能，是永久维护面，要随该工具命令行演进保持可用并持续与 `/to-spec`、`/to-tickets`、`/triage` 一起测试；维护者只用 GitHub，那是唯一能真正保持正确的后端；GitLab 接口形态与 GitHub 足够接近可顺带支持；本地 markdown 不需要命令行工具；流行程度改变不了成本归属（Jira 有官方命令行 `acli` 也不给模板）。其他跟踪器走 setup 技能里的 Other 选项：用户用一段话描述工作流，技能以文字形式记录进 `docs/agents/issue-tracker.md`，该文件归用户所有。过往请求：#99、#258、#1137。
7. `native-question-tool.md`（用宿主环境原生提问工具拷问）：拷问会话（`/grilling`、`/grill-me`、`/grill-with-docs` 及其他技能内嵌的拷问环节）用纯聊天文本提问；改走宿主环境内置提问界面（Claude Code 的 `AskUserQuestion`、某宿主的提问工具、结构化或批量问卷模式）的请求都被排除。理由：这些技能是不绑定宿主环境的文本，在 Claude Code、Codex、Copilot、Cursor 及 skills.sh 能装进的任何工具里运行，各家提问工具不一样或根本没有，点名某一家要么给每个拷问技能加宿主特定分支逻辑，要么做出只在一处能用的技能；结构化选择控件会推动模型出带预设答案的选择题，与拷问要开放式问题、由用户用自己的话回答、一次解决决策树一个分支的目的正好相反；维护者试过 `AskUserQuestion` 界面，不想放进这些技能。个人偏好可写进自己的 `CLAUDE.md` / `AGENTS.md`（文中给的示例语句是 "when grilling, ask via AskUserQuestion"）。过往请求：#19、#643、#840、#1107、#1152。
8. `new-skills.md`（新技能的提案与贡献）：仓库不接受新技能的提案或贡献，包括带着现成分支或分支仓库（fork）前来的贡献。理由：这份目录是维护者每天使用的技能集合，有意保持精简；每个技能都是永久维护面，要和其他技能、文档页、`ask-matt` 的路由地图、插件清单保持同步；技能越短越少，保持正确的成本越低。判断规则：一个行为能用现有技能组合出来就不新建技能；多数提案是用 grilling、`to-spec`、`to-tickets`、`implement` 等技能拼出的具体工作流，这种组合应放进用户自己的提示词或自己的技能里。欢迎用户自己发布技能，skills.sh 让这件事很简单且本仓库不需要感知。此条只针对新技能；现有技能的具体失败按 `SCOPE.md` 标准评判。过往请求：#101、#414、#727、#1051、#1166。
9. `question-limits.md`（拷问问题数量硬上限）：`/grill-me` 及其他技能内嵌的拷问环节不强制问题数量上限；增加可配置上限或硬性封顶的请求被排除。理由：拷问有意不设终点，意义是一直挖到决策树每个分支都有答案，有的计划三个问题就够、有的需要五十个；固定上限要么在难题上切断有用探索，要么在简单题上显得武断。已有的正确出口：用户随时可中止会话接受计划当前状态；用户可直接叫模型收尾、给总结、继续推进，因为设计好的控制方式是自然语言引导，不是数量限制。硬上限还会混淆两种失败模式：计划确实有太多没说清的地方导致问得多（预期行为），与模型问重复或低价值问题（提示词质量问题，修复该落在技能提示词里而不是计数器里）。过往请求：#44（"Codex 刚刚问了我 200 个问题"）。
10. `setup-skill-verify-mode.md`（setup 技能的校验检查模式）：不会为 `setup-matt-pocock-skills` 增加专门的校验/检查模式或单独的校验技能。理由：第二个技能或 `--verify` 参数的作用是检查 `docs/agents/*.md` 产物是否仍符合种子模板格式，这与现有 setup 技能已在对话里承担的工作重复；预期工作流是运行 `/setup-matt-pocock-skills` 后直接叫它核验当前设置，技能由提示词驱动，使用者可把它限定为只做一遍核查（文中示例说法："不要重写任何文件，只把我现有的文件对照当前种子模板检查，报告不一致的地方"），不需要单独代码路径；加参数或配套技能会把一个能用自然语言入口表达的功能拆成两个界面；配置管理保持在单个技能里还能避免种子模板演进时两个技能互相脱节。过往请求：#106。
11. `subagent-recursion.md`（防范子代理递归调用技能）：技能不针对子代理（subagent，由技能派生出来独立干活的代理）递归调用技能或再派生嵌套代理添加防护措施；加叶子代理指令、加嵌套深度限制、加"不要再调用本技能"语句的请求都被排除。理由：阻止子代理无限循环是宿主环境的职责，宿主环境决定子代理能触达哪些工具和技能、嵌套能到多深，在那里设限制一次对全部技能生效；写进某个技能正文的防护语句只覆盖那一个技能，每次运行多耗 token，且最终取决于模型愿不愿意遵守。子代理出现无限制递归或扩散时，报告给宿主环境。过往请求：#530、#573（关联 PR #1186 已关闭）。

## 四、原始术语直白清单

以下术语全部出自本批分析的源文件，解释按源文件原文含义直白转述。

| 术语 | 直白解释 | 出处 |
| --- | --- | --- |
| frontmatter | 文件头部用 `---` 包围的 YAML 配置区，技能的 `name`、`description` 等字段写在这里 | `scripts/check-frontmatter.mjs`；`.agents/invocation.md` 第 5 行 |
| SKILL.md | 每个技能目录下的主文件，技能的全部指令正文 | `scripts/check-frontmatter.mjs` 第 14 行 |
| harness（宿主环境） | 运行技能的 AI 工具，例如 Claude Code、Codex、Copilot、Cursor、Devin | `.out-of-scope/harness-name-collisions.md` 第 3 行；`.out-of-scope/native-question-tool.md` 第 3 行 |
| symlink（符号链接） | 指向另一个文件或目录的链接条目，`link-skills.sh` 用它把仓库技能装进本机工具目录 | `scripts/link-skills.sh` 第 12 行 |
| Agent Skills | 一套技能目录规范，兼容它的工具从 `~/.agents/skills` 读技能 | `scripts/link-skills.sh` 第 11 行注释 |
| changeset | 管理版本号和变更日志的工具，`changeset version` 命令生成新版本号 | `package.json` 第 13、18 到 19 行 |
| plugin.json | `.claude-plugin/plugin.json`，Claude Code 插件清单，其 `version` 字段变化时各托管路线才重新安装 | `scripts/sync-plugin-version.mjs` 第 16 行；`.agents/install-block.md` 第 9 行 |
| marketplace.json | `.claude-plugin/marketplace.json`，仓库自带的插件市场清单，脚本改其 `plugins[0].version` | `scripts/sync-plugin-version.mjs` 第 17 行 |
| skills.sh / `npx skills` | 第三方技能安装器及其命令，安装时用它自己的 YAML 解析器读 frontmatter，解析失败的技能会在发现阶段被跳过 | `scripts/check-frontmatter.mjs` 第 1 到 2 行；`CHANGELOG.md` 第 83 行；`.github/ISSUE_TEMPLATE/bug.yml` 第 10 行 |
| no-op（无实效指令） | 对模型行为没有实际影响的语句 | `.out-of-scope/lazy-load-writing-for-agents.md` 第 7 行 |
| steering files（引导文件） | CLAUDE.md、AGENTS.md 这类给代理定方向的文件 | `.out-of-scope/lazy-load-writing-for-agents.md` 第 7 行 |
| subagent（子代理） | 由技能派生出来独立干活的代理 | `.out-of-scope/subagent-recursion.md` 第 3 行 |
| ADR（架构决策记录） | 记录一项架构决策及其理由的文档 | `.out-of-scope/doc-landing-flow.md` 第 3 行 |
| 种子模板 | `skills/engineering/setup-matt-pocock-skills/` 下预置的问题跟踪器等配置模板文件，setup 技能按它生成用户仓库里的 `docs/agents/*.md` | `.out-of-scope/mainstream-issue-trackers-only.md` 第 3 到 7 行 |
| `disableBundledSkills` | Claude Code 的 `~/.claude/settings.json` 配置键，设为 true 时关掉内置技能，解决技能重名 | `.out-of-scope/harness-name-collisions.md` 第 11 行 |
| `AskUserQuestion` | Claude Code 内置的结构化提问工具，本仓库的拷问技能明确不使用它 | `.out-of-scope/native-question-tool.md` 第 3 行 |
| needs-triage | issue 自动标签，表示等待维护者分诊 | `.github/ISSUE_TEMPLATE/bug.yml` 第 3 行；`idea.yml` 第 3 行 |
| SCOPE.md | 仓库根的范围文件，写明所有 issue 必须达到的门槛和已决定不接的请求 | `.github/ISSUE_TEMPLATE/config.yml` 第 13 行 |
| deprecated / misc / in-progress | `skills/` 下三个非正式分类：已退役、保留但不推广（已冻结）、开发中公开征求反馈；链接脚本跳过前两者、保留后者 | `scripts/link-skills.sh` 第 18 到 24、31 行 |
| OOTB（开箱） | 不装任何东西直接可用 | `.out-of-scope/native-question-tool.md` 第 18 行 |

## 五、可直接进教程的命令素材汇总

```
npm install                        # 装 devDependencies（yaml、changeset 命令行），check-frontmatter 依赖 yaml 包
npm run check-frontmatter          # 校验全部 SKILL.md 头部配置区，失败退出码 1
node scripts/check-frontmatter.mjs # 同上的直接调用方式
bash scripts/link-skills.sh        # 把技能符号链接到 ~/.claude/skills 和 ~/.agents/skills（开发专用，非受支持安装器）
bash scripts/list-skills.sh        # 按字典序列出全部 SKILL.md 相对路径
npm run version                    # changeset version 后自动同步插件版本号（发版流程用）
npm run check-plugin-version       # 只检查三处版本号是否一致，不写文件
node scripts/sync-plugin-version.mjs --check   # 同上的直接调用方式
git pull                           # 用 link-skills.sh 装好后，更新技能只需在仓库里执行这一条
```

教程注意点（均有出处）：
1. `link-skills.sh` 是维护者本地开发用脚本，不是给最终用户的安装方式，脚本注释明说对它的修改请求不会被接受（`scripts/link-skills.sh` 第 4 到 6 行）；教程里介绍安装时应以插件或 skills.sh 路线为主（`.agents/install-block.md` 第 9 行），`link-skills.sh` 只作为"改技能源码时如何边改边测"的开发流程介绍。
2. frontmatter 里值含"冒号加空格"或以 YAML 指示字符开头时必须加引号，否则 skills.sh 安装器会静默跳过整个技能，这是仓库真实踩过的坑（`scripts/check-frontmatter.mjs` 第 43 行提示语；`CHANGELOG.md` 第 83 行的 #905 事故记录）。
3. 版本号共三处：`package.json` 的 `version` 是源头，`.claude-plugin/plugin.json` 顶层 `version` 和 `.claude-plugin/marketplace.json` 的 `plugins[0].version` 由脚本同步（`scripts/sync-plugin-version.mjs` 第 13 到 18 行）。
4. 给这个仓库提 issue 的门槛：必须有真实会话里观察到的失败，且先读 `SCOPE.md` 和 `.out-of-scope/`；新技能、`misc/` 技能修复、问题数量上限、原生提问工具、子代理递归防护等 11 类请求已被明确排除（`.github/ISSUE_TEMPLATE/idea.yml` 第 8 到 13 行；`.out-of-scope/` 全部 11 个文件）。
