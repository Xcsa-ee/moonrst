# 核心功能 → 源码 / 测试 / README 映射（验收审计）

本表逐条对应项目申报书 §四「拟实现的核心功能（已交付）」，把每个功能点落到**可点开的源码符号、可运行的测试名、README 小节**，用于验收时免去人工翻查。

- 申报书原文不在本仓库内（工作区文件 `moonrst-项目申报书.md`），本轮**未修改任何申报书文件**；本表只做只增不改的对齐登记。
- 测试名指 `src/rst/*_wbtest.mbt` 里的 `test "..."` 名称，可 `grep` 定位；fixture 指 `tests/fixtures/*.rst`，由 `python tests/diff.py` 与 docutils 0.23.1 逐 token 对拍。
- 当前基线（2026-12-31，版本 0.3.3）：**185 条 MoonBit 单测**（`src/rst/*_wbtest.mbt` 177 条 + `cmd/rst2html/cli_wbtest.mbt` 8 条）、**49 个对拍 fixture**、`tests/diff.py` 为 `47 passed, 0 failed, 2 skipped, 49 total`、覆盖率 `4079/4855`（约 84.0%）、CI 三个 job（`wasm-gc` / `native` / `docutils`）均 success；统一口径见 `docs/status-2026-12-31.md`。

## 1. L1 行预处理

| 申报书条目 | 源码符号 | 测试名 | README 小节 |
|---|---|---|---|
| 行切分 | `src/rst/preprocess.mbt` `normalize_lines`、`preprocess` | `F1.1 尾随空白裁剪` | 「功能范围」表 L1 行 |
| CRLF/CR 归一 | `preprocess.mbt` `normalize_lines` | `F1.3 行尾统一` | 同上 |
| BOM 剥离 | `preprocess.mbt` `preprocess` | `F1.6 BOM 剥离`（`acceptance_audit_wbtest.mbt`） | 同上 |
| 制表符 8 列展开 | `preprocess.mbt` `expand_tabs`、`count_indent` | `F1.2 制表符展开` | 同上 |
| 公共缩进剥离 | `preprocess.mbt` `dedent_lines` | `F1.4 公共缩进剥离`、`F1.5 空行归一` | 同上 |

## 2. L2 块级与显式

