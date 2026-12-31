> **性质说明（2026-12-31）**：本文件是**仓库内维护的脱敏对齐存档**，用于把申报书条目与仓库当前证据对齐；**不是提交版/工作区原申报书**。工作区 `moonrst-项目申报书.md` 仍是 0.2.1 旧快照（129 单测 / 31 fixture / 20 提交 / 双 job，§5.1 写“完整兼容、规范不兼容项 0 条”），不在 Git 中且本轮未修改；提交版申报书以工作区文件为准。本存档中的数字按 2026-12-31 实际仓库更新（0.3.3 / 184 单测 / 46 fixture / 三 job CI）；与工作区旧版申报书的口径差异见 `docs/feature-audit.md` 第 10 节与 `docs/status-2026-12-31.md`。
>
> 脱敏说明：真实姓名与联系方式已移除；原始含个人信息版本仅在仓库外工作区，不纳入 Git。历史修订 diff 见 `docs/proposal-revision-diff.md`（历史对齐记录）。

# moonrst 项目申报书

**项目名称**：moonrst — 纯 MoonBit 的 reStructuredText 解析器与 HTML5 渲染器
**参赛者**：已脱敏（真实姓名与联系方式不保留在仓库）
**项目方向**：MoonBit 文档处理基础库 / 通用性文本基础设施
**GitHub 仓库**：https://github.com/Xcsa-ee/moonrst （原申报时 20 个有效提交；后续真实提交记录见 CHANGELOG 与 Git 历史）
**包地址**：https://mooncakes.io/docs/Xcsa-ee/moonrst （最新 0.3.3，2026-12-31T18:14:30+08:00 发布，`build_status=success`，checksum `0b913dfc…a9e812`；历史 0.3.1 为 2026-12-25T10:59:07Z、0.3.0 为 2026-12-20T15:12:28Z）　**许可证**：Apache-2.0
**性质**：原创实现（非移植；参考 docutils 行为与 rust-rst 分层）
**目标规范**：reStructuredText Markup Specification，以 docutils 0.23.1 的解析与 HTML5 输出行为为实现基准。

## 一、项目简介

以纯 MoonBit 实现 RST 解析与 HTML5 渲染：输入 RST 文本，输出与 docutils html5 writer 结构一致的 HTML。不依赖 Python、不调用外部进程、不引入非 MoonBit 代码。提供库 API（`to_html`／`parse`／`render_document`）与 `rst2html` 命令行，wasm-gc 与 native 双目标可运行。**通用性**：只处理文本、不绑定业务领域，是文档站、README 预览、IDE 插件的共同底座。

## 二、价值与生态定位

**痛点**：RST 是 Python 文档生态与大量开源项目 README 的事实标准。MoonBit 侧处理 RST 只能调 Python/docutils 子进程或内嵌 JS 虚拟机跑 docutils.js——前者有运行时与部署负担，后者有性能与安全成本，且都失去 MoonBit 的类型检查与跨平台能力。

**缺口**：按 mooncakes.io 检索口径，相关模块仅有 `bobzhang/codemirror/modes/rst`（语法高亮）与 `PingGuoMiaoMiao/docmunch/md`（格式转换），未见独立的 RST 解析 + HTML 渲染实现。它重要在所有 RST 上层工具都依赖这个底座。

**优势**：纯 MoonBit、零外部运行时；以 docutils 0.23.1 为基准逐 token 差分对拍（当前 46 个 fixture；原申报时 31 个），而非凭经验仿写；L1→L4 分层使每层可独立测试替换。

## 三、预期使用场景（完整）

1. **静态文档站生成**：CI 中调用 `moon run cmd/rst2html --target wasm-gc -- doc.rst --fragment`（打包后可执行名为 `rst2html`；实际脚本见 `examples/scenario_1/run.sh`）批量转 HTML5 片段嵌入模板，构建机无需部署 Python + docutils。
2. **流水线批量转换**：`rst2html <in.rst> [-o out.html]` 配合 `examples/batch.sh` 递归转换目录，读写失败均非零退出，可直接接入 CI 判定。
3. **应用内即时渲染**：IDE 插件或 README 预览器调用 `@rst.to_html(source, standalone=false)` 本地渲染，无需子进程；`parse()` 另返回文档树与诊断用于错误提示。

## 四、拟实现的核心功能（已交付）

