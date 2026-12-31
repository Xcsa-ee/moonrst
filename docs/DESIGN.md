# DESIGN — moonrst 设计说明

> 2026-12-31 复核：本文已同步当前数字（0.3.3、184 条单测、46 个 fixture、三个 CI job）；最新状态统一以 [status-2026-12-31.md](status-2026-12-31.md) 与 README/CHANGELOG 为准。

本文面向评审与后续维护者，说明 moonrst 的关键选型、MoonBit 的运用方式、技术难点的解决路径，以及如何从源码复述一次完整实现流程。文中路径均相对仓库根目录。

## 1. 目标与边界

- 输入：UTF-8 的 reStructuredText（下称 RST）字符串。
- 输出：以 docutils 0.23.1 `html5` writer 为行为对齐基准的 HTML5（standalone 或 body 片段）。
- 行为基准：`reStructuredText Markup Specification`，具体行为以 docutils 0.23.1 实测输出为准；当前在 46 个对拍 fixture 覆盖范围内逐 token 验证（`44 passed, 0 failed, 2 skipped, 46 total`），允许差异与覆盖边界登记在 `tests/allowed-differences.md`（未覆盖构造可能存在差异；申报书 §5.1 的“完整兼容”声明边界见 `docs/feature-audit.md` 第 10 节）。
- 运行边界：实现与唯一第三方依赖都是 MoonBit（`moonbitlang/x@0.5.7` 仅用于受控文件读写）；运行时不调用 Python、不启动子进程、不默认联网。`tests/*.py` 与 `examples/*.sh` 是开发/验收期的边界脚本，不随库 API 运行。

## 2. 总体数据流（L1→L4）

```
输入 String
  → [L1] 行预处理（src/rst/preprocess.mbt）
  → [L2] 块级/显式/行内解析（src/rst/parser.mbt、block*.mbt、explicit.mbt、
          directives*.mbt、markup*.mbt、inline*.mbt、table*.mbt）
  → [L3] 变换（src/rst/transform*.mbt、toc.mbt、docinfo.mbt）
  → [L4] HTML 渲染（src/rst/html*.mbt）
  → String（standalone 或 fragment）
```

对外入口集中在 `src/rst/api.mbt`：

- `parse(source)` / `parse_with(source, base_dir~, clock~, url_fetcher~)` → `Document`
- `render_document(doc, standalone~)` → HTML 字符串
- `to_html(source, standalone~)` / `to_html_with(...)` → 便捷转换
- `Document.messages: Array[String]` 保存解析/变换诊断，渲染时同一批诊断落到 `system-message` 节点。

四层之间只通过数据（`Array[SrcLine]`、`Array[RstBlock]`、`Array[Inline]`、`Document`）传递，不共享隐含全局状态（角色表除外，见 §5）。

## 3. 关键选型与理由

| 选型 | 选择 | 理由与代价 |
|---|---|---|
| 语言与运行时 | 纯 MoonBit；`preferred_target = "wasm-gc"`，CI 另跑 native | 满足零外部运行时的目标；wasm-gc 无 C 工具链依赖，native 由 CI 的 Ubuntu job 验证 |
| 正确性基准 | docutils 0.23.1 实测输出 + 46 个 fixture 逐 token 对拍 | 避免“凭直觉仿写”；差异必须显式登记，不允许静默吞掉 |
| 文档模型 | 不可变 ADT（`RstBlock`、`Inline` 等枚举） | 模式匹配穷举检查、变换返回新节点、测试可直接断言节点/HTML；代价是复制数组，但文档规模下可接受 |
| 解析方式 | 行数组 + 显式游标的三态机（Body/Explicit/Text） | 能处理跨行块、嵌套列表、指令选项与缩进；比逐行正则流式解析可收敛 |
| 变换阶段 | 解析完成后统一做替换展开、引用解析、脚注编号、目录/节编号、target-notes、docinfo | 引用与替换可前向引用；避免解析时回填造成顺序耦合 |
| 渲染阶段 | `HtmlWriter` 写 `StringBuilder`，节点到标签/class 的映射集中在 `html*.mbt` | 渲染与解析解耦，standalone/fragment 只差外壳；便于和 docutils 对拍 |
| 错误处理 | 诊断作为文档数据（`Document.messages` + `SystemMessage` 节点），不因单个 RST 错误抛异常 | RST 的恢复式解析要求尽量继续输出；错误路径同样可测试 |
| 文件/网络边界 | `include`/`raw :file:` 走根目录守卫；`raw :url:` 只能由宿主注入 `url_fetcher`；`date` 只能由宿主注入 `clock` | 默认不联网、不读任意路径、不依赖系统时钟，保证可复现与安全；CLI 提供 `MOONRST_TODAY` 可复现钩子 |
| 角色状态 | `roles_state.mbt` 保存解析器级角色注册表，`parse()` 入口重置 | 对齐 docutils 的 `.. role::` / `.. default-role::` 文档级作用域；调用方需知道解析不是纯函数式的（每次入口重置） |