| 申报书条目 | 源码符号 | 测试名 / fixture | README 小节 |
|---|---|---|---|
| 节与标题 | `markup_block.mbt` `try_section`、`peek_section_level`、`style_level`；`block.mbt` `parse_sequence` | `F2.1 节与标题`、`F2.2 层级冲突检测`；fixture `01-sections` | 「功能范围」L2 块级 |
| 段落 | `block.mbt` `parse_paragraph_into`、`join_lines` | `F2.3 段落合并` | 同上 |
| 项目符号列表 | `block_lists.mbt` `parse_bullet_list`、`list_simple`、`item_is_simple`、`collect_item` | `F2.4 项目符号列表`、`F2.4 ul 压制 simple 且 ol 不压制`；fixture `02-lists`、`41-nested-lists` | 同上 |
| 枚举列表 | `block_lists.mbt` `parse_enum_list`；`markup.mbt` `enum_continue` | `F2.5 枚举列表`、`F2.5 嵌套枚举列表渲染 simple`、`F2.5 list_simple 接受段落加嵌套 simple 枚举列表`；fixture `41-nested-lists` | 同上 |
| 定义列表 | `block_lists.mbt` `parse_def_list`、`def_list_simple`、`split_classifier` | `F2.6 定义列表`；fixture `03-deflist-fieldlist` | 同上 |
| 字段列表 / 选项列表 | `block_lists.mbt` `parse_field_list`、`field_list_simple`、`parse_option_list` | `F2.7 字段列表`、`F2.8 选项列表`；fixture `09-optionlist-literal` | 同上 |
| 块引用 | `block.mbt` `take_indented_run` | `F2.9 块引用` | 同上 |
| 行块 | `markup_block.mbt` `parse_line_block`、`build_line_items` | `F2.10 行块`；fixture `20-line-block` | 同上 |
| 字面块 / 引用式字面块 | `block.mbt` `literal_block_after`、`literal_text` | `F2.11 字面块`、`F2.12 引用式字面块` | 同上 |
| doctest | `markup_block.mbt` `parse_doctest` | `F2.13 doctest 块` | 同上 |
| 过渡线 | `markup_block.mbt` `starts_new_block` 分支 | `F2.14 过渡线` | 同上 |
| 网格表 / 简单表 | `table.mbt` `parse_grid_table`、`parse_simple_table`、`build_grid_row`、`split_simple_rows` | `F2.15 网格表`、`F2.16 简单表`；fixture `06-tables`、`40-table-spans`、`43-table-error`、`44-simple-table-error` | 同上 |
| 注释 | `explicit.mbt` `is_explicit_start`、`parse_explicit` | `F2.19 注释`、`F2.20 空注释` | L2 显式与指令 |
| 链接目标（含间接目标） | `explicit.mbt` `parse_target`；`transform.mbt` `deref_uri` | `P0-1 间接目标解析到 URI`、`F5.2 引用解析`；fixture `17-indirect-target` | L3 |
| 脚注与引文定义 | `explicit.mbt` `parse_footnote_def`、`foot_kind_of` | `F4.5 脚注与引文引用`、`F5.3 脚注编号` | L3 |
| 替换定义 | `explicit.mbt` `parse_substitution_def`、`unicode_escape` | `F4.6 替换引用`、`缺陷3 unicode 替换定义可用`；fixture `18-replace-multiline`、`37-date-subst` | L2 显式与指令 |
| 指令分派 | `directives.mbt` `parse_directive`、`wrappable_name` | `F3.1 指令骨架`、`F3.2 指令注册表`、`F2.18 未知指令保留原文`；fixture `45-directive-error` | L2 显式与指令 |

## 3. L2 指令（逐个）

分派入口统一为 `directives.mbt` `parse_directive`，选项白名单在 `directives_options.mbt` `allowed_options`。

