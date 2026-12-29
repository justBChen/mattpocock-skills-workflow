# 中文版技能仓库迁移规范

本规范用于 `/init-zh-skills` 和 `/sync-zh-skills`，目标输出目录为 `workspace/output/mattpocock-skills-zh`（对应 `https://github.com/justBChen/mattpocock-skills-zh.git`）。

## 1. 必须保持原样、不可破坏的内容

1. **目录结构与文件名**：与上游 `mattpocock/skills` 完全一致（例如 `skills/engineering/tdd/SKILL.md`、`GLOSSARY.md`、`AGENTS.md`）。
2. **YAML Frontmatter 结构**：所有键名（`name`、`description`、`disable-model-invocation`、`allowed-tools`、`model`、`tools`）与布尔值原样保留；`name` 字段值保持原英文标识名，保证 `/技能名` 调用和技能间互调不断裂。
3. **脚本与代码**：`.sh`、`.js`、`.mjs`、`.ts` 等可执行脚本和锁文件原样复制，不修改逻辑与变量名；可执行代码围栏（`bash`、`sh`、`json`、`yaml`、`typescript` 等语言标记）里的命令、路径、环境变量、JSON 键名、代码注释原样保留，不翻译。
4. **插件与包清单**：`package.json`、`.claude-plugin/plugin.json`、`.claude-plugin/marketplace.json` 保持原有字段结构与路径引用，仅翻译面向人阅读的 `description` 说明字段。

## 2. 必须迁移为简体中文的内容

1. **所有 `SKILL.md` 及配套文档（`REFERENCE.md`、`EXAMPLES.md` 等）**：`frontmatter` 的 `description` 与正文指令全部迁移为精准、直白的简体中文，完整保留每个阶段门禁与约束，不擅自删减。
2. **仓库文档**：`README.md`、`AGENTS.md`、`GLOSSARY.md`、`SCOPE.md`、`CONTRIBUTING.md`、`docs/` 下的所有 Markdown 文档全部迁移为简体中文。
3. **中文版 `README.md` 的安装地址适配**：把安装命令里的仓库路径改为指向本中文版仓库 `justBChen/mattpocock-skills-zh`（`https://github.com/justBChen/mattpocock-skills-zh.git`），同时在顶部保留对上游原仓库 `https://github.com/mattpocock/skills`（MIT 协议）的出处说明。
4. **markdown 围栏里写入用户文件的文字模板**：围栏语言标记为 `markdown` 或 `md`、内容是技能运行时写进用户项目文件的文字模板（例如 `setup-matt-pocock-skills` 写进 `CLAUDE.md`/`AGENTS.md` 的 `## Agent skills` 块、ADR 与 GLOSSARY 格式模板、wayfinder 地图模板、teach 工作区三个 FORMAT、pr 的 Summary 模板、triage 的 Agent Brief 模板与 OUT-OF-SCOPE 示例、writing-fragments 文档模板、scaffold-exercises 练习模板），一律译为简体中文。保留不译的技术标识：标签值（`ready-for-agent` 等）、字段名（`Status:`、`Blocked by:` 等）、占位符花括号结构（`{Topic}` 等，花括号内的说明文字译中）、文件路径、命令。
5. **模板节名的引用联动**：技能正文或其他文件按节名查找这些模板产物时（例如 wayfinder 的 `SKILL.md` 找跟踪器文档里的 "Wayfinding operations" 一节），引用必须与中文模板的节名一致（改为「寻路操作」），不允许出现正文找英文节名、模板是中文节名的错位。每次迁移或同步后用 grep 全仓核对一遍此类节名引用。

## 3. 语言风格红线

严格遵守 `workflow/STYLE_RULES.md` 同一套红线：全简体中文、大白话直说、绝对禁止类比、少用不常见专业术语、严禁自己造新词。

## 4. 同步基准文件（`.zh-sync-meta.json`）

放在 `workspace/output/mattpocock-skills-zh/.zh-sync-meta.json`，仅在首次全量迁移或增量同步**全部校验通过后**才写入/更新，作为防呆锁、下游教程的前置依赖以及下次增量对比的唯一基准 Commit SHA。