## 4. 模块职责速查

| 层/职责 | 文件 | 说明 |
|---|---|---|
| L1 | `preprocess.mbt` | BOM 剥离、`\r\n`/`\r` 归一、制表符 8 列展开、尾随空白裁剪、公共缩进剥离、空行归一 |
| L2 块级 | `block.mbt`、`block_lists.mbt`、`markup_block.mbt` | 节/标题、段落、列表、块引用、行块、字面块、doctest、过渡线、网格/简单表 |
| L2 显式/指令 | `explicit.mbt`、`directives.mbt`、`directives_options.mbt`、`directives_code.mbt`、`meta.mbt`、`load.mbt`、`include.mbt` | 注释、目标、脚注/引文、替换定义、指令分派与选项校验、9 种提示块及版式/代码/表格/目录/raw/include/date/meta |
| L2 行内 | `markup.mbt`、`inline.mbt`、`inline_roles.mbt`、`roles_state.mbt` | 强调/加粗/字面/解释文本/角色/引用/脚注引用/替换引用/上下标/转义/未闭合恢复；行内标记不嵌套 |
| L2 表格 | `table.mbt`、`table_csv.mbt` | 网格表/简单表、csv-table（delim/quote/escape/header-rows/stub-columns）、list-table、widths/align |
| L3 | `transform.mbt`、`transform_foot.mbt`、`transform_notes.mbt`、`toc.mbt`、`docinfo.mbt` | 替换展开（上限 8 层）、引用解析（命名/匿名 FIFO/内联）、脚注/引文编号、目录/回链/局部目录、节编号、target-notes、docinfo 提升 |
| L4 | `html.mbt`、`html_detail.mbt`、`html_table.mbt`、`html_nav.mbt`、`html_code.mbt`、`html_colgroup.mbt`、`html_escape.mbt` | 元素→标签/class/id 映射、转义、表格 thead/tbody/colspan/rowspan、诊断渲染、standalone 外壳、meta 写入 head |
| 公共模型/工具 | `node.mbt`、`parser.mbt`、`id.mbt`、`util.mbt`、`api.mbt` | 节点类型、解析器状态、id 归一化、字符串工具、对外 API |
| CLI | `cmd/rst2html/main.mbt`、`cmd/rst2html/cli.mbt` | `rst2html <in.rst> [-o out.html] [--fragment]`，错误读取/写入非零退出，`MOONRST_TODAY` 时钟钩子；`cli_wbtest.mbt` 覆盖参数与 IO 分支 |

## 5. MoonBit 运用方式

