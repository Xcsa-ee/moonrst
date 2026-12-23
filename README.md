# moonrst — 纯 MoonBit 的 reStructuredText 解析器 + HTML5 渲染器

[更新日志](CHANGELOG.md) · [完整验证输出](docs/verify-output.txt) · [演示](docs/demo-script.md) · [发布证据](docs/publish-evidence.md) · [开发时间线与提交说明](#开发时间线与提交说明) · [诊断样例](examples/diagnostics/) · [章程口径差异](docs/charter-discrepancies.md) · [CI 证据](docs/ci-evidence.md)

按本项目自定的 F1–F7 功能编号实现：F1 行预处理、F2 块级结构、F3 显式标记与指令、F4 行内标记、F5 变换、F6 API 与 CLI、F7 对拍与工程门禁。输入 RST 文本，输出 HTML5。
不依赖 Python，不调用 docutils，全部逻辑用 MoonBit 编写。F 编号只用于测试文件、提交信息与差异清单定位，不依赖仓库外文档。

0.3.0 起 B1–B9 阶段性未完成项已全部实现（受控 `include`、`raw :file:/:url:`、替换 `date` 时钟注入、`contents :backlinks:`、`:local:` 父链、指令 `:class:` 挂载、`docinfo` 提升、`.. title::` 对齐）；允许差异清单 B 类当前 0 条。

## 目标规范

**目标规范：reStructuredText Markup Specification，以 docutils 0.23.1 的解析与 HTML5 输出行为为实现基准。**

所有行为判断以 docutils 0.23.1 的实测输出为准，不以「直觉更合理」为准。与基准的输出差异只允许两类，且必须登记在 `tests/allowed-differences.md`：结构等价、锚点形态不同的纯输出差异，以及有明确计划与理由的阶段性未完成项；规范不兼容项不允许保留。

## 目标

- 覆盖 reStructuredText 的块级结构、显式标记/指令、行内标记三层，并输出与 docutils html5 writer 结构一致的 HTML。
- 分层与数据流固定为四层：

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
  load.mbt / include.mbt  B1/B3/B4/B5：受控文件/URL 读取、日期时钟、路径守卫
  docinfo.mbt             B8：文首字段列表提升为 docinfo
  block.mbt / block_lists.mbt         L2 块级状态机（列表类拆分）
  markup.mbt / markup_block.mbt       L2 行级标记识别（行块/doctest 拆分）
  explicit.mbt / directives.mbt       L2 显式标记与指令
  directives_options.mbt             指令选项白名单与工具
  meta.mbt                           `meta` 指令（head 元数据）
  inline.mbt / inline_roles.mbt       L2 行内解析（角色拆分）
  roles_state.mbt                     L2 角色注册表（default-role / role）
  table.mbt / table_csv.mbt           表格（csv/list-table 拆分）
  transform.mbt / transform_foot.mbt  L3 变换（脚注拆分）
  toc.mbt                             L3 目录、回链与节编号
  html.mbt / html_detail.mbt / html_escape.mbt   L4 HTML 渲染
  node.mbt util.mbt id.mbt api.mbt    文档树、工具、id、对外 API
```

## 安装

需要 MoonBit 工具链（`moon`，实测 0.1.20261104）。

```bash
moon version          # 确认可用
moon update           # 解析并拉取依赖 moonbitlang/x@0.5.7（首次 build/test 也会自动解析）
moon build                    # 默认目标 wasm-gc
moon build --target native    # 需 C 工具链（Windows 需 MSVC Build Tools）
```

`moon.mod` 的 `preferred_target = "wasm-gc"`；本机与 CI 主门禁默认使用 wasm-gc。
native 目标需 C 工具链，由 CI 的 native job 显式验证。

**Windows 上 `moon update` 报 `拒绝访问。(os error 5)` 时**：这是依赖缓存目录的权限/占用错误，不是项目编译错误，且 `moon update` 不是必需步骤（`moon build`/`moon test` 会自动解析依赖）。可忽略的条件是随后 `moon check`、`moon build`、`moon test` 均成功；若其中任一失败，先关闭占用 `%USERPROFILE%\.moon` 的进程，或以对该目录有写权限的账户重跑，仍失败再删除 `%USERPROFILE%\.moon\cache` 后重试。

## 用法

### 库

```moonbit
let html = @rst.to_html(source, standalone=true)   // 完整文档
let body = @rst.to_html(source, standalone=false)  // 只有 body 片段
let doc  = @rst.parse(source)                      // 文档树 + messages

// 0.3.0 宿主选项（B1/B3/B4/B5）：
let doc2 = @rst.parse_with(
  source,
  base_dir="docs",                 // include / raw :file: 的根目录限制
  clock=Some(() => @rst.DateTime::new(2026, 12, 19)),
  url_fetcher=Some(url => None),   // raw :url: 由宿主提供；未提供时受控拒绝
)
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
CLI 将输入文件所在目录作为 `base_dir` 传给 `include` / `raw :file:` 的路径守卫；默认不提供网络 fetcher（`raw :url:` 输出受控诊断）。需要可复现日期的对拍/演示可设置环境变量 `MOONRST_TODAY=YYYY-MM-DD`（`tests/diff.py` 自动固定为 `2026-12-19`）。

## 示例

`examples/` 下有以下示例（Windows PowerShell 与 Unix sh 各一套；库 API 最小样例为 MoonBit 包）：

- 单文件转换：`pwsh examples/single.ps1` / `sh examples/single.sh`
- 目录批量转换（完整 HTML）：`pwsh examples/batch.ps1` / `sh examples/batch.sh`
- HTML5 片段批量转换（`--fragment`）：`pwsh examples/batch_fragment.ps1` / `sh examples/batch_fragment.sh`
- 诊断样例：`moon run examples/diagnostics`，读取 `examples/diagnostics/bad.rst`（含非法 `:delim:`、`.. include:: nope.rst`、截断网格表），打印 `Document.messages` 与渲染结果中的 system-message 节点数。
- 库 API 最小样例：`moon run examples/fragment_api --target wasm-gc`，直接调用 `@rst.to_html(source, standalone=false)`。

原 `examples/batch.sh` / `examples/batch.ps1` 生成完整 HTML（不含 `--fragment`）；场景 1 的片段批量样例是 `examples/batch_fragment.sh` / `examples/batch_fragment.ps1`，关键行：

```sh
if "$moon" run cmd/rst2html --target "$target" -- "$f" --fragment -o "$dest"; then
```

实测（2026-12-15）：

```text
$ sh examples/batch_fragment.sh
OK: hello.rst -> examples/output/fragments/hello.html
OK: nested/tables.rst -> examples/output/fragments/nested/tables.html
共 2 个文件，失败 0 个
# exit 0
```

库 API 最小样例实测输出（exit 0）：

```text
$ moon run examples/fragment_api --target wasm-gc
standalone=false output:
<p><em>emphasis</em> and <strong>strong</strong>.</p>

fragment is body-only: true
standalone starts with <!DOCTYPE html>: true
```

```powershell
$env:MOON_BIN="moon"
pwsh examples/single.ps1          # examples/samples/hello.rst → examples/output/hello.html
pwsh examples/batch.ps1           # 递归转换 examples/samples 下所有 .rst
```

产物写入 `examples/output/`（已在 `.gitignore` 中忽略）。

诊断样例 `moon run examples/diagnostics` 的实际输出（0.3.0，包含 `include` 受控读取后的缺失文件诊断）：

```text
input: examples/diagnostics/bad.rst
Document.messages: 3
  [1] Error in "csv-table" directive:
invalid option value: (option: "delim"; value: 'ab')
'ab' invalid; must be a single character or a Unicode code.
  [2] Error in "include" directive: cannot read "nope.rst".
  [3] Malformed table. Bottom border missing or corrupt.
system-message nodes in body: 3
body contains <table>: false
```

`Document.messages` 是 `Array[String]`，渲染时同一批诊断会落到 `<div class="system-message">` 节点；样例证明 `parse()` 返回的 `Document` 确实携带诊断，而不是只返回文档树。

## 测试

```bash
moon test                                  # preferred_target=wasm-gc
moon test --target wasm-gc                 # 无 C 工具链时
python tests/diff.py                       # F7.1 差分对拍（需要 docutils 0.23.1）
python tests/cli_test.py                   # F6.7 CLI 端到端
python tests/engineering_check.py          # F7.1–F7.6 工程项自检
```

- `src/rst/f1_f2_wbtest.mbt`、`f3_f4_wbtest.mbt`、`f5_f6_wbtest.mbt`：按 F 编号一一对应的单元测试。
- `src/rst/fix_wbtest.mbt`：缺陷回归测试（间接目标、多行 replace、副标题、五个指令、未注册角色、title 语义）。
- `src/rst/b_features_wbtest.mbt`：B1–B9 新增单测（include 守卫/切片、raw file/url（含注入 fetcher）、date 时钟、class/figclass/subtitle、target-notes class、contents 回链/局部容器、docinfo、title 优先级）；当前 `moon test --target wasm-gc` 为 **150 条全部通过**。
- `tests/fixtures/*.rst`：**39 个对拍用例**，覆盖节、列表、定义/字段/选项列表、行内（含"行内标记不可嵌套"的边界）、块与指令、表格、提示块与图片、目录与编号、间接目标、多行替换、副标题、新指令（line-block/default-role/role）、contents 深度/局部目录/anonymous 引用、csv-table 的 `delim/quote/escape`、`number-lines/widths/figwidth` 选项、表格的 `align/width/header-rows/stub-columns`、`sectnum :start:`、`meta` 指令，以及 0.3.0 新增的 `32-include`、`33-raw-file`、`34-class-options`、`35-contents-backlinks`、`36-docinfo`、`37-date-subst`、`38-raw-url`、`39-contents-local-container`。
- `tests/diff.py` 当前输出：`37 passed, 0 failed, 2 skipped, 39 total`。其中 `15-date`、`19-roles-unknown` 是错误路径，按 `SKIP` 表跳过（原因写在脚本与差异清单：docutils `report_level=5` 不输出 system-message；未注册角色退化为文本）；`13-header-footer`、`14-title`、`16-subtitle` 走 standalone 对拍；`30-meta` 额外对拍 `<head>` 内 meta；`38-raw-url`、`39-contents-local-container` 为 project-only 用例（docutils 无法/禁止同类行为，按项目预期断言并在脚本标注）。
- 对拍脚本通过环境变量 `MOON_CLI` 指定 CLI 前缀，例如
  `$env:MOON_CLI="moon run cmd/rst2html --target wasm-gc --"`。

### 验证命令与实测输出

**0.3.0 验证基线 `50fcccc`（第 43 条提交）**：2026-12-20 19:12:42 +08:00 在全新目录/无 `~/.moon` 缓存环境复跑：本地克隆到 `<fresh-repo>`，USERPROFILE/HOME/APPDATA/LOCALAPPDATA 指向新建空目录 `<fresh-home>`，依赖由 `moon update` 重新解析。**15 条命令（README 安装步骤 + 验证 + 示例 + 诊断样例）完整原始输出、退出码与耗时**见 [docs/verify-output.txt](docs/verify-output.txt)，全部 exit 0；`moon test --target wasm-gc` 与 `moon test` 均为 `Total tests: 150, passed: 150, failed: 0.`；`python tests/diff.py` 为 `37 passed, 0 failed, 2 skipped, 39 total`。

**2026-12-22 当轮全新空 HOME + 匿名 clone 复跑（克隆 HEAD `0601210`，第 62 条提交）**：已把 GitHub 公开仓库重新 clone 到 `<fresh-repo>`，HOME/USERPROFILE/APPDATA/LOCALAPPDATA 指向新建空目录 `<fresh-home>`，按 README 15 条命令逐条执行，完整输出/退出码/耗时已追加到 [docs/verify-output.txt](docs/verify-output.txt) 新章节；15 条命令全部 exit 0（`moon test` 150/150、`tests/diff.py` 37 passed / 0 failed / 2 skipped / 39 total、CLI/工程自检与 5 个示例通过）。本机 `moon test --target native` 因缺 MSVC Build Tools 失败（exit=-1，原始错误见 verify-output），native 以 CI 最新 run `51062734975`（HEAD `0601210`，双 job success）为准，未写成已通过。

| # | 命令 | 退出码 | 耗时 |
|---|---|---|---|
| 1 | `moon version` | 0 | 0.1s |
| 2 | `moon update` | 0 | 280.3s（首次克隆 registry index） |
| 3 | `moon fmt --check` | 0 | 2.5s |
| 4 | `moon check --target wasm-gc --deny-warn` | 0 | 6.1s |
| 5 | `moon build --target wasm-gc` | 0 | 1.6s |
| 6 | `moon test --target wasm-gc` | 0 | 2.0s |
| 7 | `moon test` | 0 | 0.5s |
| 8 | `python tests/diff.py` | 0 | 11.5s |
| 9 | `python tests/cli_test.py` | 0 | 2.2s |
| 10 | `python tests/engineering_check.py` | 0 | 0.1s |
| 11 | `sh examples/single.sh` | 0 | 0.6s |
| 12 | `sh examples/batch.sh` | 0 | 1.4s |
| 13 | `sh examples/batch_fragment.sh` | 0 | 1.3s |
| 14 | `moon run examples/diagnostics` | 0 | 0.3s |
| 15 | `moon run examples/fragment_api --target wasm-gc` | 0 | 0.3s |

说明：`moon.mod` 的 `preferred_target = "wasm-gc"`，因此 `moon test` 走 wasm-gc；native 目标由 CI 的 native job 单独验证（最新 run `51062734975` 的 step 6 `moon test (native)` 为 success；历史 run `50643402465` 亦通过；见 [docs/ci-evidence.md](docs/ci-evidence.md)）。`moon fmt --check` 的 `LF will be replaced by CRLF` 是 `_build` 临时目录的 Git 行尾提示，不影响退出码 0。`tests/diff.py` 的 2 个 skipped 是 `15-date` 与 `19-roles-unknown`（错误路径：docutils 在 `report_level=5` 下不输出 system-message / 未注册角色退化为文本；本项目保留诊断节点，原因在脚本与 `tests/allowed-differences.md` 中写明），原始输出保留了 SKIP 行与汇总；`38-raw-url`、`39-contents-local-container` 为 project-only 通过项（已在脚本标注）。

全新目录/无缓存复跑核心原始输出（完整 15 条见 `docs/verify-output.txt`）：

```text
$ moon update
Registry index cloned successfully
Symbols updated successfully
# exit 0（全新空 HOME，280.3s）

$ moon test --target wasm-gc
Total tests: 150, passed: 150, failed: 0.
# exit 0

$ moon test
Total tests: 150, passed: 150, failed: 0.
# exit 0

$ python tests/diff.py
...
SKIP 15-date: 错误路径：docutils 在 report_level=5 下不输出 system-message
...
SKIP 19-roles-unknown: 错误路径：未注册角色，docutils 静默文本 / 本项目 problematic span
...
37 passed, 0 failed, 2 skipped, 39 total
# exit 0

$ sh examples/single.sh
OK: examples/output/hello.html
# exit 0

$ sh examples/batch.sh
OK: hello.rst
OK: nested/tables.rst
共 2 个文件，失败 0 个
# exit 0

$ sh examples/batch_fragment.sh
OK: hello.rst -> examples/output/fragments/hello.html
OK: nested/tables.rst -> examples/output/fragments/nested/tables.html
共 2 个文件，失败 0 个
# exit 0

$ moon run examples/diagnostics
Document.messages: 3
  [1] Error in "csv-table" directive:
invalid option value: (option: "delim"; value: 'ab')
'ab' invalid; must be a single character or a Unicode code.
  [2] Error in "include" directive: cannot read "nope.rst".
  [3] Malformed table. Bottom border missing or corrupt.
system-message nodes in body: 3
body contains <table>: false
# exit 0

$ moon run examples/fragment_api --target wasm-gc
standalone=false output:
<p><em>emphasis</em> and <strong>strong</strong>.</p>

fragment is body-only: true
standalone starts with <!DOCTYPE html>: true
# exit 0
```

### CI、仓库公开性与基线口径

仓库为 public（GitHub API 返回 `"private": false`，默认分支 `master`）。0.3.0 代码/测试验证基线为 `50fcccc`（2026-12-19，第 43 条提交；此前 0.2.2 历史基线保留如下）：

- **最新 CI（HEAD `0601210`，第 62 条提交）**：run `51062734975`（run_number 45），`head_sha=0601210d1562afaef47f916d4c88cc52694a2b38`，`status=completed`、`conclusion=success`（`2026-12-22T12:54:58Z` 创建）；`check / build / test (wasm-gc)`（job `157662962301`，steps 1–10 与 20/21 全 success，含独立 step 6 `moon fmt --check` success）与 `build / test (native)`（job `157662961543`，steps 1–6 与 12/13 全 success，含 step 6 `moon test (native)` success）：<https://github.com/Xcsa-ee/moonrst/actions/runs/51062734975>。逐 job/step 见 [docs/ci-evidence.md](docs/ci-evidence.md)。
- **验收基线（历史保留）** `a14741b`（第 50 条提交）：run `50643402465`（run_number 44），`head_sha=a14741ba9523880dfdf8811c6ba0d93db6e9fa25`，`status=completed`、`conclusion=success`；`check / build / test (wasm-gc)`（job `156268477850`，`moon fmt --check`/`moon check --deny-warn`/`moon build`/`moon test`/路径检查全部 success）与 `build / test (native)`（job `156268477547`，build/test 全部 success）：<https://github.com/Xcsa-ee/moonrst/actions/runs/50643402465>。逐 job/step 见 [docs/ci-evidence.md](docs/ci-evidence.md)。
- **0.3.0 发布前基线（历史保留）** `4dfa599`（第 46 条提交）：run `50618849541`（run_number 41），`head_sha=4dfa59997c5244e6bcbc24f8e6cd9f2f6ef09e56`，`status=completed`、`conclusion=success`；`check / build / test (wasm-gc)`（job `156191653195`，check/fmt/build/test/路径检查全部 success）与 `build / test (native)`（job `156191653507`，build/test 全部 success）：<https://github.com/Xcsa-ee/moonrst/actions/runs/50618849541>。
- **0.3.0 验证基线** `50fcccc`：run `50504372173`（run_number 38），`head_sha=50fcccca42bcca62aa3dfab691258021bdd2bc4d`，`status=completed`、`conclusion=success`；`check / build / test (wasm-gc)`（job `155834486386`，steps 1–10 与收尾 step 20/21 全部 success）与 `build / test (native)`（job `155834486118`，steps 1–6 与收尾 step 12/13 全部 success）：<https://github.com/Xcsa-ee/moonrst/actions/runs/50504372173>。逐 step 原文见 [docs/ci-evidence.md](docs/ci-evidence.md)。
- **0.3.0 提交**：`ac367b9`（功能，第 42 条）：B1–B9 源码与旧测试期望更新；`50fcccc`（测试/fixture，第 43 条）：新增 B1–B9 fixture、`b_features_wbtest.mbt`、diff.py 更新；`dc7efbc`（发布准备，第 44 条）：同步 README/CHANGELOG/差异清单/证据并把 `moon.mod` 升至 0.3.0，run `50618297818` 双 job success（<https://github.com/Xcsa-ee/moonrst/actions/runs/50618297818>）。`dc7efbc` 及之后的版本/证据文档提交不改 `src/`、`cmd/`、`tests/`（其中 `a4913d5`→`a14741b` 的 3 条仅 docs/README/CHANGELOG 提交也不改 `src/`、`cmd/`、`tests/`）。
- 历史 0.2.2 基线（保留）：`6a3817b`（第 22 条）run `48989562632` 双 job success；`926bc4f`（第 26 条）run `49074216434` success（`784c863` 的 run `49074003779` 因本机绝对路径失败，`ee2d24f` run `49074113800` 修复后 success）；PR #4 `266f7d5` run `50054704985` success；PR #6 `bc181b5` run `50060658296` success；`a26abc4` run `50066548376` success；`2c4b41b` run `50069461530` success；`06dd16d`（第 41 条）run `50324828852` success；`b31eeeb`（第 40 条）run `50322811881` success。完整列表与失败说明见 [docs/ci-evidence.md](docs/ci-evidence.md)。

## 开发时间线与提交说明

开发时间线（`git log --date=short`，+0800 本地日期）：2026-12-06 00:23 至 2026-12-22（截至本轮整改前 HEAD `0601210` 共 62 条；2026-12-22 单日 12 条均为 docs/验收证据提交）。0.3.0 验证基线 `50fcccc` 为第 43 条提交；其后版本/证据文档提交在 git log 单列，不改代码。历史 0.2.2 时期共 40 条（`b31eeeb`）并在其后有第 41 条文档收尾 `06dd16d`。没有倒签日期，也没有改写历史。

**如实说明提交分布**：项目在本地从零实现，首日（12-06）完成 L1–L4 主链路后一次性推送 14 条；随后按对拍失败和验收意见逐条修复，12-07、12-08、12-12、12-13、12-17、12-18 有集中修复/证据提交。按验收反馈 0.3.0 起改为按功能/测试/证据分离的小步提交：`ac367b9`（B1–B9 实现）→ `50fcccc`（fixture 与单测）→ 后续文档/发布证据提交；没有拆分空提交，也未改写旧历史。

**提交约定（2026-12-22 验收整改起执行，不回改历史）**：证据/文档类改动按验收项合并提交，不拆成碎片提交；提交正文注明对应的真实开发提交（如 `0a241a9`–`c868be6`、`ac367b9`、`50fcccc`）与改动范围，避免把证据提交误读为功能开发；功能/缺陷修复一律配套 issue 或 PR（沿用 Issue #1/#2 与 PR #3/#4/#6 的做法）；不补造、不改写或倒签历史提交。2026-12-12 的 Issue #1/#2 与 PR #3 创建/合并时间接近（约 1 分钟）是 GitHub 上的实际记录，不再改动也不再补造。

**功能性提交与解决的问题**：

| SHA | 日期 | 解决的问题 |
|---|---|---|
| `0a241a9` | 12-06 | 初始实现：RST 解析器 + HTML5 渲染器主链路 |
| `a22d150` | 12-06 | standalone fixture 改为比较真实文档级内容 |
| `c87683b` | 12-06 | 替换定义中的 `date` 不再回显格式串 |
| `9668171` | 12-06 | 补 `line-block` / `default-role` / `role` 三个指令 |
| `928c978` | 12-06 | 修 `contents` id、auto-toc、前置目标阻断标题提升 |
| `70cdbba` | 12-06 | `csv-table` 分隔选项生效、四个指令选项落地 |
| `8de5045` | 12-07 | 表格/目录/节编号选项落地，`:name:` 统一实现 |
| `3f97f86` | 12-08 | 实现 `meta` 指令；禁止行内标记嵌套（0.2.0） |
| `c868be6` | 12-08 | `meta` 块顺序对齐 docutils；版本升 0.2.1 |
| `3e01b40` | 12-12 | 第三方声明、表格负向诊断、`include` 缺口显式化（0.2.2） |
| `beb8be4` / `197f0f7` / `9d073bb` | 12-06 | CI：锁定 wasm-gc、增加 native job、本地绝对路径守卫 |
| `533b3ab` / `e5f8759` / `9013942` | 12-07/08 | 差异清单登记与按最终范围重排 |
| `6a3817b` | 12-12 | 0.2.2 验收证据：CHANGELOG、验证输出、CI 记录、诊断样例、演示 |
| `ac367b9` | 12-19 | **0.3.0：B1–B9 全部实现**（受控 include/raw file/raw url/date 时钟、contents 回链与父链局部目录、指令 class/figclass/subtitle、docinfo、title 语义），150 单测通过 |
| `50fcccc` | 12-19 | 0.3.0 对拍 fixture 与单测补齐（39 fixture：37 pass + 2 skip；新增 project-only 38/39） |

旧 0.2.2 时期 22 条中 17 条为功能与工程实质变更；`6a3817b` 之后至 `06dd16d` 的 19 条主要为文档/示例/CI 记录提交（`e5f316b`、`784c863`、`ee2d24f`、`926bc4f`、`0e8f7dc`、`7aea8d3`、`43b0749`、`266f7d5`、`79a0960`、`3ea9dc5`、`bc181b5`、`7538e0a`、`a26abc4`、`2c4b41b`、`f81b2f4`、`d7e838d`、`f77630c`、`b31eeeb`、`06dd16d`）。0.3.0 起功能提交（`ac367b9`）与测试/fixture 提交（`50fcccc`）分离，版本/证据文档提交另列。

**截至 2026-12-22 本轮整改前共 62 条提交**：实质功能提交 17 条（0.2.2 时期口径），另 0.3.0 有功能提交 `ac367b9` 与测试/fixture 提交 `50fcccc` 2 条；其余 43 条为文档/证据/发布/CI 记录提交（其中 2026-12-22 单日 12 条全部为 `docs(acceptance)` 提交，无代码改动）。

**2026-12-22 单日 12 条 docs 提交与验收项对应**：`6959cca` 报名凭证复核（项1，维持未提供）；`9b3d8a4` 验收基线 CI 记录（项2）；`7a73aad`/`a55898a`/`fc6f98e` 0.3.0 发布口径与 README 快照差异（项3）；`48c90d1` 演示基线口径（项4）；`44fda22` 申报书同步与整改索引（项5）；`0af7e31` 第三方依赖声明（项6）；`617c665` 提交约定（项7）；`1a36cab` 验证能力证据（项8）；`7e9a048` 复跑证据与章程边界复核（项8/章程口径）；`0601210` 依赖边界措辞（项6/边界）。截至本轮前 GitHub 上 Issue 仅 #1/#2/#5、PR 仅 #3/#4/#6，均为 12-12/12-17 的文档类记录，未补造历史；今后如继续开发，功能改动必须配套新 Issue/PR 并保留真实日期。

**真实处理记录**（GitHub API 实测均在 2026-12-12T15:07Z 创建，早于验收/合并，未倒签）：

| 记录 | 标题 | 状态（API 时间） | 链接 |
|---|---|---|---|
| Issue #1 | 验收 P0：版本、测试数、README 引用与 CHANGELOG | closed；created `2026-12-12T15:07:28Z`，closed `2026-12-12T15:08:22Z` | <https://github.com/Xcsa-ee/moonrst/issues/1> |
| Issue #2 | 验收 P1/P2：CI 证据、演示材料、诊断样例与验证输出 | closed；created `2026-12-12T15:07:35Z`，closed `2026-12-12T15:08:22Z` | <https://github.com/Xcsa-ee/moonrst/issues/2> |
| PR #3 | docs: 补齐验收证据（CHANGELOG、验证输出、CI 记录、诊断样例与演示） | merged（squash，合并提交 `6a3817b`）；created `2026-12-12T15:07:45Z`，merged `2026-12-12T15:08:21Z` | <https://github.com/Xcsa-ee/moonrst/pull/3> |

Issue #1/#2 与 PR #3 均创建于 2026-12-12 15:07 UTC（北京时间 23:07），早于合并/验收；它们不是为 12-06 历史提交补造的。后续变更继续使用工单/PR 记录，并保留真实日期。

## 发布证据

- **mooncakes 已发布 0.3.0**（包页面 <https://mooncakes.io/docs/Xcsa-ee/moonrst>，2026-12-20T15:12:28Z，`latest_version=0.3.0`、`build_status=success`）。
- 发布过程：`moon publish` CLI 在打包与解包检查通过后上传失败（`send failed because receiver is gone`），改用同一认证 token 与同一 `_build/publish/Xcsa-ee-moonrst-0.3.0.zip` 通过 `https://mooncakes.io/api/v0/publish` 的 multipart 接口完成发布（返回 `200 {"status":"ok"}`）。
- 全新工程验证：新目录 `moon new consumer` + `moon add Xcsa-ee/moonrst@0.3.0` 后 `moon build --target wasm-gc` / `moon run cmd/main --target wasm-gc` 通过（输出 `<p>Hello <em>world</em></p>` 与列表）。完整记录、历史 0.2.2 证据与剩余待补项见 [docs/publish-evidence.md](docs/publish-evidence.md)。
- 包页 README 快照与仓库 README 的差异范围已登记（发布时快照与当前仓库文档在「验证命令与实测输出」「CI、仓库公开性与基线口径」「开发时间线与提交说明」「发布证据」「演示与证据范围」5 个文档段落措辞不同；无功能/API/安装/使用/支持范围差异；不发布 0.3.1），见 [docs/publish-evidence.md](docs/publish-evidence.md) 与 [docs/charter-discrepancies.md](docs/charter-discrepancies.md) §4。

## 演示与证据范围

- **演示/录屏基线 `a4913d5`（第 47 条），当前 HEAD `0601210`（第 62 条），其间提交仅 docs/README/CHANGELOG、不改 `src/`、`cmd/`、`tests/`（2026-12-20 22:48 +08:00 录制）**：`docs/demo-recording-0.3.0.mp4` 为演示基线 `a4913d5` 实际终端窗口录屏（991×518，70 帧 × 1 fps，经 PrintWindow 逐帧采集，无剪辑），画面顺序为：`git rev-parse HEAD`（首帧显示 `a4913d5bcdbe7d0719515853a659816e38b76f53`）→ `moon test --target wasm-gc`（`Total tests: 150, passed: 150, failed: 0.`）→ `sh examples/single.sh` → `sh examples/batch.sh` → `sh examples/batch_fragment.sh` → `moon run examples/diagnostics` → `python tests/diff.py`（`37 passed, 0 failed, 2 skipped, 39 total`）→ `moon run examples/fragment_api --target wasm-gc`。范围：仅终端命令段，不含浏览器与 CI 页面。
- **演示基线浏览器渲染截图（当前 HEAD 仅 docs 提交，不改渲染结果）**：`docs/demo-browser-hello-0.3.0.png`（2026-12-20，Edge 打开 `examples/output/hello.html` 的实际截图，1256×808，可见标题、行内标记、列表与代码块）。
- **演示基线 CI 页面截图**：`docs/demo-ci-run-0.3.0.png`（2026-12-20，演示基线 `a4913d5` 的 run `50638421509`，页面显示 Success 与两个 job 绿色通过；当前 HEAD `0601210` 的 run `51062734975` 双 job success，历史 run `50643402465` 亦通过，见 [docs/ci-evidence.md](docs/ci-evidence.md)）。
- **历史材料（仅存档，不作当前证据）**：`docs/demo-recording.mp4`（2026-12-13，基线 `6a3817b`）、`docs/demo-browser-hello.jpg`、`docs/demo-ci-run.jpg`（2026-12-17，基线 `2c4b41b`）、`docs/demo-synthetic-not-recording.mp4`（旧合成视频，非桌面录制，已移出证据引用）。
- 0.3.0 验证基线 `50fcccc` 的终端操作路径已于 2026-12-20 19:12:42 +08:00 在全新目录/无缓存环境实际执行，原始输出与耗时记录在 [docs/verify-output.txt](docs/verify-output.txt)（文本证据）。
- 官网“参赛必读”截图（`docs/demo-official-must-read*.jpg`，2026-12-17）与章程口径差异单列说明见 [docs/charter-discrepancies.md](docs/charter-discrepancies.md)。

## 支持范围

已实现（F1.x–F6.x；0.3.0 B1–B9）：

| 层 | 内容 |
|---|---|
| L1 | 行切分、尾随空白、制表符 8 列展开、`\r\n`/`\r` 归一、BOM、公共缩进剥离、空行归一 |
| L2 块级 | 节与标题（含上下装饰线、层级冲突检测）、段落、项目符号/枚举/定义/字段/选项列表、块引用、行块、字面块、引用式字面块、doctest、过渡线、网格表、简单表 |
| L2 显式 | 注释/空注释、超链接目标（含续行 URI）、脚注与引文、替换定义、指令分派与整体回退 |
| 指令 | 9 种提示块 + `admonition`、`image`、`figure`、`code`/`code-block`、`parsed-literal`、`math`、`rubric`、`topic`、`sidebar`、`epigraph`/`pull-quote`/`highlights`、`container`、`compound`、`contents`（含 `:backlinks:`/`:local:`）、`sectnum`、`table`、`csv-table`、`list-table`、`replace`、`target-notes`、`raw`（html 格式；`:file:` 受控、`:url:` 宿主注入）、`include`（受控只读）、`class`、`header`、`footer`、`title`、`line-block`、`default-role`、`role`、`date`（替换定义可注入时钟）、`meta`（standalone 写入 `<head>`，fragment 丢弃） |
| L2 行内 | 强调/加粗、行内字面、解释文本与两种角色词序、命名/匿名/内联引用、脚注与引文引用、替换引用、上下标、缩写、行内数学/代码/原文、转义、未闭合恢复；**行内标记不可嵌套**（内层按字面文本处理，对拍 fixture 31） |
| L3 | 替换展开（深度上限 8）、引用解析（命名 / 匿名 FIFO / 内联）、脚注编号与符号序列、目录生成与回链、节编号、`target-notes` 反向脚注（只对"被引用过且有 URI"的目标生成，插在指令位置）、docinfo 字段提升 |
| L4 | 元素→标签映射、`& < >` 转义（属性另加引号）、standalone/fragment、class/id、表格 `thead/tbody` + `colspan/rowspan`、诊断渲染 |

## 已知不支持项、当前不做与阶段性未完成

差异分级与逐条计划见 `tests/allowed-differences.md`：A 类为纯输出形态差异（A1 已由 B2 对齐并保留编号；其余 A2–A15 为形态差异），**B 类阶段性未完成当前 0 条（B1–B9 已在 0.3.0 全部实现）**，C 类规范不兼容项当前 0 条。

### 当前不做（不属于 RST 规范）

- **不做 Sphinx 扩展**：`:ref:`、`:doc:`、toctree、domain 等均不在范围（F4.10 约定第一版不做 `ref`）。
- **不做本地化**：仅英文；指令名/角色名不接受本地化别名。
- **不做非 HTML writer**：LaTeX/ODT/man 等不实现。
- **不做网络访问默认开启**：`raw :url:` 需要宿主注入 `url_fetcher`（scheme 仅 http/https，大小上限 200000 字符；超时由宿主 fetcher 负责）；CLI 默认不联网。

### B1–B9 完成清单（对应 `tests/allowed-differences.md`）

| 编号 | 项目 | 0.3.0 状态 | 测试/fixture 定位 |
|---|---|---|---|
| B1 | `include` 指令 | 已实现：受控只读、根目录限制、拒绝绝对路径与 `..`、大小/递归深度上限，支持 literal/code/切片 | `b_features_wbtest.mbt`；`32-include.rst`+`32-include.inc.txt` |
| B2 | `contents :backlinks:` | 已实现：`toc-entry-N` id 与 top/entry/none `toc-backref` 回链 | `35-contents-backlinks.rst`；单测 |
| B3 | `raw :file:` | 已实现：复用 B1 守卫 | `33-raw-file.rst`+`33-raw-file.html`；单测 |
| B4 | `raw :url:` | 已实现：http/https 白名单 + 宿主注入 fetcher + 大小上限；CLI 默认受控拒绝 | `38-raw-url.rst`（project-only）；单测含注入成功路径 |
| B5 | 替换定义 `date` | 已实现：宿主注入时钟；无时钟保留诊断；strftime 子集 | `37-date-subst.rst`（固定时钟对拍）；单测 |
| B6 | `contents :local:` 容器层级 | 已实现：容器递归 + 真实父链层级 | `39-contents-local-container.rst`（project-only）；单测 |
| B7 | 指令 `:class:` / `:figclass:` / `:subtitle:` | 已实现：docutils 接受的指令选项均挂载（topic/sidebar/compound/parsed-literal/rubric/math/line-block/target-notes/raw/table 系/code/figure）；订正引用/header/footer 无此选项 | `34-class-options.rst`；单测 |
| B8 | 文首字段列表 → `docinfo` | 已实现：`<dl class="docinfo[ simple]">`、规范字段标签/class | `36-docinfo.rst`；单测 |
| B9 | `.. title::` | 已实现（按 docutils 0.23.1 实测）：写入 `<title>` 且优先于节标题，不产生 `<h1>` | `14-title.rst`+单测 |

### 行为边界（已实现，形态差异见 A 类）

- **`raw` 指令只支持 `html` 格式**：`html` 格式原样直出；其它格式（latex/rst/man 等）在 HTML 输出中丢弃，与 docutils 的 writer 匹配规则一致。`:raw:` 行内角色仍按转义文本输出。
- **class 挂载**：0.3.0 已把 B7 覆盖的指令 class 挂到元素自身；其余未列元素仍可能退化为 `<div class>` 包裹（A11）。
- **title 优先级**：`.. title::` 写入 `<title>` 并优先于提升的节标题；`<h1 class="title">` 只来自节标题提升；无节标题且无 `.. title::` 时 `<title>` 为空（docutils 源码路径标题不输出，A 类差异）。
- **target-notes 只处理外部目标**：仅把"被引用过且有 URI"的命名目标转成脚注；内部目标不转；`:class:` 按 docutils 形态挂到生成的引用标记上。
- **MathML 不输出**：数学内容保留原始 TeX 文本（A3）。
- **目录/脚注锚点**：0.3.0 起 `contents` 输出 `toc-entry-N` 与 `toc-backref`（A1 已对齐）；脚注引用编号仍按 A2/A6 形态。
- **角色表是解析器级全局状态**：`.. role::` 与 `.. default-role::` 的生效范围是整个文档，`parse()` 入口重置。
- **`meta` 指令已实现**：`.. meta::` 的 `:key: value`（含 `:attr=value:` 与续行）收集为 `<head>` 的 meta 标签，standalone 输出、fragment 丢弃（fixture 30 与 docutils 逐字对拍）。

## 章程与官网口径差异

章程原文同时出现两套基础激励表述：5.1 阶段一 150 元启动支持、阶段三 350 元完成支持且合计 500 元/项目（第 179、231–233 行）；六、激励机制又写“26年 12月起，激励机制调整为总结价值 800 元的：启动支持：价值 300 元的 MoonBit365 Token 使用额度；验收奖励：500 元”（第 266–268 行），并在第 301–302 行表格仍列 2050 元/350 元、第 308 行注明 12 月后调整。官网“参赛必读”截图（2026-12-17）仍显示 150 元启动支持 + 350 元完成支持。引用以章程原文为准，不自行选择适用口径；逐字原文、行号与官网截图说明见 [docs/charter-discrepancies.md](docs/charter-discrepancies.md)。

## 参考实现范围

本实现以 **docutils**（Python，事实标准，本机 0.23.1 用于差分对拍）为第一基准，
以 **flying-sheep/rust-rst**（Rust，MIT OR Apache-2.0 双许可，document_tree / parser / renderer 三段分层）为第二基准。

参考范围严格限定为：状态机分层思路、元素/节点集合、HTML 标签与类名约定、转义规则。
**未复制任何源代码**：所有 MoonBit 代码为按规范与实测输出重写；未移植 Sphinx 扩展、未移植本地化资源。B1/B3/B4 的 include/raw 文件与 URL 读取是按本项目安全边界（根目录限制、路径穿越拒绝、大小/深度上限、宿主注入 fetcher）独立实现的，不复制 docutils 实现。Docutils 主体为公有领域，例外文件为 BSD-2-Clause / BSD-3-Clause / GPL-3.0-or-later（逐项见 `THIRD_PARTY_NOTICES.md`）；rust-rst 为 MIT 与 Apache-2.0 双许可（各 crate `Cargo.toml` 标注 `MIT OR Apache-2.0`）。本项目只对齐行为与输出结构，不引入其代码。

## 许可证

Apache-2.0，见 `LICENSE`。参考的上游项目（Docutils 0.23.1、flying-sheep/rust-rst）的许可证与使用范围见 `THIRD_PARTY_NOTICES.md`。
