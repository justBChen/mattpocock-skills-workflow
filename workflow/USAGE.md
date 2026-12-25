# 详细使用与维护手册

## 一、首次初始化工作流仓库（仅执行一次）

前提：你已经在 GitHub 上建好了以下 3 个仓库：
- `https://github.com/justBChen/mattpocock-skills-workflow.git`
- `https://github.com/justBChen/mattpocock-skills-zh.git`
- `https://github.com/justBChen/mattpocock-skills-tutorial.git`

在本地执行：

```bash
git clone https://github.com/justBChen/mattpocock-skills-workflow.git
cd mattpocock-skills-workflow

# 把本压缩包解压后的全部文件复制到当前目录后运行：
bash workflow/scripts/bootstrap.sh
```

`bootstrap.sh` 会自动完成：
1. 给 `workflow/scripts/*.sh`、`workflow/scripts/*.py`、`.claude/hooks/*.sh` 加上可执行权限。
2. 检查你的两个产出仓库是否为空仓库（0 次提交）。如果是空的，自动推送一个初始 `README.md` 到 `main` 分支，确保 `git submodule add` 不会因为空仓库报错。
3. 自动把 3 个仓库注册为标准 Git Submodule：
   - `workspace/repos/mattpocock-skills`
   - `workspace/output/mattpocock-skills-zh`
   - `workspace/output/mattpocock-skills-tutorial`
4. 运行一次 `reinject_context.sh` 自检。

完成后把工作流仓库推上 GitHub：
```bash
git add -A
git commit -m "chore: bootstrap 3-submodule workflow"
git push -u origin main
```

## 二、在其他电脑上拉取并继续使用

```bash
git clone --recurse-submodules https://github.com/justBChen/mattpocock-skills-workflow.git
cd mattpocock-skills-workflow
chmod +x workflow/scripts/*.sh workflow/scripts/*.py .claude/hooks/*.sh
claude
```

因为 `workspace/state/`（4 个状态 JSON、事实笔记、决策记录）会跟随工作流仓同步，你在新电脑上可以直接接着之前的进度继续，也可以直接执行增量同步。

## 三、4 套工作流日常用法

### 1. 首次迁移中文版技能仓：`/init-zh-skills`
- 仅在首次执行。
- 流程：防呆检查 → 盘点上游文件 → 原样复制脚本/配置 → `zh-translator` 分批迁移文档与 `SKILL.md` → `check_zh_skills.py` 全量校验 → 写入 `.zh-sync-meta.json` → 提交并尝试推送 `mattpocock-skills-zh` → 更新工作流仓指针与 `HANDOFF.md`。

### 2. 首次生成中文教程：`/run-tutorial`
- 仅在首次执行（推荐在 `/init-zh-skills` 之后跑）。
- 流程：防呆检查 → 盘点上游文件 → `repo-reader` 分批提取源码事实 → 规划 5 层递进大纲（包含把 `justBChen/mattpocock-skills-zh` 安装到 Claude Code 等 AI 工具的章节）→ 逐章编写并通过 `check_style.py` 与 `tutorial-reviewer` 审校 → 写入 `.tutorial-sync-meta.json` → 提交并尝试推送 `mattpocock-skills-tutorial` → 更新工作流仓指针与 `HANDOFF.md`。

### 3. 上游更新后增量同步中文版：`/sync-zh-skills`
- 流程：防呆检查（确认已完成首次迁移）→ 拉取上游子仓最新提交 → 对比 `.zh-sync-meta.json` 生成精确差异 → 同步删除废弃文件与变动脚本 → `zh-translator` 仅增量更新变动文档 → 全量校验 → 更新 `.zh-sync-meta.json` → 提交并推送 `mattpocock-skills-zh` → 更新工作流仓指针与 `HANDOFF.md`。

### 4. 上游更新后增量更新教程：`/sync-tutorial`
- 流程：防呆检查（确认已完成首次生成）→ 拉取上游子仓最新提交 → 对比 `.tutorial-sync-meta.json` 生成精确差异 → `repo-reader` 仅重读变动源码 → 对照 `HANDOFF.md` 锁定受影响章节 → 逐章增量更新并审校 → 更新 `.tutorial-sync-meta.json` → 提交并推送 `mattpocock-skills-tutorial` → 更新工作流仓指针与 `HANDOFF.md`。

## 四、防呆机制说明

- **首次命令只能跑通一次**：一旦产出子仓写入了 `.zh-sync-meta.json` 或 `.tutorial-sync-meta.json`，以后再误输入 `/init-zh-skills` 或 `/run-tutorial`，脚本会在第一步直接退出并提示改用增量命令。
- **中途 `/clear` 或 `/compact` 不会误拦截**：因为防呆基准文件是在全部校验通过的最后阶段才写入的，首次流程跑到一半清空上下文后，继续输入同一命令可以正常从断点续作。

## 五、常见问题排查

1. **`bootstrap.sh` 推送初始提交失败**：说明本机 Git 还没配置 GitHub 鉴权（SSH Key 或 `gh auth login` / Personal Access Token）。配好鉴权后重跑 `bash workflow/scripts/bootstrap.sh` 即可。
2. **保存文件时 Hook 报错拦截**：按终端给出的行号和命中词修改（常见原因：出现禁用类比词、存在大段未翻译英文、`SKILL.md` 的 `frontmatter` 格式或 `name` 被改动）。
3. **推送产出子仓时提示权限不足**：本地提交已经安全保存在对应子仓里，按提示手动进入对应目录执行 `git push origin main` 即可。
