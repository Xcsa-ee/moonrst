# moonrst 项目申报书

- **项目名称**：moonrst — 纯 MoonBit 的 reStructuredText 解析器与 HTML5 渲染器
- **参赛者**：Xcsa-ee
- **项目方向**：MoonBit 文档处理基础库 / 通用性文本基础设施
- **GitHub 仓库**：https://github.com/Xcsa-ee/moonrst
- **包地址**：https://mooncakes.io/docs/Xcsa-ee/moonrst （Xcsa-ee/moonrst@0.1.0）
- **许可证**：Apache-2.0
- **性质**：原创实现，参考已有开源项目的行为与结构（非移植）

## 一、项目简介

moonrst 以纯 MoonBit 实现 reStructuredText（RST）的解析与 HTML5 渲染：输入 RST 文本，输出与 docutils html5 writer 结构一致的 HTML。不依赖 Python、不调用外部进程，不引入任何非 MoonBit 实现代码。提供库 API（`to_html` / `parse` / `render_document`）与 `rst2html` 命令行工具，可在 wasm-gc 与 native 两种目标上运行。

## 二、价值与生态定位（痛点、缺口、优势）

**痛点**：RST 是 Python 文档生态与大量开源项目 README 的实际标准格式，但 MoonBit 生态中若要处理 RST，只能调用 Python/docutils 子进程，或内嵌 JS 虚拟机运行 docutils.js。前者引入运行时依赖与部署负担，后者有性能与安全成本，且都失去 MoonBit 的类型检查与跨平台能力。

**缺口**：按 mooncakes.io 检索口径，现有相关模块只有 `bobzhang/codemirror/modes/rst`（仅编辑器语法高亮）与 `PingGuoMiaoMiao/docmunch/md`（仅格式转换），**未见独立的 RST 解析 + HTML 渲染实现**。该生态位重要，因为它是文档站、README 渲染、IDE 预览等上层工具共同依赖的底座。

**优势**：纯 MoonBit、零外部运行时；以 docutils 0.23.1 为行为基准做逐 token 差分对拍（25 个 fixture），而非凭经验仿写；分层架构使每个环节可独立测试与替换。

## 三、预期使用场景（完整）

1. **静态文档站生成**：作者用 RST 撰写文档，CI 中调用 `rst2html` 批量转换为 HTML5 片段，嵌入站点模板。替代在构建机上部署 Python + docutils。
2. **CLI 批量转换**：`rst2html <in.rst> [-o out.html] [--fragment]` 支持单文件与目录批量脚本（`examples/single.sh` / `batch.sh`），读取与写入失败均以非零码退出，可直接接入自动化流水线。
3. **MoonBit 应用内渲染**：库使用者调用 `@rst.to_html(source, standalone=false)` 在 IDE 插件、README 预览器或低代码平台中即时渲染 RST，无需子进程；`parse()` 还可返回文档树与诊断消息用于错误提示。

## 四、拟实现的核心功能（已交付）

- **L1 预处理**：行切分、CRLF/CR 归一、BOM、制表符 8 列展开、公共缩进剥离。
- **L2 块级与显式标记**：节与标题、段落、列表、块引用、行块、字面块、doctest、表格；注释、超链接目标、脚注与引文、替换定义与指令分派（含 9 种提示块、image/figure/code/table/contents/sectnum/class/header/footer/title/line-block/default-role/role 等）。
- **L2 行内**：强调/加粗、行内字面、解释文本与角色、命名/匿名/内联引用、脚注/引文引用、替换引用、上下标、转义与未闭合恢复。
- **L3 变换**：替换展开、引用解析、脚注编号与符号序列、目录生成、节编号、target-notes 反向脚注。
- **L4 渲染**：元素到 HTML5 标签与类名映射、`& < >` 转义、standalone/fragment 两种输出、class/id、表格 colspan/rowspan、诊断渲染。
- **工程**：98 个单元测试、25 个差分 fixture、CLI 端到端测试、工程自检、含 wasm-gc 与 native 双 job 的 CI、可运行示例、Apache-2.0 许可证。

## 五、交付边界（明确不做）

不做 `include` 的文件系统读取与路径穿越；不做 Sphinx 扩展（`:ref:`/`:doc:`/toctree/domain）；不做本地化指令名与非 HTML writer（LaTeX/ODT/man）；不输出 MathML；`raw` 仅支持 html 格式且不支持 `:file:`/`:url:`；替换定义中的 `date` 明确不支持（wasm-gc 侧无系统时钟 API）；`meta`/`unicode` 按未知指令回退。所有未实现项均在 README 与 `tests/allowed-differences.md` 中登记，不伪装为已支持。

## 六、实现路径与技术理解

常见路径有三条：①逐行正则匹配流式输出——实现快但无法处理嵌套与跨行构造，正确性不可收敛；②直接移植 docutils 源码——受 Python 运行时与异常/集合语义束缚，且许可状态不清；③按状态机构建文档树再渲染。本项目选择第③条：L1 预处理 → L2 参照 docutils Body/Explicit/Text 三态机解析为文档树 → L3 变换 → L4 渲染（分层思路参考 rust-rst 的 parser/document_tree/renderer）。关键理解是"先把结构解析正确，再谈输出"：因此引入 46 种节点标签、以 docutils 0.23.1 为基准的逐 token 差分对拍和 8 类工具脚本，差异显式登记而非静默吞掉。

## 七、参考说明（非移植）

未移植任何项目源码，全部 MoonBit 代码按规范与实测输出重写。参考对象仅用于行为与结构对齐：
- **docutils 0.23.1**（Python，RST 事实标准）——行为与 HTML 输出基准；项目按其官方文档与实测输出实现，未复制代码。
- **flying-sheep/rust-rst**（https://github.com/flying-sheep/rust-rst ，Apache-2.0）——仅参考 parser → document_tree → renderer 的分层组织方式。

## 八、验收状态

仓库有 10 个有效提交（初始实现、CI 修复、缺陷修复、指令补齐、路径防护等，均为真实变更）；GitHub Actions 的 wasm-gc 与 native 两个 job 均通过；本地 `moon fmt --check`、`moon check --deny-warn`、`moon test --target wasm-gc`（98/98）、`python tests/diff.py`（23 PASS + 2 SKIP）、CLI 与工程自检全部通过；包已发布至 mooncakes.io。