| 申报书列出的指令 | 实现位置 | 测试名 / fixture |
|---|---|---|
| 9 种提示块（`note`/`attention`/`caution`/`danger`/`error`/`hint`/`important`/`tip`/`warning`） | `directives.mbt` `parse_directive` 提示块分支；`html_detail.mbt` `admonition_classes` | `F3.4 提示块`、`F3.4 九种标准提示块全部可解析`；fixture `07-admonitions-images` |
| `admonition` | 同上 | `F3.4 提示块` |
| `image` / `figure` | `directives.mbt`；`directives_options.mbt` `image_from_opts`、`parse_figure`、`col_widths` | `F3.6 图片与图`、`缺陷2 figure figwidth 生效`；fixture `07-admonitions-images` |
| `code` / `code-block` | `directives_code.mbt` `parse_code_directive` | `F3.7 代码与字面指令`、`缺陷2 code number-lines 输出行号` |
| `table` | `directives_options.mbt` `table_block` 相关分支 + `table.mbt` | `F3.3 表格类指令`、`P1 table align 输出 class`；fixture `28-table-options` |
| `csv-table` | `table_csv.mbt` `parse_csv_table`、`CsvDialect::*` | `缺陷1 csv-table delim 切分` 等 7 条；fixture `26-csv-delim` |
| `list-table` | `table_csv.mbt` `parse_list_table`、`mark_stub_rows` | `P1 list-table stub 与 align 生效`、`缺陷2 list-table widths 输出 colgroup` |
| `contents` | `directives.mbt` + `toc.mbt` `build_contents`、`apply_backlinks`、`apply_placeholders` | `F5.4 目录生成`、`B2 contents backlinks top/entry/none`、`B6 contents local 在 compound 容器内按父链生成`；fixture `08-toc`、`23-contents-depth`、`35-contents-backlinks`、`39-contents-local-container` |
| `sectnum` | `toc.mbt` `number_sections`、`section_number` | `F5.5 节编号`、`P2 sectnum start 从指定值编号`；fixture `29-contents-sectnum` |
| `class` | `directives_options.mbt` `maybe_class`；`html.mbt` `Classed` 分支 | `P2-5 class 指令作用于下一段落`、`B7 指令 class 选项挂载`；fixture `12-class`、`34-class-options` |
| `header` / `footer` | `directives.mbt` + `api.mbt` `render_document` | `P2-5 header footer 不进片段`、`P2-5 header footer 渲染到 standalone`；fixture `13-header-footer` |
| `title` | `api.mbt` `promote_title`；`directives.mbt` | `B9 title 指令与节标题优先级`、`P2-4 standalone 输出 title 与 subtitle`；fixture `14-title`、`25-title-after-target` |
| `line-block` | `markup_block.mbt` `parse_line_block` | `P1-4 line-block 指令`、`P1-4 line-block 空行输出 br` |
| `default-role` / `role` | `roles_state.mbt` `base_tag`、`role_known`、`define_role`；`inline_roles.mbt` `parse_role_spec` | `P1-4 default-role 生效`、`P1-4 role 自定义角色`；fixture `21-default-role`、`22-role` |
| `raw`（html / `:file:` / `:url:`） | `include.mbt` `parse_raw_directive`、`wrap_raw_class`；`load.mbt` `read_guarded`、`fetch_guarded` | `F3.7 raw html 原样输出`、`B3 raw :file: 读取受控相对文件`、`B4 raw :url: 宿主注入 fetcher 时读取`；fixture `11-raw`、`33-raw-file`、`38-raw-url`（project-only） |
| `target-notes` | `transform_notes.mbt` `apply_target_notes`、`mark_ref` | `F5.6 target-notes 无目标时不产出`、`F5.6 target-notes 引用目标生成脚注`；fixture `10-target-notes` |
| `unicode`（替换定义） | `explicit.mbt` `parse_substitution_def` → `unicode_escape`（支持 `0x..`/`0X..` 十六进制、`&#..;` 与十进制码位） | `缺陷3 unicode 替换定义可用` | README「功能范围」L2 显式与指令（本轮补齐，见 §8） |
| `meta` | `directives.mbt` `parse_meta`；`api.mbt` `render_meta` | `meta standalone 与 fragment`、`meta 块顺序：块间逆序、块内正序`；fixture `30-meta` |
| `include`（受控只读） | `include.mbt` `parse_include`、`apply_include_slice`；`load.mbt` `resolve_guarded` | `B1 include 读取受控相对文件`、`B1 include 拒绝路径穿越与绝对路径`；fixture `32-include` |
| `date`（宿主时钟） | `explicit.mbt` `SubstValue`；`load.mbt` `format_today`、`parse_iso_date` | `B5 date 替换使用宿主注入时钟`、`B5 date 无时钟保留诊断且不回显格式串`；fixture `15-date`（SKIP，错误路径） |
| 其余规范指令（`parsed-literal`/`math`/`rubric`/`topic`/`sidebar`/`epigraph`/`pull-quote`/`highlights`/`container`/`compound`/`replace`） | `directives.mbt` 对应分支 | `F3.5 版式类指令`、`F3.9 文档部件`；fixture `42-math` |

## 4. L2 行内