- **L1**：行切分、CRLF/CR 归一、BOM 剥离、制表符 8 列展开、公共缩进剥离。
- **L2 块级与显式**：节与标题、段落、各类列表、块引用、行块、字面块、doctest、表格；注释、链接目标、脚注引文、替换定义、指令分派。
- **L2 指令**：9 种提示块及 `admonition`／`image`／`figure`／`code`／`table`／`csv-table`／`list-table`／`contents`／`sectnum`／`class`／`header`／`footer`／`title`／`line-block`／`default-role`／`role`／`raw`／`target-notes`／`unicode`／`meta`。
- **L2 行内**：强调加粗、行内字面、解释文本与角色、命名/匿名/内联引用、脚注引文引用、替换引用、上下标、转义、未闭合恢复；**行内标记按规范不嵌套**。
- **L3**：替换展开（深度 8）、引用解析、脚注编号与符号序列、目录、节编号、target-notes 反向脚注。
- **L4**：标签与类名映射、`& < >` 转义、standalone/fragment、class/id、colspan/rowspan、诊断渲染、`meta` 写入 head。
- **工程**：当前 184 单测、46 fixture（原申报时 129 单测、31 fixture；2026-12-31 按仓库实际更新）、CLI 端到端、工程自检、三 job CI（wasm-gc/native/docutils）、示例、Apache-2.0。

## 五、交付范围与阶段性未完成项

**5.1 最终范围（完整兼容，无例外）**——达成节点 **0.3.0**：完成 5.2 阶段 1 后，对 reStructuredText Markup Specification 完整兼容，**规范不兼容项 0 条**。允许保留的差异仅限 `tests/allowed-differences.md` 的 A 类（15 条）：合法输入下结构等价、仅锚点 id 或标签形态不同，以及错误恢复策略差异，每条均登记。

> 口径说明（仓库，2026-12-31）：以上 §5.1 为申报书原表述，本存档保留不改；仓库 README 当前只承诺 **46 个 fixture 覆盖范围**内的对拍结果（44 pass / 0 fail / 2 skip），未覆盖构造不做逐项兼容承诺，该“完整兼容”声明不由 46 个 fixture 之外的构造背书；详见 `docs/feature-audit.md` 第 10 节。

**5.2 阶段性未完成（B 类 9 项，非规范不兼容）——已于 0.3.0 全部实现（原计划分 0.3.0/0.4.0/0.5.0 三阶段，实际提前在 0.3.0 交付）**：**阶段 1（0.3.0）**：`include`（只读、限定根目录、拒绝路径穿越的受控版本）、`raw :file:`、指令 `:class:` 挂载；**阶段 2（原 0.4.0，已提前至 0.3.0）**：`contents :backlinks:` 回链、`:local:` 容器层级、docinfo 提升、`.. title::` 呈现对齐；**阶段 3（原 0.5.0，已提前至 0.3.0）**：`raw :url:`、替换定义内 `date`（宿主注入时钟）。验证见 README 的 B1–B9 完成清单、`src/rst/b_features_wbtest.mbt` 与 fixture 32–39。

## 六、实现路径与技术理解

常见路径：①逐行正则流式输出——快但无法处理嵌套与跨行，正确性不可收敛；②直接移植 docutils 源码——受 Python 运行时语义束缚，许可状态亦不清；③按状态机构建文档树再渲染。本项目选③：L1 预处理 → L2 参照 docutils 三态机解析成文档树 → L3 变换 → L4 渲染（分层参考 rust-rst）。独到之处是"先让结构解析正确，再谈输出"：建立 46 种节点标签、逐 token 对拍与多类工具脚本，差异显式登记而非静默吞掉。

## 七、参考说明（非移植）

未移植任何源码，全部 MoonBit 代码按规范与实测输出重写。参考仅用于行为与结构对齐：**docutils 0.23.1**（Python，RST 事实标准）为行为与 HTML 基准；**flying-sheep/rust-rst**（https://github.com/flying-sheep/rust-rst ，MIT OR Apache-2.0 双许可）仅参考 parser → document_tree → renderer 分层。

## 八、验收状态（实测）

原申报时：20 个有效提交、CI 双 job success、`test` 129/129、`diff.py` 29 PASS + 2 SKIP / 31、消费方仅依赖 mooncakes 0.2.1（数据保留为历史）。
2026-12-25 按实际仓库核对更新（历史）：真实提交历史继续保留（未 squash/rebase）；`moon test --target wasm-gc` 154/154；`tests/diff.py` 37 passed / 0 failed / 2 skipped / 39 total；mooncakes 0.3.1 已于 2026-12-25T10:59:07Z 发布（`latest_version=0.3.1`、`build_status=success`，tag `v0.3.1` 指向 `3b1b238`）；0.3.0 与当时 HEAD 差异仅新增测试/场景/文档。

