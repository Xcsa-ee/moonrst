# moonrst — 纯 MoonBit 的 reStructuredText 解析器 + HTML5 渲染器

按 `rst-功能清单-实现方式-依据.md` 的 F1.x–F7.x 清单实现：输入 RST 文本，输出 HTML5。
不依赖 Python，不调用 docutils，全部逻辑用 MoonBit 编写。

## 目标

- 覆盖 reStructuredText 的块级结构、显式标记/指令、行内标记三层，并输出与 docutils html5 writer 结构一致的 HTML。
- 分层与数据流固定为四层（对应清单 §3.0）：

```
输入 String
  → [L1] 行预处理（换行统一 / 制表符展开 / 尾随空白 / 公共缩进）
  → [L2] 块级解析（Body / Explicit / Text 三态状态机）+ 行内解析
  → [L3] 变换（替换展开、引用解析、脚注编号、目录、节编号）
  → [L4] HTML 渲染（DocNode → HTML 字符串）
```

- 正确性以 docutils 0.23.1 为第一基准做差分对拍（F7.1），差异显式登记在 `tests/allowed-differences.md`。

```
moon.mod                  模块元数据（Xcsa-ee/moonrst，Apache-2.0）
cmd/rst2html/main.mbt     CLI 入口
src/rst/
  preprocess.mbt          L1 行预处理
  parser.mbt              Parser 结构与构造
  block.mbt / block_lists.mbt         L2 块级状态机（列表类拆分）
  markup.mbt / markup_block.mbt       L2 行级标记识别（行块/doctest 拆分）
  explicit.mbt / directives.mbt       L2 显式标记与指令
  directives_options.mbt             指令选项白名单与工具
  inline.mbt / inline_roles.mbt       L2 行内解析（角色拆分）
  roles_state.mbt                     L2 角色注册表（default-role / role）
  table.mbt / table_csv.mbt           表格（csv/list-table 拆分）
  transform.mbt / transform_foot.mbt  L3 变换（脚注拆分）
  toc.mbt                             L3 目录与节编号
  html.mbt / html_detail.mbt / html_escape.mbt   L4 HTML 渲染
  node.mbt util.mbt id.mbt api.mbt    文档树、工具、id、对外 API
```

## 安装

需要 MoonBit 工具链（`moon`，实测 0.1.20261104）。

```bash
moon version          # 确认可用
moon install          # 拉取依赖 moonbitlang/x@0.5.7
moon build                    # 默认目标 wasm-gc
moon build --target native    # 需 C 工具链（Windows 需 MSVC Build Tools）
```

`moon.mod` 的 `preferred_target = "wasm-gc"`；本机与 CI 主门禁默认使用 wasm-gc。
native 目标需 C 工具链，由 CI 的 native job 显式验证。

## 用法

### 库

```moonbit
let html = @rst.to_html(source, standalone=true)   // 完整文档
let body = @rst.to_html(source, standalone=false)  // 只有 body 片段
let doc  = @rst.parse(source)                      // 文档树 + messages
```

### 命令行

```
rst2html <in.rst> [-o out.html] [--fragment]
```

```bash
moon run cmd/rst2html --target wasm-gc -- doc.rst            # 输出到 stdout
moon run cmd/rst2html --target wasm-gc -- doc.rst -o out.html
moon run cmd/rst2html --target wasm-gc -- doc.rst --fragment  # 只输出片段
```

读取失败时打印 `rst2html: cannot read "<path>"` 并以非零码退出；无参数时打印 usage。

## 示例

`examples/` 下两个示例（Windows PowerShell 与 Unix sh 各一套）：

- 单文件转换：`pwsh examples/single.ps1` / `sh examples/single.sh`
- 目录批量转换：`pwsh examples/batch.ps1` / `sh examples/batch.sh`

```powershell
$env:MOON_BIN="moon"
pwsh examples/single.ps1          # examples/samples/hello.rst → examples/output/hello.html
pwsh examples/batch.ps1           # 递归转换 examples/samples 下所有 .rst
```

产物写入 `examples/output/`（已在 `.gitignore` 中忽略）。

## 测试

```bash
moon test                                  # native
moon test --target wasm-gc                 # 无 C 工具链时
python tests/diff.py                       # F7.1 差分对拍（需要 docutils）
python tests/cli_test.py                   # F6.7 CLI 端到端
python tests/engineering_check.py          # F7.1–F7.6 工程项自检
```

- `src/rst/f1_f2_wbtest.mbt`、`f3_f4_wbtest.mbt`、`f5_f6_wbtest.mbt`：按 F 编号一一对应的单元测试。
- `src/rst/fix_wbtest.mbt`：缺陷回归测试（间接目标、多行 replace、副标题、五个指令、未注册角色）。
- `tests/fixtures/*.rst`：29 个对拍用例，覆盖节、列表、定义/字段/选项列表、行内、块与指令、表格、提示块与图片、目录与编号、间接目标、多行替换、副标题、新指令（line-block/default-role/role）、contents 深度/局部目录/anonymous 引用、csv-table 的 `delim/quote/escape`、`number-lines/widths/figwidth` 选项、表格的 `align/width/header-rows/stub-columns`、`sectnum :start:`。其中 `15-date`、`19-roles-unknown` 是错误路径，按 `tests/diff.py` 的 `SKIP` 表跳过（原因写在脚本里）；`13-header-footer`、`14-title`、`16-subtitle` 含文档级内容，走 standalone 对拍（fragment 下这些内容不渲染，会被误判为通过）。
- 对拍脚本通过环境变量 `MOON_CLI` 指定 CLI 前缀，例如
  `$env:MOON_CLI="moon run cmd/rst2html --target wasm-gc --"`。