| 申报书条目 | 源码符号 | 测试名 | README 小节 |
|---|---|---|---|
| 强调/加粗 | `inline.mbt` `Inliner::star`、`find_close_star` | `F4.1 强调与加粗` | 「功能范围」L2 行内 |
| 行内字面 | `inline.mbt` `Inliner::literal_markup`、`char_units` | `F4.2 行内字面` | 同上 |
| 解释文本与角色 | `inline.mbt` `Inliner::interpreted_text`；`inline_roles.mbt` `parse_role_name`、`apply_role`、`apply_builtin_role` | `F4.3 解释文本与角色`、`P3-6 uri-reference 角色保留原文` | 同上 |
| 命名/匿名/内联引用 | `inline_roles.mbt` `Inliner::reference`、`make_reference`、`normalize_name`；`transform.mbt` `resolve_named`、`resolve_anon` | `F4.4 引用`、`F5.2 引用解析`；fixture `24-anonymous-ref` | L3 |
| 脚注与引文引用 | `inline_roles.mbt` `Inliner::footnote`、`classify_footnote`；`transform_foot.mbt` `resolve_foot`、`relabel_footnotes` | `F4.5 脚注与引文引用`、`F5.3 符号脚注按顺序分配` | L3 |
| 替换引用 | `inline_roles.mbt` `Inliner::substitution`；`transform.mbt` `expand_substitution` | `F4.6 替换引用`、`F5.1 替换循环终止并给出诊断` | L3 |
| 上标/下标 | `inline.mbt` `Inliner::run` 上下标分支 | `F4.7 上标与下标` | L2 行内 |
| 转义 | `inline.mbt` `Inliner::escape`、`unescape_inline` | `F4.11 转义` | 同上 |
| 未闭合恢复 | `inline.mbt` `find_pat`、`left_ok`/`right_ok` | `F4.13 未闭合标记恢复` | 同上 |
| 行内标记不嵌套 | `inline.mbt` `parse_inline`、`has_markup` | `F4.12 行内嵌套限制`、`inline 不嵌套，内层为字面文本`；fixture `31-inline-nesting` | 同上 |
| 未注册角色诊断 | `inline_roles.mbt` `role_known`、`Problematic` 产出 | `P3-6 anonymous-reference 角色报未知角色`；fixture `19-roles-unknown`（SKIP）、`46-inline-error`（error-path） | 同上 |

## 5. L3 变换

| 申报书条目 | 源码符号 | 测试名 |
|---|---|---|
| 替换展开（深度上限 8） | `transform.mbt` `expand_substitution`、`TransformCtx::new` | `F5.1 替换展开`、`F5.1 替换循环终止并给出诊断` |
| 引用解析 | `transform.mbt` `resolve_inlines`、`resolve_inline`、`deref_uri` | `F5.2 引用解析` |
| 脚注编号与符号序列 | `transform_foot.mbt` `resolve_foot`、`emit_fn_ref`、`record_backlink` | `F5.3 脚注编号`、`F5.3 符号脚注按顺序分配` |
| 目录 | `toc.mbt` `build_contents`、`collect_entry_links`、`lookup_link` | `F5.4 目录生成` |
| 节编号 | `toc.mbt` `number_sections`、`section_number`、`join_dot` | `F5.5 节编号` |
| `target-notes` 反向脚注 | `transform_notes.mbt` `apply_target_notes`、`count_footnotes`、`mark_in_inlines` | `F5.6 target-notes 引用目标生成脚注` |
| docinfo 提升 | `docinfo.mbt` `promote_docinfo`、`normalized_field_name`、`biblio_inline_field` | `B8 文首字段列表提升为 docinfo`；fixture `36-docinfo` |
| 变换可组合 | `api.mbt` `render_document` | `F5.7 变换可组合` |

## 6. L4 HTML 渲染

| 申报书条目 | 源码符号 | 测试名 |
|---|---|---|
| 标签与类名映射 | `html.mbt` `HtmlWriter::render_block`；`html_detail.mbt` `join_classes`、`admonition_classes` | `F6.1 元素标签映射`、`F6.4 类名与 id` |
| `& < >` 转义 | `html_escape.mbt` `esc`、`esc_attr` | `F6.2 文本转义` |
| standalone / fragment | `api.mbt` `to_html`、`to_html_with`、`render_document` | `F6.3 standalone 与片段` |
| class / id | `html.mbt` `Classed`、`Named` 分支；`id.mbt` `make_id`、`unique_id` | `F6.4 类名与 id`、`P3 name 生成 id 并可被引用` |
| colspan / rowspan | `html_table.mbt` `render_table_ext`；`html_colgroup.mbt` | `F6.5 表格渲染`；fixture `40-table-spans` |
| 诊断渲染 | `html.mbt` `SystemMessage` 分支；`Document.messages` | `F6.6 诊断渲染`；fixture `43`/`44`/`45`/`46`（error-path） |
| `meta` 写入 head | `api.mbt` `render_meta` | `meta standalone 与 fragment`；fixture `30-meta` |

