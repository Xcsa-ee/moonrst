// reStructuredText 解析器 + HTML 渲染器（纯 MoonBit 实现）
// 分层遵循 docutils 的 Body/Explicit/Text 三状态机与 rust-rst 的
// parser → document_tree → renderer 三段式（见交付说明 §3.0）。

name = "Xcsa-ee/moonrst"

version = "0.2.0"

readme = "README.md"

repository = "https://github.com/Xcsa-ee/moonrst"

license = "Apache-2.0"

keywords = [ "restructuredtext", "rst", "parser", "html", "docutils" ]

// 默认构建目标：本机与 CI 主门禁都用 wasm-gc。
// native 依赖 C 工具链（Windows 需 MSVC Build Tools），由 CI 的 native job 显式指定。

preferred_target = "wasm-gc"

description = "纯 MoonBit 实现的 reStructuredText 解析与 HTML5 渲染库（对齐 docutils 0.23.1 行为）"

import {
  "moonbitlang/x@0.5.7",
}
