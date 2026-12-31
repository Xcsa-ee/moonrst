# 允许差异清单（F7.1）

差分对拍脚本：`tests/diff.py`。参考基准为 docutils 0.23.1（`writer_name="html5"`，取 `publish_parts(...)`），
被测对象为 `cmd/rst2html`（body 走 `--fragment`；文档级用例走 standalone）。

对拍口径：

1. 两侧都按 `strip_allowed()` 执行 `ALLOWED_STRIP`，当前**只剩 A3 两条数学转换规则**（`<tt class="math">`→`<span class="math">`、`<pre class="math …">`→`<div class="math …"><pre class="math literal-block">`）；A1/A9/A13 已对齐，两侧都不再删除任何 id/class/内容；
2. `tokens()` 把 HTML 拆成「标签 / 文本」序列，`<pre>` 内文本原样保留，其余文本空白归一化；
3. 逐 token 严格相等才算 PASS；错误路径与 project-only 用例走各自的专用断言（下文第 4、5 节）。

当前状态（2026-12-31，0.3.3）：在现有 **49 个 fixture** 覆盖范围内，**47 个 PASS、0 个 FAIL、2 个 SKIP**
（`15-date`、`19-roles-unknown`），`python tests/diff.py` 输出
`47 passed, 0 failed, 2 skipped, 49 total`。其中 4 个 error-path 用例（`43`–`46`）与
2 个 project-only 用例（`38`、`39`）走专用断言，仍计入 fixture 总数与通过数；
`47`–`49` 覆盖 unicode 替换定义、未闭合行内恢复、pull-quote/highlights。
MoonBit 单元测试 **185 条**（`moon test --target wasm-gc`）；覆盖率汇总
`moon coverage report -f summary` 为 `4079/4855`（约 84.0%，`src/rst` 库代码 3610/4302 约 83.9%）。

> 范围说明：本清单与对拍结果仅覆盖已纳入 fixture 的构造；未在 fixture 中出现的 RST 构造尚未逐一验证，可能存在输出差异或尚未实现，不属于本清单的兼容承诺范围。工作区《moonrst-项目申报书.md》§5.1 的“完整兼容 / 规范不兼容项 0 条”是申报书原表述（该文件不在仓库内、本轮未修改，内容仍是 0.2.1 旧快照）；仓库 README 与本文只承诺现有 49 个 fixture 覆盖范围内的对拍结论，二者口径差异见 `docs/feature-audit.md` 第 10 节与 `docs/status-2026-12-31.md`。

## 差异分类

- **A 纯输出形态差异**：合法输入下文档结构与语义等价，仅标签形态、锚点 id 或错误恢复输出不同。可保留，逐条注明。
- **B 阶段性未完成**：规范/基准中存在、当前版本尚未实现的功能。0.3.0 起 B1–B9 全部实现，当前 0 条。
- **C 规范不兼容**：合法输入下与规范或 docutils 0.23.1 行为冲突。**现有 49 个 fixture 覆盖范围内未登记（0 条）**；此类条目不允许保留。未覆盖构造不在本清单承诺范围内。

## A. 纯输出形态差异

