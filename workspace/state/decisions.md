# 自动决策与假设记录

> 本文件记录 4 套工作流在无人值守模式下自主做出的判断与取舍，并会汇总进 `HANDOFF.md`。

- [初始化] 采用严格串行流水线：上游 `mattpocock/skills` → 中文版 `justBChen/mattpocock-skills-zh` → 中文教程 `justBChen/mattpocock-skills-tutorial`。所有文档遵守全简体中文、大白话、禁类比、少术语、禁自造新词红线，且受防呆锁强制限制顺序与首次单次执行。
- [init-zh-skills / translate_batches] 2026-12-25 分批策略：128 个待翻译文档按目录就近分成 7 批（batch_a 到 batch_g），2 个说明型 JSON 单独 1 批，共 8 个 zh-translator 子代理并行执行，各批文件互不重叠。
- [init-zh-skills / translate_batches] 进度文件 workspace/state/zh_init_progress.json 只由主会话统一更新，子代理被明令禁止写 workspace/state/ 下任何文件，避免并行写冲突；断点续作时以主会话更新后的批次状态为准。
- [init-zh-skills / translate_batches] 翻译取舍：代码块内部内容与行内代码（含代码注释）一律不译，保持可执行结构原样；frontmatter 的 name 字段保留英文，description 字段译为简体中文；链接目标地址不变，链接显示文字可译。
- [init-zh-skills / translate_batches] 说明型 JSON（.claude-plugin/marketplace.json、plugin.json）只翻译人类可读的描述性字段值，所有键名、name 标识、版本号、路径、URL、枚举值保持原样，写入后用 python3 -m json.tool 校验合法性。
- [init-zh-skills / batch_e] 仓库标识适配：skills/in-progress/README.md 中的安装命令仓库标识由上游 mattpocock/skills 改为 justBChen/mattpocock-skills-zh，并在文件顶部保留上游出处与 MIT 许可说明，让中文版读者直接安装中文版。
- [init-zh-skills / batch_e] 锚点同步：标题译为中文后，wayfinder 等文件内部锚点（如 #ticket-types 改为 #工单类型）随中文标题同步更新；已核对上游无跨文件引用这些锚点，文件路径与外部 URL 均未改动。
- [init-zh-skills / batch_g] teach/SKILL.md 的 "## Assets" 标题保留英文：文内链接 [Assets](#assets) 的锚点目标不允许改动，翻译标题会使锚点失效；正文首句已用中文说明该节是可复用组件目录。与 batch_e 的锚点处理策略不同（batch_e 是纯文件内锚点、随中文标题同步改，且确认无跨文件引用），两者都以链接不失效为准。
- [init-zh-skills / batch_g] frontmatter 的 argument-hint 值属于用户可见提示文字（非键名、非布尔、非命令），batch_e 与 batch_g 均统一译为中文，键名保持英文。
- [init-zh-skills / batch_f] 统一术语表（后续教程与增量同步沿用）：Learn=学习部分、Guides=指南、Reference=参考部分、entry=条目、home=归属位置、grounded=已铺垫、beat=节拍、fragment=片段、explore/exploit=探索/利用、runner=运行器、ticket tracker=工单系统、git host=Git 托管平台、orchestrator=编排器、observability platform=可观测性平台；agent、hook、webhook、PR 保留英文并在首次出现时加括号解释。
- [init-zh-skills / batch_d] 术语补充（batch_d 定稿）：module=模块、interface=接口、seam=接缝、adapter=适配器、depth/deep/shallow=深度/深/浅、leverage=杠杆、locality=局部性，英文原词首次出现带括号解释。
- [init-zh-skills / batch_a] README.md 安装适配：五条安装路线（Claude Code、Codex、Copilot、Gemini、skills.sh）的仓库标识全部改为 justBChen/mattpocock-skills-zh，顶部新增上游 mattpocock/skills（MIT 协议）出处说明。其中 Claude Code 一段因官方市场 claude-plugins-official 只收录英文原版，改写为先执行 claude plugin marketplace add justBChen/mattpocock-skills-zh，再执行 claude plugin install mattpocock-skills@mattpocock（市场名 mattpocock 取自仓库自带 .claude-plugin/marketplace.json 的 name 字段）。这是本次迁移唯一的结构性适配决定。
- [init-zh-skills / batch_a] .agents/install-block.md 内的 canonical-block 代码块按"代码块不改动"红线保留上游仓库标识，只有 README 的安装命令按专用适配规则替换，两处口径不同是有意为之。