## 7. 工程项

| 申报书条目 | 落地位置 | 验证方式 |
|---|---|---|
| 单测 | `src/rst/*_wbtest.mbt` + `cmd/rst2html/cli_wbtest.mbt`（当前 185 条） | `moon test --target wasm-gc` |
| fixture | `tests/fixtures/*.rst`（当前 49 个） | `python tests/diff.py` |
| CLI 端到端 | `cmd/rst2html/`、`tests/cli_test.py` | `python tests/cli_test.py` |
| 工程自检 | `tests/engineering_check.py`（0.3.3 起实际运行示例并校验输出，见 §8） | `python tests/engineering_check.py` |
| CI（申报书原写“双 job”；现为三 job） | `.github/workflows/ci.yml`（`wasm-gc` / `native` / `docutils`） | GitHub Actions（最新 master run `52946809992` 三 job success） |
| 示例 | `examples/*.sh`、`examples/*.ps1`、`examples/scenario_*/` | `tests/engineering_check.py` 实跑 |
| Apache-2.0 | `LICENSE`、`moon.mod`、`THIRD_PARTY_NOTICES.md` | `tests/engineering_check.py` |

## 8. 与申报书快照的数字差异（只登记，不改申报书）

申报书 §四/§八 的数字是 **0.2.1 时期快照**（129 单测、31 fixture、`diff.py` 29 PASS + 2 SKIP / 31、20 个提交）。当前仓库已推进到 0.3.3：

| 项 | 申报书快照 | 当前实测 |
|---|---|---|
| MoonBit 单测 | 129 | 185 |
| 对拍 fixture | 31 | 49 |
| `tests/diff.py` | 29 PASS + 2 SKIP / 31 | 47 passed, 0 failed, 2 skipped / 49 |
| 发布版本 | 0.2.1 | 0.3.3 |
| CI job | 双 job | 三 job（`wasm-gc` / `native` / `docutils`） |

两条 SKIP 仍是申报书 §5.1 允许的错误路径差异（`15-date`、`19-roles-unknown`），另有 4 个 error-path fixture 与 2 个 project-only fixture 走专用断言，理由见 `tests/allowed-differences.md`。

README 缺口补正记录：

- `unicode` 指令（替换定义内码位转义）此前只体现在 `src/rst/explicit.mbt` 与 `缺陷3 unicode 替换定义可用` 测试里，README「功能范围」未列出；0.3.3 已在 L2 显式与指令行补上 `unicode` 及 `date` 的宿主时钟说明。
- 本轮修复 `41-nested-lists`：`<ol>` 的 `simple` 类此前被 `<ul>` 的父级状态错误压制，嵌套枚举列表缺 `simple`（详见 `CHANGELOG.md` 0.3.3 节）。

## 9. 验收矩阵：申报书 §4 → 源码 → 测试 / fixture / CI 证据 → 状态（2026-12-31）

> 状态口径：**已确认** = 源码符号可定位 + 至少一条真实计算单测 + 有 fixture 对拍或专用断言（error-path / project-only）+ CI 三 job 通过；**存疑** = 源码与单测存在，但缺少固定 fixture 回归或仅有临时对拍；**待验证** = 只有指令分派/选项入口，未找到对应单测或 fixture。
>
> CI 证据统一为：`wasm-gc` job 运行全部 MoonBit 单测（185/185）、fmt/check/build/覆盖率与无本机绝对路径扫描；`docutils` job 运行 `tests/cli_test.py`、`tests/engineering_check.py` 与 `tests/diff.py`（47 passed / 0 failed / 2 skipped / 49 total）；`native` job 运行 native build/test。最新已确认基线 run 记录见 `docs/status-2026-12-31.md`；tag `v0.3.3` run `52925806662` 三 job 全部 success。

