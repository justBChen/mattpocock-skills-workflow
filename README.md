# mattpocock-skills-workflow

本仓库是 `mattpocock/skills` 中文版迁移与 C++ 程序员教程编写的**主控工作流仓库**，运行在 Claude Code 中，通过 3 个 Git 子仓（submodule）按严格流水线顺序驱动生产：

```text
上游 mattpocock/skills
   └──▶ (第一步) /init-zh-skills 或 /sync-zh-skills ──▶ 中文版 mattpocock-skills-zh
                                                             └──▶ (第二步) /run-tutorial 或 /sync-tutorial ──▶ 中文教程 mattpocock-skills-tutorial
```

## 3 个关联仓库与目录挂载

| 仓库 | GitHub 地址 | 本仓库挂载路径 | 角色 |
| :--- | :--- | :--- | :--- |
| 上游源仓 | `https://github.com/mattpocock/skills.git` | `workspace/repos/mattpocock-skills` | 只读上游源码 |
| 中文版技能仓 | `https://github.com/justBChen/mattpocock-skills-zh.git` | `workspace/output/mattpocock-skills-zh` | 产出仓 1（同时是教程的直接输入源） |
| 中文教程仓 | `https://github.com/justBChen/mattpocock-skills-tutorial.git` | `workspace/output/mattpocock-skills-tutorial` | 产出仓 2：基于中文版编写的 C++ 程序员教程 |

## 4 套工作流与防呆顺序

| 顺序 | 命令 | 作用 | 防呆硬锁 |
| :--- | :--- | :--- | :--- |
| 首次 1 | `/init-zh-skills` | 把上游仓库完整迁移为中文版写入 `mattpocock-skills-zh` | **仅允许完成一次**；完成后禁止重跑，只能跑 `/sync-zh-skills` |
| 首次 2 | `/run-tutorial` | 基于 `mattpocock-skills-zh` 编写入门到精通中文教程（含安装到 Claude 等 AI 工具的教程）与 `HANDOFF.md` | **必须先完成 `/init-zh-skills`**；且**仅允许完成一次**，完成后只能跑 `/sync-tutorial` |
| 增量 1 | `/sync-zh-skills` | 拉取上游新提交，按 Git 差异增量同步到 `mattpocock-skills-zh` | 未完成 `/init-zh-skills` 会被拦截 |
| 增量 2 | `/sync-tutorial` | 对比 `mattpocock-skills-zh` 的最新提交，仅更新受影响的教程章节与 `HANDOFF.md` | 未完成 `/run-tutorial` 会被拦截；若上游有新提交尚未同步到中文版，会强制拦截提醒先跑 `/sync-zh-skills` |

## 首次启动步骤

```bash
git clone https://github.com/justBChen/mattpocock-skills-workflow.git
cd mattpocock-skills-workflow
# 解压本压缩包后，用 cp -a 把全部文件（含隐藏目录 .claude 和 .gitignore）复制到当前目录
bash workflow/scripts/bootstrap.sh
git add -A && git commit -m "chore: initialize 3-submodule workflow" && git push -u origin main
claude
```

进入 `claude` 后：
1. 首次：**先运行 `/init-zh-skills`**，完成后**再运行 `/run-tutorial`**。
2. 后续上游更新：**先运行 `/sync-zh-skills`**，完成后**再运行 `/sync-tutorial`**。

更多详细操作与排错，请查看 `workflow/USAGE.md`。