## 支持范围

已实现（F1.x–F6.x）：

| 层 | 内容 |
|---|---|
| L1 | 行切分、尾随空白、制表符 8 列展开、`\r\n`/`\r` 归一、BOM、公共缩进剥离、空行归一 |
| L2 块级 | 节与标题（含上下装饰线、层级冲突检测）、段落、项目符号/枚举/定义/字段/选项列表、块引用、行块、字面块、引用式字面块、doctest、过渡线、网格表、简单表 |
| L2 显式 | 注释/空注释、超链接目标（含续行 URI）、脚注与引文、替换定义、指令分派与整体回退 |
| 指令 | 9 种提示块 + `admonition`、`image`、`figure`、`code`/`code-block`、`parsed-literal`、`math`、`rubric`、`topic`、`sidebar`、`epigraph`/`pull-quote`/`highlights`、`container`、`compound`、`contents`、`sectnum`、`table`、`csv-table`、`list-table`、`replace`、`target-notes`、`raw`（html 格式）、`class`、`header`、`footer`、`title`、`line-block`、`default-role`、`role`、`date`（仅报上下文错误，见下） |
| L2 行内 | 强调/加粗、行内字面、解释文本与两种角色词序、命名/匿名/内联引用、脚注与引文引用、替换引用、上下标、缩写、行内数学/代码/原文、转义、未闭合恢复 |
| L3 | 替换展开（深度上限 8）、引用解析（命名 / 匿名 FIFO / 内联）、脚注编号与符号序列、目录生成、节编号、`target-notes` 反向脚注（只对"被引用过且有 URI"的目标生成，插在指令位置） |
| L4 | 元素→标签映射、`& < >` 转义（属性另加引号）、standalone/fragment、class/id、表格 `thead/tbody` + `colspan/rowspan`、诊断渲染 |

## 已知不支持项

依据清单 §4.3/§4.4 与本次实现边界：

- **`raw` 指令只支持 `html` 格式**：`html` 格式原样直出；其它格式（latex/rst/man 等）在 HTML 输出中丢弃，与 docutils 的 writer 匹配规则一致。`:file:`/`:url:` 选项不做文件读取，产出 `system_message`。`:raw:` 行内角色仍按转义文本输出。
- **不实现 `include`**：涉及文件系统语义与路径穿越，不读外部文件，按"未知指令"分支产出 `system_message` + 原文。
- **不做 Sphinx 扩展**：`:ref:`、`:doc:`、toctree、domain 等均不在范围（清单 F4.10 明确第一版不做 `ref`）。
- **不做本地化**：仅英文；指令名/角色名不接受本地化别名。
- **不做非 HTML writer**：LaTeX/ODT/man 等不实现。
- **未实现 `meta` 指令**（清单 F3.9 列表中的其余项）：按 F3.2 规则产出 `system_message` 并保留原文。`unicode` **已实现**（替换定义里的 `.. |u| unicode:: 0xA9` → `©`，支持十六进制/十进制码位）；`role` / `default-role` 也已实现：自定义角色的 class 挂到元素自身，`default-role` 影响裸反引号解释文本，未知基角色报错。
- **角色表是解析器级全局状态**：`.. role::` 与 `.. default-role::` 的生效范围是整个文档（docutils 的 roles 表同样是进程级注册，差异只在于它按文档顺序注册、影响后续文本；本项目在 `parse()` 入口重置，不做跨文档保留）。
- **`date` 不支持**：正文里的 `.. date::` 是非法上下文，产出 `Invalid context` 诊断（与 docutils 一致）。替换定义里的 `.. |d| date::` 需要系统时钟 + strftime，而 wasm-gc 侧 `moonbitlang/core` 与 `moonbitlang/x` 都没有 `now()`，因此**明确不支持**：产出诊断、替换为空文本，不回显格式串冒充日期（见 `tests/allowed-differences.md` 第 21 条）。
- **`class` 只合并到段落与列表标签**：段落、项目符号列表能落到 `<p class>` / `<ul class>`；其它元素退化为 `<div class>` 包裹（docutils 是挂到元素自身）。
- **`title` 的优先级**：`.. title::` 只在没有可提升的节标题时生效（与 docutils 的"节标题优先"一致）。
- **`target-notes` 只处理外部目标**：仅把"被引用过且有 URI"的命名目标转成脚注；内部目标（无 URI）不转，与 docutils 一致。同一目标被多次登记时只生成一条。
- **MathML 不输出**：数学内容保留原始 TeX 文本。
- **目录/脚注锚点细节**：不输出 `toc-entry-N` id 与 `toc-backref` 回链。

其余差异见 `tests/allowed-differences.md`（对拍期豁免项 + 未纳入自动对拍但已知的差异）。

## 参考实现范围

本实现以 **docutils**（Python，事实标准，本机 0.23.1 用于差分对拍）为第一基准，
以 **flying-sheep/rust-rst**（Rust，Apache-2.0，document_tree / parser / renderer 三段分层）为第二基准。

参考范围严格限定为：状态机分层思路、元素/节点集合、HTML 标签与类名约定、转义规则。
**未复制任何源代码**：所有 MoonBit 代码为按规范与实测输出重写；未移植 Sphinx 扩展、未移植本地化资源、
未移植 `raw`/`include` 的文件系统语义。docutils 以 SourceForge 镜像分发且仓库内无 license 文件，
因此这里只对齐"行为与输出结构"，不引入其代码。

## 许可证

Apache-2.0，见 `LICENSE`。