# 任务交接文档（HANDOFF）

> 本文档用于脱离本工作流，交给任意其他 AI 或人工直接接手排查、修改教程或中文版项目。

## 1. 任务背景与核心红线

- **流水线顺序**：`mattpocock/skills`（上游）→ `mattpocock-skills-zh`（中文版技能仓）→ `mattpocock-skills-tutorial`（基于中文版编写的教程仓）。
- **硬性写作与迁移红线（修改时必须继续遵守）**：
  1. 全部使用简体中文（命令、代码、路径、配置键名、技能 `name` 除外）。
  2. 大白话直说，绝对禁止使用任何类比。
  3. 尽量少用不常见专业术语，严禁自己造新词；源码原生英文词首次出现时用括号直白解释。
  4. 教程面向有 C++ 开发经验的程序员，循序渐进，兼顾使用方法与底层机制，并包含把中文版 `justBChen/mattpocock-skills-zh` 安装到 Claude Code 等 AI 工具的实操教程。

## 2. 三个子仓当前版本快照

| 子仓 | 远端地址 | 本地挂载路径 | 当前 Commit SHA | 同步基准关系 |
| :--- | :--- | :--- | :--- | :--- |
| 上游源仓 | `https://github.com/mattpocock/skills.git` | `workspace/repos/mattpocock-skills` | `<upstream_sha>` | 源头 |
| 中文版技能仓 | `https://github.com/justBChen/mattpocock-skills-zh.git` | `workspace/output/mattpocock-skills-zh` | `<zh_repo_sha>` | 已同步上游 `<zh_synced_upstream_sha>` |
| 中文教程仓 | `https://github.com/justBChen/mattpocock-skills-tutorial.git` | `workspace/output/mattpocock-skills-tutorial` | `<tut_repo_sha>` | 已基于中文版 `<tut_synced_zh_sha>` |

## 3. 中文教程章节清单与中文版源码映射

| 教程文件（相对 `workspace/output/mattpocock-skills-tutorial/`） | 章节定位 | 对应中文版源码文件（相对 `mattpocock-skills-zh/`） | 风格检查 | 审校状态 |
| :--- | :--- | :--- | :--- | :--- |
| `README.md` | 总目录与学习路线 | 全局 | 通过/待修 | 通过/待修 |

## 4. 增量同步历史记录

| 时间 (UTC) | 目标仓库 | 源旧 SHA | 源新 SHA | 产出仓 Commit SHA | 变更摘要 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `<timestamp>` | `mattpocock-skills-zh` / `mattpocock-skills-tutorial` | `首次` | `<sha>` | `<out_sha>` | 初始迁移/生成 |

## 5. 自动决策与默认假设记录

（汇总 `workspace/state/decisions.md` 的全部记录。）

## 6. 已知问题、存疑点与局限

- 列出需要人工复核的具体文件与章节；若无，写“无已知未决问题”。

## 7. 脱离工作流后的修改与复验命令

1. 修改教程后运行：`python3 workflow/scripts/check_style.py workspace/output/mattpocock-skills-tutorial/`
2. 修改中文版技能仓后运行：`python3 workflow/scripts/check_zh_skills.py`
3. 校验输出 `ALL PASSED` 后，在对应子仓提交并推送，再到工作流主仓更新子仓指针。
