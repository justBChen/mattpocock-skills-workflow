# 中文版技能仓库迁移规范

本规范用于 `/init-zh-skills` 和 `/sync-zh-skills`，目标输出目录为 `workspace/output/mattpocock-skills-zh`（对应 `https://github.com/justBChen/mattpocock-skills-zh.git`）。

## 1. 必须保持原样、不可破坏的内容

1. **目录结构与文件名**：与上游 `mattpocock/skills` 完全一致（例如 `skills/engineering/tdd/SKILL.md`、`GLOSSARY.md`、`AGENTS.md`）。
2. **YAML Frontmatter 结构**：所有键名（`name`、`description`、`disable-model-invocation`、`allowed-tools`、`model`、`tools`）与布尔值原样保留；`name` 字段值保持原英文标识名，保证 `/技能名` 调用和技能间互调不断裂。
3. **脚本与代码**：`.sh`、`.js`、`.mjs`、`.ts` 等可执行脚本和锁文件原样复制，不修改逻辑与变量名；代码块里的命令、路径、环境变量、JSON 键名原样保留。
4. **插件与包清单**：`package.json`、`.claude-plugin/plugin.json`、`.claude-plugin/marketplace.json` 保持原有字段结构与路径引用，仅翻译面向人阅读的 `description` 说明字段。

## 2. 必须迁移为简体中文的内容

1. **所有 `SKILL.md` 及配套文档（`REFERENCE.md`、`EXAMPLES.md` 等）**：`frontmatter` 的 `description` 与正文指令全部迁移为精准、直白的简体中文，完整保留每个阶段门禁与约束，不擅自删减。
2. **仓库文档**：`README.md`、`AGENTS.md`、`GLOSSARY.md`、`SCOPE.md`、`CONTRIBUTING.md`、`docs/` 下的所有 Markdown 文档全部迁移为简体中文。
3. **中文版 `README.md` 的安装地址适配**：把安装命令里的仓库路径改为指向本中文版仓库 `justBChen/mattpocock-skills-zh`（`https://github.com/justBChen/mattpocock-skills-zh.git`），同时在顶部保留对上游原仓库 `https://github.com/mattpocock/skills`（MIT 协议）的出处说明。

## 3. 语言风格红线

严格遵守 `workflow/STYLE_RULES.md` 同一套红线：全简体中文、大白话直说、绝对禁止类比、少用不常见专业术语、严禁自己造新词。

## 4. 同步基准文件（`.zh-sync-meta.json`）

放在 `workspace/output/mattpocock-skills-zh/.zh-sync-meta.json`，仅在首次全量迁移或增量同步**全部校验通过后**才写入/更新，作为防呆锁、下游教程的前置依赖以及下次增量对比的唯一基准 Commit SHA。