| # | 差异 | docutils 输出 | 本项目输出 | 说明 |
|---|---|---|---|---|
| A1 | 目录条目 id 与回链 | `<a ... id="toc-entry-N">` 与节标题 `<a class="toc-backref">` | **已对齐（0.3.0，B2）**：同样输出 `toc-entry-N` 与 `toc-backref`（top/entry/none 按选项） | 保留编号仅作历史记录，不再构成差异；`strip_allowed()` 仍兼容旧规则 |
| A2 | 脚注/引文引用 id | `id="footnote-reference-1"` / `id="citation-reference-1"` | 有，但编号可能不同 | 本项目按引用出现顺序编号，docutils 用文档级计数器；href 与定义一致，锚点差异 |
| A3 | MathML | `<math xmlns="...">…</math>` | 块级 `<div class="math …"><pre class="math literal-block">TeX</pre></div>`，行内 `<span class="math">TeX</span>` | 内容保留 TeX 文本，不引入 MathML；仅形态差异。这是 `ALLOWED_STRIP` 中**唯一**保留的规则（两条正则），对应 fixture `42-math`；TeX 明文必须完全一致 |
| A4 | `system_message` 结构 | `<aside class="system-message">` 内含 `ERROR/3 (<string>, line N)` 与原文 `<pre>` | `<div class="system-message">` + 兄弟 `<pre class="literal-block">`，标题不含行号 | 错误信息文本一致，DOM 形态不同；未知指令同此 |
| A5 | 目标 id 挂载 | 挂到 section/table 等元素自身 | 无 URI 内部目标挂到紧随段落；其余（含指令 `:name:`）渲染为元素前 `<span id="…">` | 锚点位置差异，引用可解析 |
| A6 | 符号脚注 id | `footnote-N` 只统计自动生成 id 的脚注 | 按同类脚注顺序计数 | 极端混合场景编号可能不同，锚点差异 |
| A7 | 装饰线冲突 | 丢弃整节内容 | 产出诊断并继续解析 | 仅非法装饰线输入；错误恢复策略不同 |
| A8 | 畸形行内标记 | 如 `:code:`x`` 的边界判定不同 | 同左 | 仅非法行内输入；错误恢复策略不同 |
| A9 | 标题层级 | 顶层小节恒 `h2` | 相同（由 `shift_levels` 实现） | 已对齐，保留为行为说明，不构成差异 |
| A10 | `<main>` 属性 | `<main id="doc-title">` | `<main>` | 锚点差异；标题 id 未回填到容器 |
| A11 | `class` 挂载点 | 一律挂元素自身 | B7 涉及的指令已挂元素自身；其余未列元素仍退化为 `<div class="…">` 包裹 | 类名保留，挂载点差异 |
| A12 | 错误路径可见性 | `report_level=5` 下不输出 `system-message`，未注册角色退化为纯文本 | 始终产出诊断节点与 `problematic` | 错误输入的可观测性差异；`15-date`、`19-roles-unknown` 因此 SKIP |
| A13 | `uri-reference` | 0.23.1 未注册该角色，静默输出原文 | 输出 `problematic` span（A14 的表现） | 复核结论：无独立差异 |
| A14 | 语法高亮不参与对拍 | 依赖 Pygments 版本 | 不实现高亮，只输出 `<pre class="code …">` + `<code>` | 对拍口径（`syntax_highlight="none"`），不是差异；结构由 fixture 27 覆盖 |
| A15 | `:stub-columns:` 超列数 / `:header-rows:` 超行数 | 丢弃整张表 | 保留表格并产出诊断 | 仅非法参数；错误恢复策略不同（不丢数据） |

## B. 阶段性未完成（0.3.0 已全部实现）

