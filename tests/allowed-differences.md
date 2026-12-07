# 允许差异清单（F7.1）

差分对拍脚本：`tests/diff.py`。参考基准为 docutils 0.23.1（`writer_name="html5"`，取 `publish_parts(...)["body"]`），
被测对象为 `cmd/rst2html --fragment`。

对拍口径：

1. 两侧都按 `strip_allowed()` 抹掉本清单列出的差异；
2. `tokens()` 把 HTML 拆成「标签 / 文本」序列，`<pre>` 内文本原样保留，其余文本空白归一化；
3. 逐 token 严格相等才算 PASS。

当前状态：29 个 fixture 中 27 个 PASS、2 个 SKIP（`15-date`、`19-roles-unknown`），见 `python tests/diff.py`。

> 说明：本清单只覆盖"已用 fixture 验证过"的差异；未在 fixture 中出现的构造，其差异不在本清单承诺范围内（见 README「已知不支持项」）。

## 一、对拍期豁免（`tests/diff.py` 的 `ALLOWED_STRIP`）

| # | 差异 | docutils 输出 | 本项目输出 | 原因 |
|---|---|---|---|---|
| 1 | 目录条目 id | `<a ... id="toc-entry-1">` | 无该 id | 未实现 `toc-backref` 双向锚点 |
| 2 | 节标题回链 | `<a class="toc-backref" href="#toc-entry-1" role="doc-backlink">…</a>` 包裹标题 | 标题直接输出 | 同上。因回链未实现，`contents :backlinks:` 只做取值校验（top/entry/none），三种取值输出一致 |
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
| 11 | 目标 id 挂载 | 无 URI 的内部目标挂到紧随段落的 `<p id="…">`；其余情况渲染 `<span id="…"></span>`。docutils 的挂载点更细（如挂到 section/table）；指令的 `:name:` 复用同一策略，渲染为元素前的 `<span id="…"></span>` |
| 12 | 符号脚注 id | docutils 的 `footnote-N` 计数只统计"自动生成 id"的脚注；本项目按同类脚注顺序计数，极端混合场景编号可能不同 |
| 13 | 上下装饰线冲突 | 同一装饰字符的上下样式冲突时，本项目产出 `system_message` 并继续解析；docutils 在该场景会丢弃整节内容 |
| 14 | 畸形行内标记 | 如 `:code:`x`` 这类反引号与角色错位写法，两边的边界判定不同 |
| 15 | 章节层级与 h 标签 | 顶层小节恒为 `h2`（对齐 docutils html5），文档标题走 `<title>`；单顶层节提升为文档标题时子节层级整体上移，均由 `shift_levels` 实现并已被 fixture 01/08 覆盖 |
| 16 | 嵌套行内标记 | `**bold *emph* bold**`：docutils 把内层 `*emph*` 当普通文本，本项目按嵌套解析（输出 `<strong>bold <em>emph</em> bold</strong>`）。**这是刻意保留的差异**：本项目的行为更符合 Markdown/CommonMark 直觉，不为对齐基准而模仿 docutils 的怪癖 |
| 17 | `.. title::` | docutils 只把参数存进 `document['title']`，html5 输出里完全看不到；本项目在没有节标题时拿它填 `<title>` |
| 18 | `<main>` 属性 | docutils 输出 `<main id="doc-title">`；本项目输出 `<main>`（标题 id 未回填到容器） |
| 19 | `class` 的挂载点 | 段落与项目符号列表合并到元素自身标签；其它元素退化为 `<div class="…">` 包裹。docutils 一律挂元素自身 |
| 20 | 错误路径的可见性 | docutils 在 `report_level=5` 下连 `system-message` 都不输出、未注册角色退化为纯文本；本项目始终产出诊断节点与 `problematic`，便于定位问题。`15-date`、`19-roles-unknown` 因此不参与自动对拍 |
| 21 | 替换定义里的 `date` | docutils 用系统时钟 + strftime 渲染当天日期；本项目运行在 wasm-gc，`moonbitlang/core` 与 `moonbitlang/x` 均无 `now()`，取不到时间。**决定明确不支持**：产出诊断并以空文本替换，不回显 `%Y-%m-%d` 冒充结果（见 README「已知不支持项」） |
| 22 | `uri-reference` 不是角色 | 复核结论：docutils 0.23.1 的 `roles.py` 未注册 `uri-reference`，`:uri-reference:`x`` 两侧都不是角色——docutils 静默输出原文，本项目输出 `problematic` span（即第 20 条的表现），**无独立差异**，不需单独登记处理。`target__` 匿名引用在目标数量匹配时两侧输出完全一致（fixture 24/25 覆盖），不匹配时同样落到第 20 条 |
| 23 | 语法高亮不参与对拍 | `tests/diff.py` 固定 `settings_overrides["syntax_highlight"] = "none"`。本项目不实现语法高亮（`code` 只输出 `<pre class="code …">` + `<code>`），而 docutils 的高亮结果依赖 Pygments 版本与词法表，纳入对拍会让结果随环境漂移。**这是设计选择，不是漏测**：`code` 指令的结构（类名、`literal-block`、`:number-lines:` 行号）由 fixture 27 覆盖，高亮交互明确不在覆盖范围 |
| 24 | `:stub-columns:` 超过列数 / `:header-rows:` 超过行数 | docutils 丢弃整张表（正文为空）；本项目保留表格并产出 `system_message` 诊断 | 刻意选择不丢数据：非法参数下仍渲染已解析出的表格，避免用户内容整段消失。错误路径未纳入自动对拍 |
| 25 | `contents :local:` 嵌在 blockquote/compound 内 | docutils 按真实父链推断容器层级，只列当前容器的直接子节；本项目 `:local:` 只递归 `section`，目录嵌在非 section 容器（blockquote/compound）内时层级推断退回 0 | 该场景无 fixture，属已知盲区；常规节内 `:local:` 由 fixture 29 覆盖 |

## 三、复跑方式

在仓库根目录执行（`cd` 到 `rst-moonbit` 所在目录即可，路径不作硬编码）：

```powershell
$env:MOON_CLI="moon run cmd/rst2html --target wasm-gc --"
python tests/diff.py            # 全部用例
python tests/diff.py 06-tables  # 单用例
python tests/diff.py -v         # 打印上下文
```

`tests/diff.py` 需要可导入 `docutils` 的 Python（0.23.1 实测通过）。