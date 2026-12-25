# 项目常驻规则（高优先级，严禁违反）

本仓库是 3-Submodule 架构的 Claude Code 编排主控仓：
- 上游只读源仓：`workspace/repos/mattpocock-skills`（`https://github.com/mattpocock/skills.git`）
- 中文版技能产出仓：`workspace/output/mattpocock-skills-zh`（`https://github.com/justBChen/mattpocock-skills-zh.git`）
- 中文教程产出仓：`workspace/output/mattpocock-skills-tutorial`（`https://github.com/justBChen/mattpocock-skills-tutorial.git`）

## 1. 写作与中文迁移红线（无论上下文如何压缩都必须保留）

1. **全部使用简体中文**：
   - 教程仓库和中文版技能仓库中所有面向人或模型阅读的标题、正文、目录、表格、`SKILL.md` 的 `description` 与正文指令，必须全部使用简体中文。
   - 仅保留命令、代码、文件路径、配置键名和技能标识名（`name`）等可执行内容不被破坏。
2. **大白话直说**：用短句直接说明“在什么时机、读了哪个文件、做了什么动作、产出什么结果”。
3. **绝对禁止类比**：严禁使用“就像”“好比”“犹如”“宛如”“仿佛”“如同”“打个比方”“比作”“类似于”“相当于”“可以理解为”“本质上就是一个”等任何类比表达。面向 C++ 程序员时直接按字面讲机制，不要用 C++ 概念打比方。
4. **少用不常见专业术语，严禁自己造新词**：不要使用生僻专业术语，绝对禁止自己编造源码和日常工程里没有的新词或复合黑话。源码自带的英文专有名词首次出现时，紧跟括号用一句大白话解释。
5. **循序渐进 + 兼顾用法与底层机制**：教程必须从入门到精通逐步展开，每个核心模块同时讲清“怎么用”和“背后怎么运作”，并必须包含把中文版 `https://github.com/justBChen/mattpocock-skills-zh` 安装到 Claude Code 等 AI 工具的具体教程。
6. **源码有据可查**：所有机制说明必须对应 `workspace/repos/mattpocock-skills` 中的真实文件并标注路径，严禁猜测编造。

## 2. 防呆硬锁（严禁绕过）

- **首次生成/迁移只能成功完成一次**：
  - `/run-tutorial` 完成后会在教程仓写入 `.tutorial-sync-meta.json`，此后禁止再跑 `/run-tutorial`，只能跑 `/sync-tutorial`。
  - `/init-zh-skills` 完成后会在中文版仓写入 `.zh-sync-meta.json`，此后禁止再跑 `/init-zh-skills`，只能跑 `/sync-zh-skills`。
- 严禁为了重新跑全量而擅自删除 `.tutorial-sync-meta.json` 或 `.zh-sync-meta.json`。
- 如果脚本返回 `BLOCKED [防呆拦截]`，必须立即停止并把提示原样告知用户，严禁尝试绕过。

## 3. 无人值守与断点续作原则

- 除“子仓未初始化、Git 权限/网络失败、防呆拦截”外，全程不向用户提问，常规取舍自主拍板并追加写入 `workspace/state/decisions.md`。
- 每完成一个原子任务立刻更新对应状态 JSON 文件（`tutorial_init_progress.json` / `tutorial_sync_progress.json` / `zh_init_progress.json` / `zh_sync_progress.json`）。
- 读源码委派 `repo-reader`，审校教程委派 `tutorial-reviewer`，批量迁移中文版委派 `zh-translator`。
- 每次流程结束后必须更新根目录 `HANDOFF.md`。