| 申报书 §4 条目 | 源码 | 测试 / fixture / CI 证据 | 状态 |
|---|---|---|---|
| **L1**：行切分、CRLF/CR 归一、BOM 剥离、制表符 8 列展开、公共缩进剥离 | `src/rst/preprocess.mbt` `normalize_lines` / `preprocess` / `expand_tabs` / `dedent_lines` | 单测 `F1.1`–`F1.6`；fixture 01/02/05 等；CI：wasm-gc 单测 + docutils 对拍 | 已确认 |
| **L2 块级**：节与标题、段落 | `markup_block.mbt` `try_section`/`peek_section_level`；`block.mbt` `parse_sequence`/`parse_paragraph_into` | 单测 `F2.1`–`F2.3`；fixture 01/08/14/16/25/29/35；CI：wasm-gc + docutils | 已确认 |
| **L2 块级**：项目符号/枚举/定义/字段/选项列表 | `block_lists.mbt` `parse_bullet_list`/`parse_enum_list`/`parse_def_list`/`parse_field_list`/`parse_option_list`、`list_simple` | 单测 `F2.4`–`F2.8`、`F2.5 list_simple` 组；fixture 02/03/09/41；CI：wasm-gc + docutils | 已确认 |
| **L2 块级**：块引用、行块、字面块、doctest、过渡线 | `block.mbt` `take_indented_run`/`literal_block_after`；`markup_block.mbt` `parse_line_block`/`parse_doctest`/`starts_new_block` | 单测 `F2.9`–`F2.14`；fixture 05（Quote/Line block/Literal/Doctest 等）、01、20；CI：wasm-gc + docutils | 已确认 |
| **L2 块级**：网格表、简单表 | `table.mbt` `parse_grid_table`/`parse_simple_table`/`is_grid_separator`；`html_table.mbt` | 单测 `F2.15`/`F2.16`、`table_errors_wbtest.mbt`；fixture 06/40/43/44；CI：wasm-gc + docutils（43/44 为 error-path 专用断言） | 已确认 |
| **L2 显式**：注释、链接目标（含间接）、脚注引文、替换定义、指令分派 | `explicit.mbt`、`transform.mbt` `deref_uri`、`directives.mbt` | 单测 `F2.17`–`F2.20`、`P0-1`、`F4.4`–`F4.6`、`F5.2`/`F5.3`；fixture 04/10/17/18/24/25/31/37/45/46；CI：wasm-gc + docutils（45/46 为 error-path） | 已确认 |
| **L2 指令**：9 种提示块及 `admonition` | `directives.mbt` 提示块分支；`html_detail.mbt` `admonition_classes` | 单测 `F3.4`、`F3.4 九种标准提示块全部可解析`；fixture 07；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：`image` / `figure` | `directives.mbt`、`directives_options.mbt` `image_from_opts`/`parse_figure` | 单测 `F3.6`、`缺陷2 figure figwidth 生效`、`B7`；fixture 07/27/34；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：`code` / `code-block` | `directives_code.mbt` `parse_code_directive` | 单测 `F3.7`、`缺陷2 code number-lines`；fixture 05/27/34；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：`table` / `csv-table` / `list-table` | `directives_options.mbt`、`table_csv.mbt` `parse_csv_table`/`parse_list_table` | 单测 `F3.3`、`缺陷1`/`缺陷2`、`P1`、`F2.17`；fixture 06/26/27/28/34/40；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：`contents` / `sectnum` | `directives.mbt`、`toc.mbt` `build_contents`/`number_sections`/`apply_backlinks` | 单测 `F5.4`/`F5.5`、`B2`/`B6`、`P2`；fixture 08/23/29/35/39（39 为 project-only）；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：`class` / `header` / `footer` / `title` / `line-block` / `default-role` / `role` | `directives.mbt`、`directives_options.mbt`、`api.mbt` `promote_title`、`roles_state.mbt`、`inline_roles.mbt`、`markup_block.mbt` | 单测 `P2-5`、`B7`/`B9`、`P1-4`；fixture 12/13/14/20/21/22/25/34；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：`raw`（html） | `include.mbt` `parse_raw_directive`/`wrap_raw_class` | 单测 `F3.7 raw` 组；fixture 11；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：`target-notes` | `transform_notes.mbt` `apply_target_notes`/`mark_ref` | 单测 `F5.6` 组、`notes_wbtest.mbt`、`COV transform_notes`；fixture 10/34；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：`unicode`（替换定义内码位转义） | `explicit.mbt` `parse_substitution_def` → `unicode_escape` | 单测 `缺陷3 unicode 替换定义可用`；fixture `47-unicode-subst`（`0xA9`/`0x263A`，docutils 对拍）；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：`meta` | `directives.mbt` `parse_meta`；`api.mbt` `render_meta` | 单测 `meta standalone 与 fragment`、`meta 续行...`、`meta_order_wbtest.mbt`；fixture 30；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：`replace` 替换定义 | `explicit.mbt`、`directives.mbt`、`transform.mbt` | 单测 `F3.9`、`F4.6`、`P1-3 多行 replace`、`F5.1`；fixture 04/18；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：其余版式指令（`parsed-literal` / `math` / `rubric` / `topic` / `sidebar` / `epigraph` / `container` / `compound`） | `directives.mbt`、`directives_options.mbt` | 单测 `F3.5`、`F3.7`、`B7`；fixture 05/09/34/42；CI：wasm-gc + docutils | 已确认 |
| **L2 指令**：`pull-quote` / `highlights`（README 列出，§4 未单列） | `directives.mbt` 分派、`directives_options.mbt` 白名单 | 单测 `F3.5 pull-quote 与 highlights 指令`；fixture `49-pull-quote-highlights`（docutils 对拍）；CI：wasm-gc + docutils | 已确认 |
| **L2 行内**：强调/加粗、行内字面、解释文本与角色、引用、脚注引文引用、替换引用、上下标、缩写、数学/代码/原文、转义、行内不嵌套 | `inline.mbt`、`inline_roles.mbt`、`roles_state.mbt` | 单测 `F4.1`–`F4.12`、`P3-6`、`inline 不嵌套`；fixture 04/10/17/19/21/22/24/31/42/46；CI：wasm-gc + docutils（19 SKIP 为错误路径，46 error-path） | 已确认 |
| **L2 行内**：未闭合标记恢复 | `inline.mbt` `find_pat`/`left_ok`/`right_ok` | 单测 `F4.13 未闭合标记恢复`；fixture `48-unclosed-inline`（docutils 对拍）；CI：wasm-gc + docutils | 已确认 |
| **L3**：替换展开（深度 8）、引用解析、脚注编号与符号序列、目录、节编号、target-notes、docinfo 提升 | `transform.mbt`、`transform_foot.mbt`、`transform_notes.mbt`、`toc.mbt`、`docinfo.mbt` | 单测 `F5.1`–`F5.7`、`F5.1 替换循环终止`、`F5.3 符号脚注`、`B2`/`B5`/`B6`/`B8`、`P0-1`；fixture 08/10/14/16/17/18/23/24/29/35/36/37/39；CI：wasm-gc + docutils | 已确认 |
| **L4**：标签与类名映射、`& < >` 转义、standalone/fragment、class/id、colspan/rowspan、诊断渲染、`meta` 写入 head | `html.mbt`、`html_detail.mbt`、`html_table.mbt`、`html_colgroup.mbt`、`html_escape.mbt`、`api.mbt` | 单测 `F6.1`–`F6.6`、`P3 name`、`F1.6`；fixture 04/06/07/12/13/14/16/30/34/40/43–46；CI：wasm-gc + docutils | 已确认 |
| **工程**：单测、fixture、CLI、工程自检、CI、示例、Apache-2.0 | `src/rst/*`、`tests/cli_test.py`、`tests/engineering_check.py`、`.github/workflows/ci.yml`、`examples/`、`LICENSE` | 185 单测；49 fixture；`cli_test.py`；`engineering_check.py`（实跑 8 组示例）；三 job（wasm-gc/native/docutils）；Apache-2.0；CI：最新三 job success（见 status 文档） | 已确认 |
| **§5.1 完整兼容声明**：对 RST 规范完整兼容、规范不兼容项 0 条 | 无单一源码符号（是范围声明） | 仅由 49 个 fixture 的对拍结果（47 passed / 0 failed / 2 skipped）与 A 类 15 条差异清单支撑；未覆盖构造未逐一验证 | 存疑（范围大于证据） |

