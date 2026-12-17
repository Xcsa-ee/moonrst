# 允许差异清单（F7.1）

差分对拍脚本：`tests/diff.py`。参考基准为 docutils 0.23.1（`writer_name="html5"`，取 `publish_parts(...)`），
被测对象为 `cmd/rst2html`（body 走 `--fragment`；文档级用例走 standalone）。

对拍口径：

1. 两侧都按 `strip_allowed()` 抹掉本清单 A 类中列出的锚点差异；
2. `tokens()` 把 HTML 拆成「标签 / 文本」序列，`<pre>` 内文本原样保留，其余文本空白归一化；
3. 逐 token 严格相等才算 PASS。

当前状态：31 个 fixture 中 29 个 PASS、2 个 SKIP（`15-date`、`19-roles-unknown`），见 `python tests/diff.py`。

> 说明：本清单只覆盖"已用 fixture 验证过"的差异；未在 fixture 中出现的构造，其差异不在本清单承诺范围内。

## 差异分类

- **A 纯输出形态差异**：合法输入下文档结构与语义等价，仅标签形态、锚点 id 或错误恢复输出不同。可保留，逐条注明。
- **B 阶段性未完成**：规范/基准中存在、当前版本尚未实现的功能。每条给出计划阶段与做法；不属于"规范不兼容"，但最终范围要求清零。
- **C 规范不兼容**：合法输入下与规范或 docutils 0.23.1 行为冲突。**当前 0 条**；此类条目不允许保留。

## A. 纯输出形态差异

| # | 差异 | docutils 输出 | 本项目输出 | 说明 |
|---|---|---|---|---|
| A1 | 目录条目 id | `<a ... id="toc-entry-1">` | 无该 id，href 直接指向节 id | 结构等价、锚点差异；目录跳转可用 |
| A2 | 脚注/引文引用 id | `id="footnote-reference-1"` / `id="citation-reference-1"` | 有，但编号可能不同 | 本项目按引用出现顺序编号，docutils 用文档级计数器；href 与定义一致，锚点差异 |
| A3 | MathML | `<math xmlns="...">…</math>` | `<span class="math">a^2</span>` / `<div class="math">…</div>` | 内容保留 TeX 文本，不引入 MathML；文本等价、标记形态不同 |
| A4 | `system_message` 结构 | `<aside class="system-message">` 内含 `ERROR/3 (<string>, line N)` 与原文 `<pre>` | `<div class="system-message">` + 兄弟 `<pre class="literal-block">`，标题不含行号 | 错误信息文本一致，DOM 形态不同；未知指令同此 |
| A5 | 目标 id 挂载 | 挂到 section/table 等元素自身 | 无 URI 内部目标挂到紧随段落；其余（含指令 `:name:`）渲染为元素前 `<span id="…">` | 锚点位置差异，引用可解析 |
| A6 | 符号脚注 id | `footnote-N` 只统计自动生成 id 的脚注 | 按同类脚注顺序计数 | 极端混合场景编号可能不同，锚点差异 |
| A7 | 装饰线冲突 | 丢弃整节内容 | 产出诊断并继续解析 | 仅非法装饰线输入；错误恢复策略不同 |
| A8 | 畸形行内标记 | 如 `:code:`x`` 的边界判定不同 | 同左 | 仅非法行内输入；错误恢复策略不同 |
| A9 | 标题层级 | 顶层小节恒 `h2` | 相同（由 `shift_levels` 实现） | 已对齐，保留为行为说明，不构成差异 |
| A10 | `<main>` 属性 | `<main id="doc-title">` | `<main>` | 锚点差异；标题 id 未回填到容器 |
| A11 | `class` 挂载点 | 一律挂元素自身 | 段落与项目符号列表挂元素自身；其它元素退化为 `<div class="…">` 包裹 | 类名保留，挂载点不同 |
| A12 | 错误路径可见性 | `report_level=5` 下不输出 `system-message`，未注册角色退化为纯文本 | 始终产出诊断节点与 `problematic` | 错误输入的可观测性差异；`15-date`、`19-roles-unknown` 因此 SKIP |
| A13 | `uri-reference` | 0.23.1 未注册该角色，静默输出原文 | 输出 `problematic` span（A14 的表现） | 复核结论：无独立差异 |
| A14 | 语法高亮不参与对拍 | 依赖 Pygments 版本 | 不实现高亮，只输出 `<pre class="code …">` + `<code>` | 对拍口径（`syntax_highlight="none"`），不是差异；结构由 fixture 27 覆盖 |
| A15 | `:stub-columns:` 超列数 / `:header-rows:` 超行数 | 丢弃整张表 | 保留表格并产出诊断 | 仅非法参数；错误恢复策略不同（不丢数据） |

