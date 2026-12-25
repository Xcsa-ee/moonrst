# 第三方来源与许可声明

本项目 **Xcsa-ee/moonrst** 以 Apache-2.0 发布（全文见 `LICENSE`）。本文件列明开发过程中参考的上游项目、许可证与使用范围，唯一第三方依赖的许可证与用途，并给出本项目作为 Apache-2.0 作品的归属声明。

**结论**：本项目未复制、未移植、未内嵌下列参考上游项目的任何源代码、样式表或 DTD 等资源文件；全部 MoonBit 代码按 reStructuredText 规范与实测输出重写。因此本项目不是这些参考项目的衍生作品，也不附带其版权声明；下列信息用于透明披露参考关系与许可证来源。唯一第三方模块依赖 `moonbitlang/x@0.5.7` 按 Apache-2.0 使用，未修改其源码；该依赖为 MoonBit 模块，不引入 Python/JS/外部进程等运行时。

**测试数据声明**：`tests/fixtures/*.rst` 与 `tests/fixtures/*.html` 均为本项目自写、无第三方测试数据（按 reStructuredText 规范与 docutils 0.23.1 实测输出整理，不含第三方测试数据或复制的上游文件）；`tests/diff.py` 仅在开发/测试期调用本机 docutils 生成对比基准，不随包发布。

## 1. Docutils 0.23.1

- **项目名**：Docutils（Python 文档工具集，reStructuredText 的事实标准实现）
- **仓库**：<https://github.com/docutils/docutils>
- **官网**：<https://docutils.sourceforge.io/>
- **许可证全名**：主体为 **Public Domain**（公有领域奉献）；例外文件见上游 `COPYING.rst` 的 *Exceptions* 一节：`docutils/utils/smartquotes.py` 标注含 revised BSD 3-Clause 声明、按 BSD-2-Clause 发布；`docutils/utils/math/latex2mathml.py`、`docutils/utils/math/math2html.py`、`docutils/writers/html5_polyglot/math.css`、`docutils/writers/_html_base.py`、`docutils/__main__.py` 等一组文件按 BSD-2-Clause 发布；`tools/editors/emacs/rst.el` 按 GPL-3.0-or-later 发布。核对依据：<https://docutils.sourceforge.io/COPYING.html>（2026-12-15 抓取，页面 Generated on 2026-10-10）与 PyPI docutils 0.23.1 元数据。
- **本项目使用范围**：**仅行为对齐**。以 Docutils 0.23.1 的官方文档（reStructuredText Markup Specification、指令与选项参考）和实测输出为解析与 HTML5 渲染的对拍基准，用 `python -m docutils --writer=html5` 生成基准 HTML，再由 `tests/diff.py` 逐段比较。
- **特别声明**：Docutils **仅按其官方文档与实测输出实现，未复制源码**；本项目不包含 Docutils 的任何 Python 文件、CSS 或测试数据。

## 2. flying-sheep/rust-rst

- **项目名**：rust-rst（crates.io 包名 `rst`；四个 crate 的 `Cargo.toml` 均标注 `license = 'MIT OR Apache-2.0'`）
- **仓库**：<https://github.com/flying-sheep/rust-rst>
- **许可证全名**：**MIT License** 与 **Apache License 2.0** 双许可（仓库内 `LICENSE-MIT`、`LICENSE-APACHE`；原文：<https://github.com/flying-sheep/rust-rst/blob/main/LICENSE-MIT>、<https://github.com/flying-sheep/rust-rst/blob/main/LICENSE-APACHE>，2026-12-15 GitHub API 抓取核对，默认分支 `main`）
- **本项目使用范围（参考范围）**：**仅分层参考**。参考其 `parser → document_tree → renderer` 的三段式模块划分与文档树节点组织思路，未复制任何 Rust 源码，也未使用其 `docutils.dtd`、`soextblx.dtd` 等资源文件。

## 3. moonbitlang/x@0.5.7（唯一第三方依赖）

- **项目名**：moonbitlang/x（MoonBit experimental packages；本仓库唯一第三方依赖，`moon.mod` 中为 `"moonbitlang/x@0.5.7"`）
- **仓库 / 包页**：<https://github.com/moonbitlang/x> · <https://mooncakes.io/docs/moonbitlang/x>
- **许可证全名**：**Apache License 2.0**（SPDX：`Apache-2.0`）。核对依据：Mooncakes 0.5.7 `resource.json` 的 `meta_info.license = "Apache-2.0"`（<https://assets.mooncakes.io/assets/moonbitlang/x@0.5.7/resource.json>，2026-12-22 抓取）与上游 `moon.mod` 的 `license = "Apache-2.0"`（<https://github.com/moonbitlang/x/blob/main/moon.mod>，2026-12-22 通过 GitHub API 核对）。
- **本项目使用范围/用途**：**构建/运行期 MoonBit 模块依赖，仅使用 `moonbitlang/x/fs` 子包，未修改其源码**。`src/rst/moon.pkg`（`src/rst/load.mbt`、`src/rst/include.mbt`）通过它做 `include` / `raw :file:` 的受控文件读取；`cmd/rst2html/moon.pkg`（`cmd/rst2html/main.mbt`）通过它读取输入文件与写入 `-o` 输出；`examples/diagnostics/moon.pkg`（`examples/diagnostics/main.mbt`）通过它读取诊断样例输入。除该依赖外，`moon.mod` 未引入其他第三方模块。

## Apache-2.0 归属声明

本项目自身：

```text
Copyright 2026 Xcsa-ee/moonrst contributors

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
```

关于上游归属：

- 本次核对（2026-12-15）：flying-sheep/rust-rst 仓库根目录仅见 `LICENSE-APACHE` 与 `LICENSE-MIT`，未见 `NOTICE`；Docutils 的 `COPYING.rst`/`COPYING.html` 也以许可证与例外声明为主，未见需要随项目转发的 `NOTICE` 内容。本项目未复制上游文件，因此没有需要转发的 NOTICE 内容。
- 若未来引入任何上游代码或资源，将在本文件中补充对应版权声明、许可证全文与 NOTICE 内容，并在提交信息中注明来源。
## 2026-12-25 合规复核结论

- 主许可证 Apache-2.0 为 OSI 认可许可证；唯一第三方 MoonBit 依赖 `moonbitlang/x@0.5.7` 为 Apache-2.0，与主许可证兼容，仅使用其 `fs` 子包，未修改源码。
- 参考项目 Docutils（仅开发期对拍，未复制源码/资源；例外文件中的 GPL 代码未进入本项目）与 flying-sheep/rust-rst（MIT OR Apache-2.0，仅参考分层，未复制源码/资源）均不构成本项目衍生代码；四要素（名称、链接、许可证、参考范围）见上文 §1–§3，README“参考实现范围”与“许可证与第三方合规审计”同步列出。
- 仓库内无未授权私有/商业代码、无其他参赛者代码或个人信息；`tests/fixtures/*`、`examples/samples/*` 与文档截图/录屏均为本项目自写或本项目运行产物，无第三方测试数据或不可交代来源的生成代码。详细审计与申报书逐条比对见 `docs/acceptance-audit-2026-12-25.md`、`docs/proposal-vs-repo-2026-12-25.md`。
