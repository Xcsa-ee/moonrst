# 申报书修订 diff（脱敏版，2026-12-25，历史对齐记录）

> **历史快照与更正（2026-12-31）**：本 diff 记录 2026-12-25 的仓库外修订草稿与对齐存档（`docs/proposal-acceptance-baseline.md`，**不是提交版申报书**；其中 154/39/0.3.1 等为当时数字）。**当前工作区实际 `moonrst-项目申报书.md` 仍是 0.2.1 旧版（129/31/20 提交，§5.1 “完整兼容”原样保留），本轮未修改该文件**。当前口径以 README / CHANGELOG / [docs/status-2026-12-31.md](status-2026-12-31.md) 与 `docs/feature-audit.md` 为准。

来源（2026-12-25 当时）：仓库外工作区原申报书副本（已先脱敏）→ 仓库外修订草稿（已先脱敏）。本 diff 不含个人姓名/联系方式。

```diff
diff --git a/orig.md b/revised.md
index c22d3c7..fef68b9 100644
--- a/orig.md
+++ b/revised.md
@@ -3,8 +3,8 @@
 **项目名称**：moonrst — 纯 MoonBit 的 reStructuredText 解析器与 HTML5 渲染器
 **参赛者**：已脱敏（真实姓名与联系方式不保留在仓库）
 **项目方向**：MoonBit 文档处理基础库 / 通用性文本基础设施
-**GitHub 仓库**：https://github.com/Xcsa-ee/moonrst （20 个有效提交）
-**包地址**：https://mooncakes.io/docs/Xcsa-ee/moonrst （0.2.1）　**许可证**：Apache-2.0
+**GitHub 仓库**：https://github.com/Xcsa-ee/moonrst （原申报时 20 个有效提交；后续真实提交记录见 CHANGELOG 与 Git 历史）
+**包地址**：https://mooncakes.io/docs/Xcsa-ee/moonrst （最新 0.3.1，2026-12-25T10:59:07Z 发布；0.3.0 为 2026-12-20T15:12:28Z）　**许可证**：Apache-2.0
 **性质**：原创实现（非移植；参考 docutils 行为与 rust-rst 分层）
 **目标规范**：reStructuredText Markup Specification，以 docutils 0.23.1 的解析与 HTML5 输出行为为实现基准。
 
@@ -18,11 +18,11 @@
 
 **缺口**：按 mooncakes.io 检索口径，相关模块仅有 `bobzhang/codemirror/modes/rst`（语法高亮）与 `PingGuoMiaoMiao/docmunch/md`（格式转换），未见独立的 RST 解析 + HTML 渲染实现。它重要在所有 RST 上层工具都依赖这个底座。
 
-**优势**：纯 MoonBit、零外部运行时；以 docutils 0.23.1 为基准逐 token 差分对拍（31 个 fixture），而非凭经验仿写；L1→L4 分层使每层可独立测试替换。
+**优势**：纯 MoonBit、零外部运行时；以 docutils 0.23.1 为基准逐 token 差分对拍（当前 39 个 fixture；原申报时 31 个），而非凭经验仿写；L1→L4 分层使每层可独立测试替换。
 
 ## 三、预期使用场景（完整）
 
-1. **静态文档站生成**：CI 中调用 `rst2html doc.rst --fragment` 批量转 HTML5 片段嵌入模板，构建机无需部署 Python + docutils。
+1. **静态文档站生成**：CI 中调用 `moon run cmd/rst2html --target wasm-gc -- doc.rst --fragment`（打包后可执行名为 `rst2html`；实际脚本见 `examples/scenario_1/run.sh`）批量转 HTML5 片段嵌入模板，构建机无需部署 Python + docutils。
 2. **流水线批量转换**：`rst2html <in.rst> [-o out.html]` 配合 `examples/batch.sh` 递归转换目录，读写失败均非零退出，可直接接入 CI 判定。
 3. **应用内即时渲染**：IDE 插件或 README 预览器调用 `@rst.to_html(source, standalone=false)` 本地渲染，无需子进程；`parse()` 另返回文档树与诊断用于错误提示。
 
@@ -34,13 +34,13 @@
 - **L2 行内**：强调加粗、行内字面、解释文本与角色、命名/匿名/内联引用、脚注引文引用、替换引用、上下标、转义、未闭合恢复；**行内标记按规范不嵌套**。
 - **L3**：替换展开（深度 8）、引用解析、脚注编号与符号序列、目录、节编号、target-notes 反向脚注。
 - **L4**：标签与类名映射、`& < >` 转义、standalone/fragment、class/id、colspan/rowspan、诊断渲染、`meta` 写入 head。
-- **工程**：129 单测、31 fixture、CLI 端到端、工程自检、双 job CI、示例、Apache-2.0。
+- **工程**：当前 154 单测、39 fixture（原申报时 129 单测、31 fixture，已按实际仓库更新）、CLI 端到端、工程自检、双 job CI、示例、Apache-2.0。
 
 ## 五、交付范围与阶段性未完成项
 
 **5.1 最终范围（完整兼容，无例外）**——达成节点 **0.3.0**：完成 5.2 阶段 1 后，对 reStructuredText Markup Specification 完整兼容，**规范不兼容项 0 条**。允许保留的差异仅限 `tests/allowed-differences.md` 的 A 类（15 条）：合法输入下结构等价、仅锚点 id 或标签形态不同，以及错误恢复策略差异，每条均登记。
 
-**5.2 阶段性未完成（B 类 8 项，非规范不兼容）**——**阶段 1（0.3.0）**：`include`（只读、限定根目录、拒绝路径穿越的受控版本）、`raw :file:`、指令 `:class:` 挂载；**阶段 2（0.4.0）**：`contents :backlinks:` 回链、`:local:` 容器层级、docinfo 提升、`.. title::` 呈现对齐；**阶段 3（0.5.0）**：`raw :url:`、替换定义内 `date`（宿主注入时钟）。
+**5.2 阶段性未完成（B 类 9 项，非规范不兼容）——已于 0.3.0 全部实现（原计划分 0.3.0/0.4.0/0.5.0 三阶段，实际提前在 0.3.0 交付）**：**阶段 1（0.3.0）**：`include`（只读、限定根目录、拒绝路径穿越的受控版本）、`raw :file:`、指令 `:class:` 挂载；**阶段 2（原 0.4.0，已提前至 0.3.0）**：`contents :backlinks:` 回链、`:local:` 容器层级、docinfo 提升、`.. title::` 呈现对齐；**阶段 3（原 0.5.0，已提前至 0.3.0）**：`raw :url:`、替换定义内 `date`（宿主注入时钟）。验证见 README 的 B1–B9 完成清单、`src/rst/b_features_wbtest.mbt` 与 fixture 32–39。
 
 ## 六、实现路径与技术理解
 
@@ -48,8 +48,13 @@
 
 ## 七、参考说明（非移植）
 
-未移植任何源码，全部 MoonBit 代码按规范与实测输出重写。参考仅用于行为与结构对齐：**docutils 0.23.1**（Python，RST 事实标准）为行为与 HTML 基准；**flying-sheep/rust-rst**（https://github.com/flying-sheep/rust-rst ，Apache-2.0）仅参考 parser → document_tree → renderer 分层。
+未移植任何源码，全部 MoonBit 代码按规范与实测输出重写。参考仅用于行为与结构对齐：**docutils 0.23.1**（Python，RST 事实标准）为行为与 HTML 基准；**flying-sheep/rust-rst**（https://github.com/flying-sheep/rust-rst ，MIT OR Apache-2.0 双许可）仅参考 parser → document_tree → renderer 分层。
 
 ## 八、验收状态（实测）
 
-20 个有效提交（初始实现、CI 修复、缺陷修复、指令补齐、`meta` 与行内不嵌套的规范对齐、差异分类重构，均真实变更）；CI 双 job 均 success；`fmt --check` 通过、`check --deny-warn` 0 警告、`test` 129/129、`diff.py` 29 PASS + 2 SKIP / 31、CLI 与工程自检全通过；仓库外消费方仅依赖 mooncakes 0.2.1，`moon update`→`build`→`run` 实测 meta 块逆序、行内不嵌套、fragment 丢弃 meta 三项行为均正确。
+原申报时：20 个有效提交、CI 双 job success、`test` 129/129、`diff.py` 29 PASS + 2 SKIP / 31、消费方仅依赖 mooncakes 0.2.1（数据保留为历史）。
+2026-12-25 按实际仓库核对更新：真实提交历史继续保留（未 squash/rebase，新增提交见 CHANGELOG 与 `git log`）；`moon test --target wasm-gc` 154/154；`tests/diff.py` 37 passed / 0 failed / 2 skipped / 39 total；已完成 CI run `51727885463`（HEAD `9600cbc`，双 job success），后续改动重跑的新 run 见 README；mooncakes 0.3.1 已于 2026-12-25T10:59:07Z 发布（`latest_version=0.3.1`、`build_status=success`，tag `v0.3.1` 指向发布后 HEAD）；0.3.0 与当前 HEAD 差异仅新增测试/场景/文档，`src/` 生产代码与 `cmd/` 未变；当前 HEAD 演示录屏**待执行**；干净环境克隆复跑输出已回填 README。
+
+## 九、修订记录（2026-12-25）
+
+按仓库实际状态同步更新：提交数口径、包版本（0.2.1→0.3.0→0.3.1 已发布）、fixture 数（31→39）、单测数（129→154）、场景 1 实际入口命令、B1–B9 已于 0.3.0 全部实现、rust-rst 双许可写法、验收状态数据。未删减任何功能承诺，未把待执行项写成已完成；逐条比对见仓库 `docs/proposal-vs-repo-2026-12-25.md`。本申报书含个人信息，仅保存在仓库外工作区，不纳入 Git 提交或 GitHub 推送。
```

脱敏后的修订版正文见 `docs/proposal-acceptance-baseline.md`。