| # | 项目 | 0.3.0 状态与实现位置 | 验证（源码 / 测试 / fixture） |
|---|---|---|---|
| B1 | `include` 指令 | **已实现**：受控只读，限定根目录、拒绝绝对路径与 `..` 穿越、单文件上限 200000 字符、递归深度上限 8；支持 `literal`/`code`/行切片/marker 切片 | `src/rst/load.mbt`、`src/rst/include.mbt`、`src/rst/directives.mbt`；`src/rst/b_features_wbtest.mbt`；`tests/fixtures/32-include.rst` + `32-include.inc.txt` |
| B2 | `contents :backlinks:` 真实回链 | **已实现**：目录条目输出 `toc-entry-N` id；节标题按 `top`/`entry`/`none` 包装 `toc-backref` 回链（默认 `entry`），导航 id 取标题 slug | `src/rst/toc.mbt`、`src/rst/node.mbt`（`TocBackref`）、`src/rst/html_detail.mbt`、`src/rst/directives.mbt`；`b_features_wbtest.mbt`；`tests/fixtures/35-contents-backlinks.rst`（另 29 含局部目录默认回链） |
| B3 | `raw :file:` | **已实现**：复用 B1 路径守卫、大小上限与受控只读，按 raw 格式输出 | `src/rst/include.mbt`（`parse_raw_directive`）；`b_features_wbtest.mbt`；`tests/fixtures/33-raw-file.rst` + `33-raw-file.html` |
| B4 | `raw :url:` | **已实现**：仅允许 `http`/`https` 且拒绝空白/控制字符；由宿主注入可选 `url_fetcher`，限制返回大小；未注入时 CLI 输出受控诊断，不静默联网。超时由宿主的 fetcher 负责 | `src/rst/load.mbt`（`url_allowed`/`fetch_guarded`）、`src/rst/include.mbt`；`b_features_wbtest.mbt`；`tests/fixtures/38-raw-url.rst`（project-only，CLI 校验受控拒绝；单测注入 fetcher 校验成功路径） |
| B5 | 替换定义里的 `date` | **已实现**：`parse_with`/`to_html_with` 增加可选 `clock` 宿主注入；未注入时保留诊断并替换为空文本；实现常用 strftime 子集（`%Y-%m-%d` 默认） | `src/rst/load.mbt`（`DateTime`/`format_datetime`/`format_today`）、`src/rst/explicit.mbt`、`src/rst/api.mbt`、`cmd/rst2html/main.mbt`（`MOONRST_TODAY` 可复现钩子）；`b_features_wbtest.mbt`；`tests/fixtures/37-date-subst.rst`（diff.py 固定时钟 2026-12-19 对拍） |
| B6 | `contents :local:` 容器层级 | **已实现**：目录替换递归进入 Section/BlockQuote/Compound/Container/Topic/Sidebar/Admonition/列表等容器，并沿真实父链传入 `parent_level` 计算局部目录直接子节 | `src/rst/toc.mbt`（`replace_in_list`/`build_contents`）；`b_features_wbtest.mbt`；`tests/fixtures/39-contents-local-container.rst`（project-only：docutils 禁止 compound 内 contents，本项目按父链生成） |
| B7 | 指令 `:class:` 等选项挂载 | **已实现**：topic/sidebar（含 `:subtitle:`）/compound/parsed-literal/rubric/math/line-block/target-notes/raw/table/csv-table/list-table/code 的 `:class:`，figure 的 `:figclass:` 挂载到元素自身或对应节点；target-notes class 按 docutils 形态挂到生成的引用标记。注：docutils 0.23.1 中 epigraph/pull-quote/highlights/header/footer 的 `option_spec` 为 None，不存在可消费的 `:class:` 选项（原清单误列，已订正） | `src/rst/html.mbt`、`src/rst/html_detail.mbt`、`src/rst/node.mbt`（`ClassedInline`）、`src/rst/directives*.mbt`、`src/rst/transform_notes.mbt`；`b_features_wbtest.mbt`；`tests/fixtures/34-class-options.rst`（逐字对拍；含 target-notes class） |
| B8 | 文首字段列表提升为 `docinfo` | **已实现**：识别文档首个非 PreBibliographic 块之前的字段列表，提升为 `<dl class="docinfo[ simple]">`；`:Author:`/`:Version:` 等规范字段输出专用标签与 class，其它字段按 `make_id` 归一化 class | `src/rst/docinfo.mbt`、`src/rst/api.mbt`、`src/rst/html.mbt`（docinfo 渲染）、`src/rst/transform.mbt`；`b_features_wbtest.mbt`；`tests/fixtures/36-docinfo.rst`（diff.py 将 `docinfo` 段拼回 body 比较） |
| B9 | `.. title::` 的 HTML 呈现 | **已实现（按 docutils 0.23.1 实测订正）**：`.. title::` 写入 `<title>`，且优先于提升的节标题；无 `.. title::` 时用提升的节标题；`.. title::` 不产生 `<h1>`。docutils 0.23.1 实测确认 `<title>` 使用 `.. title::`（原清单“不回填”描述与实测不符，已订正） | `src/rst/api.mbt`（`meta_title` 与 `<title>` 优先级）、`src/rst/node.mbt`；`src/rst/fix_wbtest.mbt`、`b_features_wbtest.mbt`；`tests/fixtures/14-title.rst`（diff.py 额外校验 standalone `<title>My Doc Title</title>`） |

