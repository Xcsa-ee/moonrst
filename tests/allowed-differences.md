# 允许差异清单（F7.1）

差分对拍脚本：`tests/diff.py`。参考基准为 docutils 0.23.1（`writer_name="html5"`，取 `publish_parts(...)["body"]`），
被测对象为 `cmd/rst2html --fragment`。

对拍口径：

1. 两侧都按 `strip_allowed()` 抹掉本清单列出的差异；
2. `tokens()` 把 HTML 拆成「标签 / 文本」序列，`<pre>` 内文本原样保留，其余文本空白归一化；
3. 逐 token 严格相等才算 PASS。

当前状态：11 个 fixture 全部 PASS（`python tests/diff.py`）。

> 说明：本清单只覆盖"已用 fixture 验证过"的差异；未在 fixture 中出现的构造，其差异不在本清单承诺范围内（见 README「已知不支持项」）。

## 一、对拍期豁免（`tests/diff.py` 的 `ALLOWED_STRIP`）

| # | 差异 | docutils 输出 | 本项目输出 | 原因 |
|---|---|---|---|---|
| 1 | 目录条目 id | `<a ... id="toc-entry-1">` | 无该 id | 未实现 `toc-backref` 双向锚点 |
| 2 | 节标题回链 | `<a class="toc-backref" href="#toc-entry-1" role="doc-backlink">…</a>` 包裹标题 | 标题直接输出 | 同上 |
| 3 | 脚注引用 id | `id="footnote-reference-1"` | 有，但编号可能不同 | 编号按引用出现顺序而非 docutils 的文档级计数器 |
| 4 | 引文引用 id | `id="citation-reference-1"` | 有，但编号可能不同 | 同上 |
| 5 | 节编号 span | `<span class="sectnum">1 </span>` | 相同 | 两侧都抹掉，避免与标题文本 token 合并方式不一致 |
| 6 | MathML | `<math xmlns="http://www.w3.org/1998/Math/MathML">…</math>` | `<span class="math">a^2</span>` / `<div class="math"><pre class="math literal-block">` | 不引入 MathML 渲染，原样保留 TeX 文本 |

## 二、尚未纳入自动对拍、已知存在差异的项

| # | 差异 | 说明 |
|---|---|---|
| 7 | `raw` / `include` | `raw` 已实现：`html` 格式原样直出，其它格式丢弃（与 docutils 一致，fixture 11 覆盖）；`:file:`/`:url:` 选项按边界拒绝并报 `system_message`。`include` 仍不实现，只产出 `system_message`（§4.4 安全边界：不做文件系统语义） |
| 8 | `system_message` 结构 | docutils：`<aside class="system-message">` 内含 `ERROR/3 (<string>, line N)` 与转义后的原文 `<pre>`；本项目：`<div class="system-message">` + 兄弟节点 `<pre class="literal-block">`，标题不含行号 |
| 9 | 未知指令 | docutils 把原文 `<pre>` 嵌在 `system-message` 内；本项目的 `<pre>` 是兄弟节点 |
| 10 | 文档首字段列表 | docutils 在部分场景把文首 `:Author:` 等提升为 `docinfo`；本项目统一渲染为 `field-list` |
| 11 | 目标 id 挂载 | 无 URI 的内部目标挂到紧随段落的 `<p id="…">`；其余情况渲染 `<span id="…"></span>`。docutils 的挂载点更细（如挂到 section/table） |
| 12 | 符号脚注 id | docutils 的 `footnote-N` 计数只统计"自动生成 id"的脚注；本项目按同类脚注顺序计数，极端混合场景编号可能不同 |
| 13 | 上下装饰线冲突 | 同一装饰字符的上下样式冲突时，本项目产出 `system_message` 并继续解析；docutils 在该场景会丢弃整节内容 |
| 14 | 畸形行内标记 | 如 `:code:`x`` 这类反引号与角色错位写法，两边的边界判定不同 |
| 15 | 章节层级与 h 标签 | 顶层小节恒为 `h2`（对齐 docutils html5），文档标题走 `<title>`；单顶层节提升为文档标题时子节层级整体上移，均由 `shift_levels` 实现并已被 fixture 01/08 覆盖 |

## 三、复跑方式

```powershell
cd moonrst
$env:MOON_CLI="moon run cmd/rst2html --target wasm-gc --"
python tests/diff.py            # 全部用例
python tests/diff.py 06-tables  # 单用例
python tests/diff.py -v         # 打印上下文
```

`tests/diff.py` 需要可导入 `docutils` 的 Python（0.23.1 实测通过）。