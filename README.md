# mattpocock-skills-workflow

本仓库是 `mattpocock/skills` 中文版迁移与 C++ 程序员教程编写的**主控工作流仓库**，运行在 Claude Code 中，通过 3 个 Git 子仓（submodule）把“上游源码、中文版项目、中文教程”彻底解耦。

## 3 个关联仓库与目录挂载

| 仓库 | GitHub 地址 | 本仓库挂载路径 | 角色 |
| :--- | :--- | :--- | :--- |
| 上游源仓 | `https://github.com/mattpocock/skills.git` | `workspace/repos/mattpocock-skills` | 只读上游源码 |
| 中文版技能仓 | `https://github.com/justBChen/mattpocock-skills-zh.git` | `workspace/output/mattpocock-skills-zh` | 产出仓 1：纯净的中文版 skills 项目 |
| 中文教程仓 | `https://github.com/justBChen/mattpocock-skills-tutorial.git` | `workspace/output/mattpocock-skills-tutorial` | 产出仓 2：面向 C++ 程序员的入门到精通教程 |

## 4 套工作流与防呆规则

| 命令 | 作用 | 防呆限制 |
| :--- | :--- | :--- |
| `/init-zh-skills` | 首次把上游仓库完整迁移为中文版写入 `mattpocock-skills-zh` | **仅允许完成一次**；完成后再次运行会被脚本强制拦截 |
| `/sync-zh-skills` | 拉取上游新提交，按 Git 差异增量同步到 `mattpocock-skills-zh` | 未完成首次迁移时会被脚本拦截 |
| `/run-tutorial` | 首次分析上游仓库，生成中文教程（含中文版安装到各 AI 工具的实操章节）到 `mattpocock-skills-tutorial` 并生成 `HANDOFF.md` | **仅允许完成一次**；完成后再次运行会被脚本强制拦截 |
| `/sync-tutorial` | 拉取上游新提交，只更新受影响的教程章节与 `HANDOFF.md` | 未完成首次生成时会被脚本拦截 |

## 首次启动步骤（已建好 3 个 GitHub 仓库后）

```bash
# 1. 克隆你的工作流仓库（如果还没克隆）
git clone https://github.com/justBChen/mattpocock-skills-workflow.git
cd mattpocock-skills-workflow

# 2. 把本压缩包解压后的全部文件复制到当前仓库根目录

# 3. 运行一键引导脚本：自动赋权、初始化空仓库（如有）、挂载 3 个 submodule
bash workflow/scripts/bootstrap.sh

# 4. 提交工作流基础结构并推送到 GitHub
git add -A
git commit -m "chore: initialize 3-submodule workflow"
git push -u origin main

# 5. 启动 Claude Code，按顺序执行首次初始化
claude
```

进入 Claude Code 后，推荐顺序：
1. 先运行 `/init-zh-skills`（生成中文版 skills 项目，方便教程直接核对中文版安装步骤）。
2. 再运行 `/run-tutorial`（生成面向 C++ 程序员的完整中文教程 + `HANDOFF.md`）。
3. 以后上游有更新时，只需按需运行 `/sync-zh-skills` 和 `/sync-tutorial` 做增量更新。

## 写作与中文迁移红线

- **全部简体中文**：标题、正文、目录、表格和说明全部用简体中文（仅保留命令、代码、文件路径、配置键名和 `SKILL.md` 的 `name` 字段）。
- **大白话直说，绝对禁止类比**：禁止出现任何类比表达（具体禁用词清单见 `workflow/STYLE_RULES.md`）。
- **少用不常见专业术语，严禁自己造新词**：源码自带的英文专有名词首次出现时紧跟括号用一句大白话解释。
- **循序渐进，兼顾用法与机制**：教程既讲怎么用，也讲背后怎么运作，并包含把 `justBChen/mattpocock-skills-zh` 安装到 Claude Code、Codex、GitHub Copilot、Gemini CLI 等 AI 工具的具体教程。
- **支持 `/clear` 与 `/compact` 断点续作**：所有进度存盘在 `workspace/state/`，由 `PreCompact` 和 `SessionStart` Hook 自动守护。

更多详细操作、跨电脑协作和排错方法，请查看 `workflow/USAGE.md`。