## 10. 边界说明：§5.1 “完整兼容声明”目前仅由 49 个 fixture 支撑

1. 工作区 `moonrst-项目申报书.md`（仓库外只读文件，本轮未修改）§5.1 写有“对 reStructuredText Markup Specification 完整兼容，**规范不兼容项 0 条**”，允许保留差异仅限 `tests/allowed-differences.md` 的 A 类 15 条；同文件 §4/§8 的数字仍是 0.2.1 旧快照（129 单测、31 fixture、20 提交、双 job），与当前仓库（0.3.3、185 单测、49 fixture、三 job）不同。
2. 仓库 README、`tests/allowed-differences.md` 与 `docs/status-2026-12-31.md` 当前**只承诺 49 个 fixture 覆盖范围**内的 docutils 0.23.1 对拍结果：47 passed、0 failed、2 skipped（`15-date`、`19-roles-unknown` 为错误路径约定），另有 4 个 error-path（43–46）与 2 个 project-only（38–39）专用断言；对未纳入 fixture 的 RST 构造明确“不做逐项兼容承诺”。
3. 因此：`tests/allowed-differences.md` 中“49 个 fixture 覆盖范围内规范不兼容项 0 条”是**范围受限的登记结论**，不等于对全部 RST 规范构造的逐项证明；§9 矩阵中的 `unicode`、未闭合行内恢复、`pull-quote`/`highlights` 已通过 fixture 47–49 与新增单测关闭为“已确认”，其余未纳入 fixture 的构造仍不在承诺范围内。
4. `docs/proposal-acceptance-baseline.md` 是**仓库内脱敏对齐存档，不是提交版申报书**；`docs/proposal-vs-repo-2026-12-25.md` 顶部已更正其“申报书已同步”与工作区实际旧版不符之处。工作区实际申报书保持原样，仓库内不保存个人信息。
5. 验收风险登记：若验收以申报书 §5.1 的“完整兼容 / 0 条”作为全规范承诺，则现有证据只覆盖 49 个 fixture，不能证明未覆盖构造的兼容性；推荐口径是以 README/本文的范围声明为准，或将 §5.1 表述收窄为“49 fixture 覆盖范围内对拍通过”（需申报书作者在仓库外修改，仓库无权改申报书）。