## B. 阶段性未完成（含计划与顺序）

| # | 项目 | 当前状态 | 计划阶段 | 做法与理由 |
|---|---|---|---|---|
| B1 | `include` 指令（唯一缺失的标准指令） | 专用诊断分支产出 `system_message` + 原文，不产出内容 | 阶段 1（0.3.0） | **安全边界下延后实现**：只读、限定根目录、拒绝 `..` 路径穿越与绝对路径，限制文件大小与递归深度；先落地路径守卫与对拍用例，再开放文件系统 |
| B2 | `contents :backlinks:` 真实回链 | 只校验 top/entry/none 取值，输出一致；无 `toc-entry-N` id 与 `toc-backref` | 阶段 2（0.4.0） | 先给目录条目补 id，再把节标题包成 `<a class="toc-backref">`，最后按 top/entry/none 选择回链位置 |
| B3 | `raw :file:` | 按边界拒绝并报 `system_message` | 阶段 1（0.3.0） | 复用 B1 的路径守卫（限定根目录、拒绝路径穿越与绝对路径、限制大小/递归深度），再开放本地文件读取 |
| B4 | `raw :url:` | 按边界拒绝并报 `system_message` | 阶段 3（0.5.0） | `:url:` 需网络访问，做 scheme 白名单与超时/大小限制后再开放 |
| B5 | 替换定义里的 `date` | 产出诊断、替换为空文本 | 阶段 3（0.5.0） | wasm-gc 无 `now()`；由宿主注入可选时钟（`parse`/`to_html` 增加 clock 参数），无注入时保留诊断 |
| B6 | `contents :local:` 在非 section 容器内 | 层级推断退回 0（目录嵌在 blockquote/compound 内时可能列出过多条目） | 阶段 2（0.4.0） | 与 B2 同一渲染层改造：渲染期传入父链/容器栈，按真实父链取直接子节 |
| B7 | 指令 `:class:` 等选项挂载 | 白名单接受但部分未消费：topic/sidebar/epigraph/pull-quote/highlights/compound/parsed-literal/rubric/math/header/footer/line-block/target-notes/raw/table/csv-table/list-table/code 的 `:class:`；figure 的 `:figclass:`；sidebar 的 `:subtitle:` | 阶段 1（0.3.0） | 扩展节点的 class/subtitle 字段并逐元素挂载；按元素分批加 fixture |
| B8 | 文首字段列表提升为 `docinfo` | 统一渲染为 `field-list`，未提升 | 阶段 2（0.4.0） | 渲染结构差异（非锚点差异）：识别文档首个非 bibliographic 块之前的字段列表，按 docutils 规则提升为 `<dl class="docinfo">` 并补 `:Author:`/`:Version:` 等已知字段的专门标签 |
| B9 | `.. title::` 的 HTML 呈现 | 无节标题时填入 `<title>`；docutils 只存进 `document['title']`，html5 不显示 | 阶段 2（0.4.0） | 渲染结构差异：改为与 docutils 一致——`.. title::` 仅写入 `document['title']`，不再回填 `<title>`；无节标题时 `<title>` 取空串或首个节标题 |

## C. 规范不兼容项

当前 **0 条**。

原第 16 条（嵌套行内标记）已在 0.2.0 修复：行内标记从起始串到闭合串之间不再识别新的起始串，内层按字面文本处理；`**bold *emph* bold**` 现输出 `<strong>bold *emph* bold</strong>`，与 docutils 0.23.1 一致，由 `tests/fixtures/31-inline-nesting.rst` 固化。

## 复跑方式

在仓库根目录执行（`cd` 到 `rst-moonbit` 所在目录即可，路径不作硬编码）：

```powershell
$env:MOON_CLI="moon run cmd/rst2html --target wasm-gc --"
python tests/diff.py            # 全部用例
python tests/diff.py 06-tables  # 单用例
python tests/diff.py -v         # 打印上下文
```

`tests/diff.py` 需要可导入 `docutils` 的 Python（0.23.1 实测通过）。
