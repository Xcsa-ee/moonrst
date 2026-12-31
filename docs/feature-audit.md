# 核心功能 → 源码 / 测试 / README 映射（验收审计）

本表逐条对应项目申报书 §四「拟实现的核心功能（已交付）」，把每个功能点落到**可点开的源码符号、可运行的测试名、README 小节**，用于验收时免去人工翻查。

- 申报书原文不在本仓库内（工作区文件 `moonrst-项目申报书.md`），本轮**未修改任何申报书文件**；本表只做只增不改的对齐登记。
- 测试名指 `src/rst/*_wbtest.mbt` 里的 `test "..."` 名称，可 `grep` 定位；fixture 指 `tests/fixtures/*.rst`，由 `python tests/diff.py` 与 docutils 0.23.1 逐 token 对拍。
- 当前基线：184 条 MoonBit 单测、46 个对拍 fixture、`diff.py` 为 `44 passed, 0 failed, 2 skipped, 46 total`。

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
| 单测 | `src/rst/*_wbtest.mbt`（当前 184 条） | `moon test --target wasm-gc` |
| fixture | `tests/fixtures/*.rst`（当前 46 个） | `python tests/diff.py` |
| CLI 端到端 | `cmd/rst2html/`、`tests/cli_test.py` | `python tests/cli_test.py` |
| 工程自检 | `tests/engineering_check.py`（0.3.3 起实际运行示例并校验输出，见 §8） | `python tests/engineering_check.py` |
| 双 job CI | `.github/workflows/ci.yml`（`wasm-gc` / `native` / `docutils`） | GitHub Actions |
| 示例 | `examples/*.sh`、`examples/*.ps1`、`examples/scenario_*/` | `tests/engineering_check.py` 实跑 |
| Apache-2.0 | `LICENSE`、`moon.mod`、`THIRD_PARTY_NOTICES.md` | `tests/engineering_check.py` |

## 8. 与申报书快照的数字差异（只登记，不改申报书）

申报书 §四/§八 的数字是 **0.2.1 时期快照**（129 单测、31 fixture、`diff.py` 29 PASS + 2 SKIP / 31、20 个提交）。当前仓库已推进到 0.3.3：

| 项 | 申报书快照 | 当前实测 |
|---|---|---|
| MoonBit 单测 | 129 | 184 |
| 对拍 fixture | 31 | 46 |
| `tests/diff.py` | 29 PASS + 2 SKIP / 31 | 44 passed, 0 failed, 2 skipped / 46 |
| 发布版本 | 0.2.1 | 0.3.3 |
| CI job | 双 job | 三 job（`wasm-gc` / `native` / `docutils`） |

两条 SKIP 仍是申报书 §5.1 允许的错误路径差异（`15-date`、`19-roles-unknown`），另有 4 个 error-path fixture 与 2 个 project-only fixture 走专用断言，理由见 `tests/allowed-differences.md`。

README 缺口补正记录：

- `unicode` 指令（替换定义内码位转义）此前只体现在 `src/rst/explicit.mbt` 与 `缺陷3 unicode 替换定义可用` 测试里，README「功能范围」未列出；0.3.3 已在 L2 显式与指令行补上 `unicode` 及 `date` 的宿主时钟说明。
- 本轮修复 `41-nested-lists`：`<ol>` 的 `simple` 类此前被 `<ul>` 的父级状态错误压制，嵌套枚举列表缺 `simple`（详见 `CHANGELOG.md` 0.3.3 节）。