## 11. 2026-12-31 docutils 高价值对拍（3 例，已固化为 fixture 47–49）

此前在仓库根目录用本机 Python 3.14.6 + docutils 0.23.1 对下列 3 个输入的检测均已 **PASS token-equal**；本轮已把它们固化为 fixture `47-unicode-subst`、`48-unclosed-inline`、`49-pull-quote-highlights` 并纳入 `tests/diff.py` 与 CI 回归（`47 passed, 0 failed, 2 skipped, 49 total`）：

| 用例 | 输入要点 | docutils 0.23.1 与本项目输出 | 结果 |
|---|---|---|---|
| unicode 替换定义 | 替换定义 `u` 为 `unicode:: 0xA9`、`s` 为 `unicode:: 0x263A`，正文引用 | `<p>Use © and ☺ here.</p>`（一致） | PASS token-equal |
| 未闭合行内标记 | 未闭合 `*emphasis` 与双反引号 literal | `<p>This *emphasis is not closed and ``literal is not closed.</p><p>After paragraph.</p>`（一致） | PASS token-equal |
| `pull-quote` 指令 | `.. pull-quote::` + 引用段落 | `<blockquote class="pull-quote"><p>Quoted text.</p></blockquote>`（一致） | PASS token-equal |

说明：这 3 例已加入 `tests/fixtures/`（47–49），并新增单测 `F3.5 pull-quote 与 highlights 指令`，对应“存疑/待验证”状态已关闭为“已确认”；fixture 总数 49、单测总数 185。