## C. 规范不兼容项

在现有 46 组 fixture 覆盖范围内**未登记规范不兼容项（0 条）**。未纳入 fixture 的构造尚未逐一验证，不在本清单的兼容承诺范围内。

原第 16 条（嵌套行内标记）已在 0.2.0 修复：行内标记从起始串到闭合串之间不再识别新的起始串，内层按字面文本处理；`**bold *emph* bold**` 现输出 `<strong>bold *emph* bold</strong>`，与 docutils 0.23.1 一致，由 `tests/fixtures/31-inline-nesting.rst` 固化。

## 4. 错误路径用例（`ERROR_FIXTURES`，43–46）

docutils 在 `report_level=2` 下会把诊断渲染成 `system-message` 节点，结构与本项目的
`<div class="system-message">` 不同（A4/A12），因此这 4 个用例不做 token 全等，改为
「两侧都必须出现相同的诊断文本 + 恢复后的正文」——`compare_error()` 把 HTML 去标签、反转义、
压空白后逐条比对必需文本：

| fixture | 必需文本（docutils 侧与本项目侧都必须命中） |
|---|---|
| `43-table-error` | `Before.`、`Malformed table. Bottom border missing or corrupt.`、`After.` |
| `44-simple-table-error` | `Before.`、`Malformed table. No bottom table border found.`、`After.` |
| `45-directive-error` | `Before.`、`Unknown directive type "nosuch".`、`keep me`、`After.` |
| `46-inline-error` | `Before.`、`Unknown interpreted text role "unknownrole".`、`text`、`After.` |

这 4 条同时有单测兜底：`src/rst/table_errors_wbtest.mbt`（网格表/简单表缺底边框）与
`src/rst/defects_wbtest.mbt`、`src/rst/fix_wbtest.mbt`（未知指令/未知角色诊断文本）。
0.3.3 为 `Inline::Problematic` 带上完整诊断文本，`problematic` span 与 `messages` 不再出现两套措辞。

## 5. 项目扩展用例（`PROJECT_ONLY`，38–39）

| fixture | 为什么不与 docutils 对比 | 断言语义 |
|---|---|---|
| `38-raw-url` | `raw :url:` 需要宿主注入 fetcher，docutils 直接联网读取 | CLI 默认无网络：输出 `cannot fetch URL` 且带 `system-message`（受控拒绝，不静默联网） |
| `39-contents-local-container` | docutils 禁止 `compound` 内的 `contents :local:` | 输出 `<nav class="contents local">`，仅含复合容器内的 `#alpha`/`#beta`，不含容器外的 `#outside` |

## 复跑方式

在仓库根目录执行（`cd` 到 `moonrst` 所在目录即可，路径不作硬编码）：

```powershell
$env:MOON_CLI="moon run cmd/rst2html --target wasm-gc --"
python tests/diff.py            # 全部用例（46）
python tests/diff.py 06-tables  # 单用例
python tests/diff.py -v         # 打印上下文
```

`tests/diff.py` 需要可导入 `docutils` 的 Python（0.23.1 实测通过）；脚本内固定 `MOONRST_TODAY=2026-12-19` 并在 docutils 侧固定 `time.strftime` 时钟，使 `37-date-subst.rst` 可复现。
`SKIP` 表保留 2 条错误路径（`15-date`：docutils 在 `report_level=5` 下不输出 system-message；`19-roles-unknown`：未注册角色在 docutils 静默为文本而本项目输出 problematic span），均有对应单元测试覆盖。`PROJECT_ONLY` 表 2 条见第 5 节；`ERROR_FIXTURES` 表 4 条见第 4 节。