- **ADT + 模式匹配**：`RstBlock`、`Inline`、`FootKind` 等枚举把文档结构显式建模；解析、变换、渲染都用 `match` 分派，新增节点时编译器能指出未覆盖分支。
- **不可变数据与复制**：变换阶段返回新数组/新节点，避免共享可变树导致的顺序依赖；解析器内部只在 `Parser` 记录游标与收集表。
- **String / StringView**：大量使用零拷贝切片（`s[a:b]`、`sub`）与 `StringBuilder` 拼接 HTML，减少临时字符串；`StringView` 需要拥有字符串时显式 `.to_owned()`。
- **集合类型**：`Array` 保存行/块/节点，`Map` 用于头部与局部小查询，`Set` 在测试/工具脚本中使用。
- **函数值**：`clock : (() -> DateTime)?`、`url_fetcher : ((String) -> String?)?` 把外部世界注入点做成可选闭包，测试可注入固定时钟/假 fetcher，生产默认关闭。
- **错误作为效果但诊断作为数据**：解析/渲染不在正常路径抛异常；无法恢复的单个构造变成 `SystemMessage` + `Document.messages`，这正是 docutils 的恢复式行为。
- **包划分**：`src/rst` 单库包（扁平命名空间，文件按职责拆分）、`cmd/rst2html`、`examples/*` 可执行包；文件拆分只为可读性，不改变可见性。
- **测试**：`src/rst/*_wbtest.mbt` 与 `cmd/rst2html/cli_wbtest.mbt` 共 184 条 `test "..."` 块；另有 `tests/diff.py`（docutils 对拍，44 passed / 0 failed / 2 skipped / 46 total）、`tests/cli_test.py`、`tests/engineering_check.py` 作为外部验证边界；2026-12-31 覆盖率汇总为 `4079/4855`（约 84.0%）。
- **工具链**：`moon fmt`/`moon check --deny-warn`/`moon test` 是主门禁；CI 在 wasm-gc、native 与 docutils 三个 job 上分别跑 build/test、docutils 对拍与工程自检，并用脚本检查仓库内不含本机绝对路径。

## 6. 技术难点与解决路径

1. **标题提升与 docinfo 顺序**（`api.mbt`、`docinfo.mbt`）
   - 首个唯一顶层节提升为文档标题并整体上移子节层级；唯一子节若紧邻标题且无正文，提升为副标题；`.. title::` 优先于提升标题但不产生 `<h1>`；文首字段列表在跳过注释/目标/诊断/`sectnum` 占位后提升为 `docinfo`。这些都需要在解析完成后按块序列判断，因此放在 L2→L3 交界处理。
2. **行内标记不嵌套与未闭合恢复**（`inline.mbt`）
   - 规范要求行内标记不嵌套；解析时遇到内层标记按字面文本保留，避免递归进入错误嵌套；遇到未闭合强调等保留原文并产出诊断。`tests/fixtures/31-inline-nesting.rst` 与 `F4.12`/`F4.13` 防回归。
3. **引用与替换的终止性**（`transform.mbt`、`transform_foot.mbt`）
   - 命名引用、匿名引用（FIFO）、内联 URI 统一在 L3 解析；间接目标 `a_ -> b_ -> a_` 有 8 跳上限；替换展开有 8 层上限并产出 `Circular substitution` 诊断，防止恶意/错误输入死循环。
4. **脚注/引文编号与回链**（`transform.mbt`、`transform_foot.mbt`、`transform_notes.mbt`）
   - `[#]`/`[#name]` 自动编号，`[*]` 用符号序列（`* † ‡ § ¶ # ♠ ♥ ♦ ♣`），引用与定义双向 id/href；`target-notes` 只把“被引用过且有 URI”的命名目标在指令位置转成脚注，保持与 docutils 的放置位置一致。
5. **目录、回链与局部目录**（`toc.mbt`）
   - 生成 `toc-entry-N` id 与节标题 `toc-backref`（top/entry/none）；目录替换递归进入容器，并沿真实父链计算 `:local:` 的直接子节；`:depth:` 按相对层级截断，`:class:` 挂到导航元素。
6. **表格与 CSV 解析**（`table.mbt`、`table_csv.mbt`、`directives_options.mbt`）
   - 网格表按边框/分隔线计算跨行跨列（colspan/rowspan），简单表按列边界切分；`csv-table` 支持自定义 delim/quote/escape、header-rows、stub-columns；畸形表格与非单字符 delim 产出诊断且不输出坏表；`widths` 生成 colgroup 百分比。
