# 详细使用与维护手册

## 一、核心流水线顺序（防呆强制校验）

本工作流强制采用两段串行顺序，不允许跳过中文版直接生成或更新教程：
1. **首次初始化**：先执行 `/init-zh-skills`，完成后再执行 `/run-tutorial`。
2. **日常增量更新**：先执行 `/sync-zh-skills`，完成后再执行 `/sync-tutorial`。

所有防呆规则均由 `workflow/scripts/guard.py` 确定性执行：
- 未完成 `/init-zh-skills` 时运行 `/run-tutorial` → 直接拦截，提示先做中文版迁移。
- 已完成 `/init-zh-skills` 或 `/run-tutorial` 后再次运行对应首次命令 → 直接拦截，提示只能走增量命令。
- 上游有新提交但尚未运行 `/sync-zh-skills` 时直接运行 `/sync-tutorial` → 直接拦截，提示先同步中文版再更新教程。

## 二、在其他电脑上拉取并继续使用

```bash
git clone --recurse-submodules https://github.com/justBChen/mattpocock-skills-workflow.git
cd mattpocock-skills-workflow
chmod +x workflow/scripts/*.sh workflow/scripts/*.py .claude/hooks/*.sh
claude
```

## 三、常见问题排查

1. **`/sync-tutorial` 提示上游有新提交未同步到中文版**：按提示先运行 `/sync-zh-skills`，等中文版提交完成后再运行 `/sync-tutorial`。
2. **保存文件时 Hook 报错拦截**：按终端给出的行号和命中词修改（常见原因：出现禁用类比词、存在大段未翻译英文、`SKILL.md` 的 `frontmatter` 格式或 `name` 被改动）。
3. **推送产出子仓时提示权限不足**：本地提交已经安全保存在对应子仓里，手动进入对应子仓执行 `git push origin main` 即可。