2026-12-28 按实际仓库核对更新（历史）：真实提交历史继续保留（未 squash/rebase，新增提交见 CHANGELOG 与 `git log`；代码基线 `311db21` 时为 73 条提交，2026-12-06 当日实测 14 条而非 18 条）；`moon test --target wasm-gc` 154/154；`tests/diff.py` 37 passed / 0 failed / 2 skipped / 39 total；CI 当时最新通过 run `52280506863`（head_sha `ede7d7ebe3a871d22a2dacbc515559ae49708758`，master，双 job success；代码/测试基线 `311db21` 对应 run `52278861908` 同为成功；逐 job/step conclusion 原文与取证时间见 `docs/ci-evidence.md`）；已按代码基线 `311db21` 重录五条命令真实窗口录屏 `docs/demo-recording-311db21-full.mp4`（首帧 `git rev-parse HEAD` 输出该 SHA，3.33 fps PrintWindow 逐帧采集，未剪辑）；当时验证输出见 `docs/verify-output.txt`；0.2.2 发布页与全新空 HOME 消费实测见 `docs/publish-evidence.md`。文档提交本身不能写入自身触发的 run id，后续仅文档/录屏提交不改 `src/`、`cmd/`、`tests/`、`moon.mod`。

2026-12-31 按实际仓库核对更新（**当前口径**）：真实提交历史继续保留（未 squash/rebase）；0.3.3 已于 2026-12-31T18:14:30+08:00 发布（`latest_version=0.3.3`、`build_status=success`、`checksum=0b913dfc2af6edf008383f84fe7fc812a63556690640e713656e16e5b4a9e812`，tag `v0.3.3` 指向 `389bd60`）；`moon test --target wasm-gc` 为 **184/184**；`tests/diff.py` 为 **44 passed, 0 failed, 2 skipped, 46 total**；覆盖率 `4079/4855`（约 84.0%）；CI 三 job（wasm-gc/native/docutils）在 master run `52946809992`（head `b2e805d`）与 tag run `52925806662`（head `389bd60`）均 success；当前 HEAD 相对 tag 只差文档与 `tests/engineering_check.py`，`src/`、`cmd/`、`moon.mod`、fixtures 与 tag 相同，版本保持 0.3.3；本地验证输出见 `docs/verify-2026-12-31.txt`，统一口径见 `docs/status-2026-12-31.md`。

真实处理记录（2026-12-28 匿名 GitHub API 原文）：https://github.com/Xcsa-ee/moonrst/issues/1 《验收 P0：版本、测试数、README 引用与 CHANGELOG》状态 closed；https://github.com/Xcsa-ee/moonrst/issues/2 《验收 P1/P2：CI 证据、演示材料、诊断样例与验证输出》状态 closed；https://github.com/Xcsa-ee/moonrst/pull/3 《docs: 补齐验收证据（CHANGELOG、验证输出、CI 记录、诊断样例与演示）》状态 merged（合并提交 `6a3817b`）。

2026-12-28 补充：三个场景演示视频 `docs/demo-recording-3b1b238-scenario-1..3.mp4`（代码基线 `3b1b238`，2026-12-28 18:33–18:34 +08:00，无剪辑）保留为补充；主演示为五条命令真实窗口录屏 `docs/demo-recording-311db21-full.mp4`（代码基线 `311db21`，2026-12-28 18:50:51–18:51:32 +08:00，首帧 HEAD `311db21700e838c19217887ece87d03b2be39e5e`，3.33 fps PrintWindow 逐帧采集，未剪辑，非 30 fps 连续桌面录屏）。随后提交 `12bed80`、`d7fa443`、`31da1a1`、`311db21`、`3ebc483`、`522acde`、`363e846`、`ede7d7e` 仅 docs/录屏，不改 `src/`、`cmd/`、`tests/`、`moon.mod`。按 2026-12-28 验收指南，审核通过选手验收前无需再提交表格或凭证，报名回执/赛事群截图项已关闭。

## 九、修订记录

- 2026-12-25（历史对齐记录）：按当时仓库状态更新提交数口径、包版本（0.2.1→0.3.0→0.3.1）、fixture 数（31→39）、单测数（129→154）、场景 1 实际入口命令、B1–B9 已于 0.3.0 全部实现、rust-rst 双许可写法与验收状态数据；该记录针对仓库外修订草稿/本对齐存档，**工作区实际 `moonrst-项目申报书.md` 仍是 0.2.1 旧版，未被本轮或 2026-12-25 记录改动**（见 `docs/proposal-vs-repo-2026-12-25.md` 顶部更正）。逐条比对见该文件。
- 2026-12-31：更新为 0.3.3 / 184 单测 / 46 fixture / 三 job CI / 当前 run 与覆盖率，并增加顶部“仓库内脱敏对齐存档、不是提交版申报书”性质说明与 §5.1 口径说明。
- 本存档已脱敏；含个人信息的工作区申报书仅在仓库外，不纳入 Git 提交或 GitHub 推送。
