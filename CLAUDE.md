# 项目常驻规则（高优先级，严禁违反）

本仓库是 3-Submodule 串行流水线架构的 Claude Code 编排主控仓：
- 上游只读源仓：`workspace/repos/mattpocock-skills`（`https://github.com/mattpocock/skills.git`）
- 中文版技能仓：`workspace/output/mattpocock-skills-zh`（由上游迁移而来，同时是教程的直接输入源）
- 中文教程仓：`workspace/output/mattpocock-skills-tutorial`（基于中文版技能仓编写和增量更新）

## 1. 写作与中文迁移红线（无论上下文如何压缩都必须保留）

1. **全部使用简体中文**：标题、正文、目录、表格、`SKILL.md` 的 `description` 与正文指令全部用简体中文；仅保留命令、代码、文件路径、配置键名和技能标识名（`name`）。
2. **大白话直说**：用短句直接说明“在什么时机、读了哪个文件、做了什么动作、产出什么结果”。
3. **绝对禁止类比**：严禁使用“就像”“好比”“犹如”“宛如”“仿佛”“如同”“打个比方”“比作”“类似于”“相当于”“可以理解为”“本质上就是一个”等任何类比表达。面向 C++ 程序员时直接按字面讲机制，不要用 C++ 概念打比方。
4. **少用不常见专业术语，严禁自己造新词**：不要使用生僻专业术语，绝对禁止自己编造源码和日常工程里没有的新词或复合黑话。源码自带的英文专有名词首次出现时，紧跟括号用一句大白话解释。
5. **循序渐进 + 兼顾用法与底层机制**：教程必须基于 `workspace/output/mattpocock-skills-zh` 编写，同时讲清“怎么用”和“背后怎么运作”，并必须包含把中文版 `https://github.com/justBChen/mattpocock-skills-zh` 安装到 Claude Code 等 AI 工具的具体教程。
6. **源码有据可查**：教程中的所有机制、路径、命令与中文技能说明必须与 `workspace/output/mattpocock-skills-zh` 中的真实文件一致，严禁猜测编造。

## 2. 防呆硬锁与强制先后顺序（严禁绕过）

- **先后顺序铁律**：必须先完成中文版迁移/同步，再基于中文版生成/更新教程。
  - 首次顺序：先 `/init-zh-skills` → 后 `/run-tutorial`。
  - 增量顺序：先 `/sync-zh-skills` → 后 `/sync-tutorial`。
- **首次全量只允许成功一次**：
  - `/init-zh-skills` 完成后写入 `.zh-sync-meta.json`，此后禁止再跑 `/init-zh-skills`。
  - `/run-tutorial` 完成后写入 `.tutorial-sync-meta.json`，此后禁止再跑 `/run-tutorial`。
- 严禁擅自删除 `.zh-sync-meta.json` 或 `.tutorial-sync-meta.json`。脚本返回 `BLOCKED [防呆拦截]` 时必须立即停止并原样告知用户。

## 3. 无人值守与断点续作原则

- 除“子仓未初始化、Git 权限/网络失败、防呆拦截”外，全程不向用户提问，常规取舍自主拍板并写入 `workspace/state/decisions.md`。
- 每完成一个原子任务立刻更新对应状态 JSON 文件（`zh_init_progress.json` / `zh_sync_progress.json` / `tutorial_init_progress.json` / `tutorial_sync_progress.json`）。
- 读源码委派 `repo-reader`，审校教程委派 `tutorial-reviewer`，批量迁移中文版委派 `zh-translator`。
- 每次流程结束后必须更新根目录 `HANDOFF.md`。