7. **指令选项白名单与 class 挂载**（`directives.mbt`、`directives_options.mbt`、`html*.mbt`）
   - 每个指令维护允许选项集合，未知选项产生 `system_message`；`class`/`figclass`/`subtitle` 按 docutils 可消费选项挂到元素/节点；`.. class::` 挂起到下一个元素，文档结束仍有挂起时产出诊断。
8. **安全文件读取与网络边界**（`load.mbt`、`include.mbt`）
   - `LoadCtx` 固定根目录；`resolve_guarded` 拒绝绝对路径、盘符/冒号、`..` 段与越界路径；`include` 限制单文件 200000 字符、递归深度 8，支持 literal/code/start-line/end-line/start-after/end-before；`raw :file:` 复用同一守卫；`raw :url:` 仅允许 http/https，由宿主闭包提供内容并限制大小，CLI 默认拒绝且不联网。
9. **日期可复现**（`load.mbt`、`explicit.mbt`、`cmd/rst2html/main.mbt`）
   - `date` 替换只使用宿主注入的 `DateTime`；未注入时保留诊断、替换为空文本，不回显格式串；CLI 用 `MOONRST_TODAY=YYYY-MM-DD` 固定日期，测试/对拍固定 2026-12-19。
10. **`meta` 与头部顺序**（`meta.mbt`、`html.mbt`）
    - `meta` 指令收集 `:name: content` 与 `:attr=value:`，支持续行；正文前的 meta 块按“块间逆序、块内正序”写入 `<head>`，正文后的 meta 保持源码顺序；fragment 丢弃。
11. **HTML 转义与形态对齐**（`html_escape.mbt`、`html*.mbt`）
    - 文本转义 `& < >`，属性额外转义 `"`；表格输出 thead/tbody/colspan/rowspan；A 类形态差异在 `tests/allowed-differences.md` 逐条登记，不静默改变语义。

## 7. 如何复述一次实现路径（给评审的检查顺序）

1. 读 `README.md` 的“核心功能 → 源码 → 复现命令 → 终端输出”映射表，确定要核对的功能点。
2. 从 `src/rst/api.mbt` 的 `parse_with` 进入：先看 `preprocess.mbt` 如何生成 `SrcLine`，再看 `Parser::new` 与 `parse_sequence`（`parser.mbt`、`block.mbt`）的三态分派。
3. 按构造类型跳到对应文件：显式标记在 `explicit.mbt`，指令在 `directives*.mbt`，行内在 `inline*.mbt`，表格在 `table*.mbt`。
4. 解析产物 `RstBlock` 在 `transform*.mbt`/`toc.mbt` 做替换、引用、脚注、目录、节编号、docinfo 变换；节点类型定义在 `node.mbt`。
5. `render_document` 在 `html.mbt`/`html_detail.mbt` 渲染，`html_escape.mbt` 负责转义；`standalone` 外壳、meta、header/footer、标题在 `api.mbt` 尾部组合。
6. 运行 `moon test --target wasm-gc -f "F1.*"` 等过滤命令（见 README 映射表）定位单测；用 `tests/fixtures/` 与 `tests/diff.py`（需 docutils 0.23.1）做差分对拍。
7. 复现用户场景直接运行 `examples/scenario_1/run.sh`、`examples/scenario_2/run.sh`、`examples/scenario_3/run.sh`（输出记录见 `docs/scenario-run-output.txt`）。

## 8. 扩展点与已知边界

- 新增指令：在 `directives.mbt` 分派、在 `directives_options.mbt` 登记选项白名单、在 `html.mbt` 渲染，并配 `*_wbtest.mbt` 与 fixture。
- 新增节点：在 `node.mbt` 加枚举分支后，编译器会提示 `transform*.mbt`/`html*.mbt` 需要处理的分支。
- 不做 Sphinx 扩展、不做本地化、不做非 HTML writer、不默认联网；`raw` 仅支持 `html` 格式；MathML 不输出（保留 TeX 文本）；详细允许差异见 `tests/allowed-differences.md`，未完成/不实现清单见 `README.md` 对应章节。
