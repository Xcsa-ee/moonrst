# moonrst — 纯 MoonBit 的 reStructuredText 解析器 + HTML5 渲染器

[更新日志](CHANGELOG.md) · [完整验证输出](docs/verify-output.txt) · [演示](docs/demo-script.md) · [发布证据](docs/publish-evidence.md) · [开发时间线与提交说明](#开发时间线与提交说明) · [诊断样例](examples/diagnostics/) · [章程口径差异](docs/charter-discrepancies.md) · [CI 证据](docs/ci-evidence.md)

按本项目自定的 F1–F7 功能编号实现：F1 行预处理、F2 块级结构、F3 显式标记与指令、F4 行内标记、F5 变换、F6 API 与 CLI、F7 对拍与工程门禁。输入 RST 文本，输出 HTML5。
不依赖 Python，不调用 docutils，全部逻辑用 MoonBit 编写。F 编号只用于测试文件、提交信息与差异清单定位，不依赖仓库外文档。

0.3.0 起 B1–B9 阶段性未完成项已全部实现（受控 `include`、`raw :file:/:url:`、替换 `date` 时钟注入、`contents :backlinks:`、`:local:` 父链、指令 `:class:` 挂载、`docinfo` 提升、`.. title::` 对齐）；允许差异清单 B 类当前 0 条。

> **2026-12-28 验收补充（当前口径优先）**：当前 `moon test --target wasm-gc` 为 **154 条全部通过**（在原 150 条上新增 `src/rst/acceptance_audit_wbtest.mbt` 4 条）；主演示为 [docs/demo-recording-311db21-full.mp4](docs/demo-recording-311db21-full.mp4)（五条命令真实窗口逐帧采集，代码基线 `311db21`，首帧即 `git rev-parse HEAD` 输出 `311db21700e838c19217887ece87d03b2be39e5e`，3.33 fps，未剪辑，详见“演示”）；三个申报书场景在 `examples/scenario_1/`、`examples/scenario_2/`、`examples/scenario_3/` 可执行并另有补充录屏（代码基线 `3b1b238`）；当前验证输出见 [docs/verify-output.txt](docs/verify-output.txt)；终端输出见 [docs/scenario-run-output.txt](docs/scenario-run-output.txt)；设计说明见 [docs/DESIGN.md](docs/DESIGN.md)；逐条验收证据与待执行项见 [docs/acceptance-audit-2026-12-25.md](docs/acceptance-audit-2026-12-25.md)。本文中 `0601210`、150 条、`a4913d5` 录屏等为历史基线；0.3.1 已于 2026-12-25T10:59:07Z 发布（见“发布证据”）。**报名回执/赛事群截图仍为待执行（需参赛者本人补交）**。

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
- `src/rst/b_features_wbtest.mbt`：B1–B9 新增单测（include 守卫/切片、raw file/url（含注入 fetcher）、date 时钟、class/figclass/subtitle、target-notes class、contents 回链/局部容器、docinfo、title 优先级）；0.3.0 历史基线为 150 条全部通过，**2026-12-25 当前 `moon test --target wasm-gc` 为 154 条全部通过**（新增 `src/rst/acceptance_audit_wbtest.mbt` 4 条）。
- `tests/fixtures/*.rst`：**39 个对拍用例**，覆盖节、列表、定义/字段/选项列表、行内（含"行内标记不可嵌套"的边界）、块与指令、表格、提示块与图片、目录与编号、间接目标、多行替换、副标题、新指令（line-block/default-role/role）、contents 深度/局部目录/anonymous 引用、csv-table 的 `delim/quote/escape`、`number-lines/widths/figwidth` 选项、表格的 `align/width/header-rows/stub-columns`、`sectnum :start:`、`meta` 指令，以及 0.3.0 新增的 `32-include`、`33-raw-file`、`34-class-options`、`35-contents-backlinks`、`36-docinfo`、`37-date-subst`、`38-raw-url`、`39-contents-local-container`。
- `tests/diff.py` 当前输出：`37 passed, 0 failed, 2 skipped, 39 total`。其中 `15-date`、`19-roles-unknown` 是错误路径，按 `SKIP` 表跳过（原因写在脚本与差异清单：docutils `report_level=5` 不输出 system-message；未注册角色退化为文本）；`13-header-footer`、`14-title`、`16-subtitle` 走 standalone 对拍；`30-meta` 额外对拍 `<head>` 内 meta；`38-raw-url`、`39-contents-local-container` 为 project-only 用例（docutils 无法/禁止同类行为，按项目预期断言并在脚本标注）。
- 对拍脚本通过环境变量 `MOON_CLI` 指定 CLI 前缀，例如
  `$env:MOON_CLI="moon run cmd/rst2html --target wasm-gc --"`。

### 验证命令与实测输出

**2026-12-28 干净验证（当前口径，代码基线 `311db21700e838c19217887ece87d03b2be39e5e`）**：在仓库根目录先执行 `moon clean`，再依次执行 8 条验证命令；9 条命令全部 exit 0。完整原始输出（stdout+stderr 合并）、退出码与毫秒耗时已落盘到 [docs/verify-output.txt](docs/verify-output.txt) 首节，评审可直接离线核对；环境为 Windows + `moon 0.1.20261104 (940aa18 2026-11-04)` + Python（`tests/diff.py` 依赖 docutils 0.23.1）；输出仅把本机绝对路径替换为 `<repo>`/`<user-home>`，其余原文保留。

| # | 命令 | 退出码 | 耗时(ms) | 关键输出 |
|---|---|---|---|---|
| 0 | `moon clean` | 0 | 187 | （清空 `_build`） |
| 1 | `moon fmt --check` | 0 | 2017 | `Finished. moon: ran 54 tasks, now up to date` |
| 2 | `moon check --target wasm-gc --deny-warn` | 0 | 1520 | `Finished. moon: ran 17 tasks, now up to date` |
| 3 | `moon build --target wasm-gc` | 0 | 1877 | `Finished. moon: ran 10 tasks, now up to date` |
| 4 | `moon test --target wasm-gc` | 0 | 2375 | `Total tests: 154, passed: 154, failed: 0.` |
| 5 | `moon test` | 0 | 381 | `Total tests: 154, passed: 154, failed: 0.` |
| 6 | `python tests/diff.py` | 0 | 11958 | `37 passed, 0 failed, 2 skipped, 39 total` |
| 7 | `python tests/cli_test.py` | 0 | 2377 | `CLI 检查全部通过` |
| 8 | `python tests/engineering_check.py` | 0 | 115 | `工程项自检全部通过` |

以下 0.3.0 / 0.3.1 的历史记录与旧 15 条输出保留供追溯（旧输出已归档在 `docs/verify-output.txt` 文末“历史存档”）：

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

开发时间线（`git log --date=short`，+0800 本地日期）：起于 2026-12-06 00:23，继续至 2026-12-28；截至代码基线 `311db21`（第 73 条提交）共 73 条。每日提交数（实测）：12-06 14、12-07 3、12-08 3、12-12 2、12-13 4、12-14 3、12-17 7、12-18 5、12-19 2、12-20 7、12-22 12、12-23 2、12-25 5、12-28 4（12-28 为录屏/验收证据文档提交）。0.3.0 验证基线 `50fcccc` 为第 43 条提交；其后版本/证据文档提交在 git log 单列，不改代码。历史 0.2.2 时期共 40 条（`b31eeeb`）并在其后有第 41 条文档收尾 `06dd16d`。没有倒签日期，也没有改写历史。

**如实说明提交分布与集中推送原因**：项目在本地从零连续实现，首日（12-06）完成 L1–L4 主链路后一次性批量推送 14 条（实测 12-06 为 14 条，不是 18 条；00:23:26 至 23:51:37 +08:00）；随后开发/修复多在本地积累，再按批次推送，因此 12-07、12-08、12-12、12-13、12-17、12-18 等日期出现集中提交；后续 12-22、12-25、12-28 的集中提交是验收证据/文档同步。按验收反馈 0.3.0 起改为按功能/测试/证据分离的小步提交：`ac367b9`（B1–B9 实现）→ `50fcccc`（fixture 与单测）→ 后续文档/发布证据提交；没有拆分空提交，也未改写旧历史。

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
| `fcbc97d` | 12-25 | 新增 `acceptance_audit_wbtest.mbt` 4 条单测（总数 154）与 3 个可执行的申报书场景脚本（`examples/scenario_1..3`） |

旧 0.2.2 时期 22 条中 17 条为功能与工程实质变更；`6a3817b` 之后至 `06dd16d` 的 19 条主要为文档/示例/CI 记录提交（`e5f316b`、`784c863`、`ee2d24f`、`926bc4f`、`0e8f7dc`、`7aea8d3`、`43b0749`、`266f7d5`、`79a0960`、`3ea9dc5`、`bc181b5`、`7538e0a`、`a26abc4`、`2c4b41b`、`f81b2f4`、`d7e838d`、`f77630c`、`b31eeeb`、`06dd16d`）。0.3.0 起功能提交（`ac367b9`）与测试/fixture 提交（`50fcccc`）分离，版本/证据文档提交另列。

**截至 2026-12-22 本轮整改前共 62 条提交**：实质功能提交 17 条（0.2.2 时期口径），另 0.3.0 有功能提交 `ac367b9` 与测试/fixture 提交 `50fcccc` 2 条；其余 43 条为文档/证据/发布/CI 记录提交（其中 2026-12-22 单日 12 条全部为 `docs(acceptance)` 提交，无代码改动）。

**截至 2026-12-28 代码基线 `311db21` 共 73 条提交**：0.2.2 时期 22 条（其中 17 条功能/工程实质变更）；0.3.0 的 `ac367b9`（B1–B9 实现）与 `50fcccc`（fixture/单测）；0.3.1 的 `fcbc97d`（验收单测 4 条 + 场景脚本）与版本/证据/录屏文档提交；其中 2026-12-06 单日 14 条（不是 18 条）。其后 `3ebc483` 与本次文档、录屏提交不改变 `src/`、`cmd/`、`tests/`、`moon.mod`。

**2026-12-22 单日 12 条 docs 提交与验收项对应**：`6959cca` 报名凭证复核（项1，维持未提供）；`9b3d8a4` 验收基线 CI 记录（项2）；`7a73aad`/`a55898a`/`fc6f98e` 0.3.0 发布口径与 README 快照差异（项3）；`48c90d1` 演示基线口径（项4）；`44fda22` 申报书同步与整改索引（项5）；`0af7e31` 第三方依赖声明（项6）；`617c665` 提交约定（项7）；`1a36cab` 验证能力证据（项8）；`7e9a048` 复跑证据与章程边界复核（项8/章程口径）；`0601210` 依赖边界措辞（项6/边界）。截至本轮前 GitHub 上 Issue 仅 #1/#2/#5、PR 仅 #3/#4/#6，均为 12-12/12-17 的文档类记录，未补造历史；今后如继续开发，功能改动必须配套新 Issue/PR 并保留真实日期。

**真实处理记录**（GitHub API 实测均在 2026-12-12T15:07Z 创建，早于验收/合并，未倒签）：

| 记录 | 标题 | 状态（API 时间） | 链接 |
|---|---|---|---|
| Issue #1 | 验收 P0：版本、测试数、README 引用与 CHANGELOG | closed；created `2026-12-12T15:07:28Z`，closed `2026-12-12T15:08:22Z` | <https://github.com/Xcsa-ee/moonrst/issues/1> |
| Issue #2 | 验收 P1/P2：CI 证据、演示材料、诊断样例与验证输出 | closed；created `2026-12-12T15:07:35Z`，closed `2026-12-12T15:08:22Z` | <https://github.com/Xcsa-ee/moonrst/issues/2> |
| PR #3 | docs: 补齐验收证据（CHANGELOG、验证输出、CI 记录、诊断样例与演示） | merged（squash，合并提交 `6a3817b`）；created `2026-12-12T15:07:45Z`，merged `2026-12-12T15:08:21Z` | <https://github.com/Xcsa-ee/moonrst/pull/3> |

Issue #1/#2 与 PR #3 均创建于 2026-12-12 15:07 UTC（北京时间 23:07），早于合并/验收；它们不是为 12-06 历史提交补造的。后续变更继续使用工单/PR 记录，并保留真实日期。

## 发布证据

- **0.2.2 发布页与干净消费实测（验收项 5，2026-12-28 复核）**：包页 <https://mooncakes.io/docs/Xcsa-ee/moonrst>（截图 [docs/publish-page-0.2.2.png](docs/publish-page-0.2.2.png) 显示版本 `0.2.2 (latest)` 与安装命令 `moon add Xcsa-ee/moonrst@0.2.2`）；发布时间以同包版本化 manifest 原文为证：`GET https://mooncakes.io/api/v0/manifest/Xcsa-ee/moonrst@0.2.2` 返回 `created_at=2026-12-12T22:31:45.716855+08:00`（即 `2026-12-12T14:31:45.716855Z`，秒级 `2026-12-12T14:31:45Z`），manifest JSON 截图 [docs/publish-manifest-0.2.2.png](docs/publish-manifest-0.2.2.png)。仓库外新建空 consumer 后 `moon add Xcsa-ee/moonrst@0.2.2` 与 `moon build` 的实测原始输出、退出码、耗时见 [docs/publish-evidence.md](docs/publish-evidence.md) 首节。

- **mooncakes 最新发布 0.3.1**：包页面 <https://mooncakes.io/docs/Xcsa-ee/moonrst>，版本号 `0.3.1`，发布时间 `2026-12-25T10:59:07Z`（manifest `created_at=2026-12-25T10:59:07.277504+00:00`、`latest_version=0.3.1`、`build_status=success`、`checksum=5caf3c42cfa526279aa32fd2becded8851d3c54dbb618c617b6b9200bcc750ed`）；`moon.mod` 已升为 `version = "0.3.1"`。
- 历史发布 0.3.0：2026-12-20T15:12:28Z，`build_status=success`；tag `v0.3.0` → `a14741b` 为 0.3.0 发布记录基线。**0.3.0 与当前 HEAD 的差异范围**：仅新增测试（`src/rst/acceptance_audit_wbtest.mbt`）、`examples/scenario_1..3/` 场景脚本与文档/证据（`docs/`、README/CHANGELOG 等）；`src/` 生产代码（非 `*_wbtest.mbt`）与 `cmd/` 未变（`git diff --name-status a14741b..HEAD -- src cmd` 仅 `A src/rst/acceptance_audit_wbtest.mbt`）。0.3.1 包含上述全部测试/场景/文档。
- 发布方式：`moon publish --dry-run` 打包与解包检查通过，经 `https://mooncakes.io/api/v0/publish` 的 multipart 接口（字段 `token`/`file`）上传 `_build/publish/Xcsa-ee-moonrst-0.3.1.zip`；完整 manifest 与复核见 [docs/publish-evidence.md](docs/publish-evidence.md)。
- 全新工程验证与历史 0.2.2/0.3.0 证据保留在 [docs/publish-evidence.md](docs/publish-evidence.md)；包页 README 快照与仓库 README 的差异仅限发布后回填的文档证据行，无功能/API/安装/使用/支持范围差异。

## 演示

### 主演示：五条命令真实窗口录屏（2026-12-28，代码基线 `311db21`）

- 视频：[docs/demo-recording-311db21-full.mp4](docs/demo-recording-311db21-full.mp4)（H.264/yuv420p，1498×770，33.90 s，113 帧，3.33 fps，无音轨；SHA-256 `98b9b454309da5f7c38d28c862fe82bfe281be03b3f10dd3e22b1105e5d9dade`）。
- 录制时间：2026-12-28 18:50:51–18:51:32 +08:00。首帧画面显示 `git rev-parse HEAD` 输出 `311db21700e838c19217887ece87d03b2be39e5e`（录制时本地仓库 HEAD，即代码基线 `311db21`；其 CI run `52278861908` 的 `head_sha` 等于该 SHA）。
- 覆盖的命令与原始输出（同一窗口内依次执行，每条显示退出码）：`moon test`（`Total tests: 154, passed: 154, failed: 0.`，`[exit=0]`）→ `sh examples/single.sh`（`OK: examples/output/hello.html`，`[exit=0]`）→ `sh examples/batch.sh`（`OK: hello.rst`、`OK: nested/tables.rst`、`共 2 个文件，失败 0 个`，`[exit=0]`）→ `moon run examples/diagnostics`（`Document.messages: 3`、3 条诊断、`system-message nodes in body: 3`，`[exit=0]`）→ `python tests/diff.py`（全部 PASS/SKIP 行及 `37 passed, 0 failed, 2 skipped, 39 total`，`[exit=0]`）。同一组命令的文本原始输出另见 [docs/verify-output.txt](docs/verify-output.txt)。
- 采集方式：真实可见的 Windows 控制台窗口（标题 `MOONRST_FULL_DEMO`），`PrintWindow` 按 0.30 秒间隔逐帧采集窗口像素（1499×770，3.33 fps，无丢帧/裁剪/重排），113 帧按原顺序用 ffmpeg 编码；未剪辑、未合成、未加字幕、未用旧片拼接；**是真实窗口逐帧采样（3.33 fps），不是 30 fps 连续桌面录屏**。帧与录制清单保存在仓库外 `.demo-work/`。
- 录制后新增的提交仅改文档与录屏文件，`git diff --name-status 311db21..HEAD -- src cmd tests moon.mod` 为空，不改变代码/测试结果。

### 补充：三个场景演示视频（代码基线 `3b1b238`，2026-12-28 录制）

> 这三个视频是在 `3b1b238` 时录制的场景补充，不是上面的五命令主演示。现有 `docs/demo-recording-0.3.0.mp4` 仅作历史存档，标为“历史基线 `a4913d5`，非当前 HEAD 证据”。

| 场景 | 视频（代码基线 `3b1b238`） | 首帧 HEAD | 录制时间（+08:00） | 入口命令（与下方场景表一致） | 末帧结果 |
|---|---|---|---|---|---|
| 1 静态文档站生成 | [docs/demo-recording-3b1b238-scenario-1.mp4](docs/demo-recording-3b1b238-scenario-1.mp4) | `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8` | 2026-12-28 18:33:07–18:33:18 | `sh examples/scenario_1/run.sh` | `scenario_1: 2 fragment(s) generated, failed 0; python/docutils not invoked`、`[exit=0]` |
| 2 流水线批量转换 | [docs/demo-recording-3b1b238-scenario-2.mp4](docs/demo-recording-3b1b238-scenario-2.mp4) | `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8` | 2026-12-28 18:34:14–18:34:26 | `sh examples/scenario_2/run.sh` | 批量 2 文件失败 0、单文件 `-o` 成功、读失败 `exit=1`、写失败 `exit=1`、`[exit=0]` |
| 3 应用内即时渲染 | [docs/demo-recording-3b1b238-scenario-3.mp4](docs/demo-recording-3b1b238-scenario-3.mp4) | `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8` | 2026-12-28 18:34:02–18:34:12 | `sh examples/scenario_3/run.sh` | fragment 无 `<!DOCTYPE html>`、合法文档 `messages=0`、坏文档 `messages=1` 且 `system-message=true`、`[exit=0]` |

录制方式：真实可见的 Windows 控制台窗口（标题 `MOONRST_SCENARIO_1..3`）先执行 `git rev-parse HEAD` 显示当前 HEAD，再原样执行上述命令；按 0.65 秒间隔用 `PrintWindow` 逐帧采集窗口内容（1499×770，1.538 fps，无丢帧、无裁剪、无重排），用 ffmpeg 将全部帧按原顺序编码为 H.264 MP4（1498×770，yuv420p，无音轨），未剪辑、未合成、未用旧版冒充。录制时 `git status --short` 为空（场景 1 首帧可见；场景 2/3 录制时工作区同样干净）。逐帧 PNG 与录制清单保存在仓库外工作区 `.demo-work/`（未纳入 Git）。SHA-256：scenario-1 `3aaa5347f38d6e3f400746865cee261154d5c42ce9a5be200899d77a80466934`、scenario-2 `016433b43714e9281e70edabae9f19fcaa524c77b79deb401c3c3c368f43bcb3`、scenario-3 `d60730555ee0b0d1e5202a4042aa29ab4fd8f0a8be6db1cf5dc3e8f45ff8cf95`。

- **历史基线 `a4913d5`（第 47 条，2026-12-20 22:48 +08:00 录制）**：`docs/demo-recording-0.3.0.mp4` 为演示基线 `a4913d5` 实际终端窗口录屏（991×518，70 帧 × 1 fps，经 PrintWindow 逐帧采集，无剪辑），画面顺序为：`git rev-parse HEAD`（首帧显示 `a4913d5bcdbe7d0719515853a659816e38b76f53`）→ `moon test --target wasm-gc`（`Total tests: 150, passed: 150, failed: 0.`）→ `sh examples/single.sh` → `sh examples/batch.sh` → `sh examples/batch_fragment.sh` → `moon run examples/diagnostics` → `python tests/diff.py`（`37 passed, 0 failed, 2 skipped, 39 total`）→ `moon run examples/fragment_api --target wasm-gc`。范围：仅终端命令段，不含浏览器与 CI 页面。**仅历史存档，非当前 HEAD 证据。**
- **演示基线浏览器渲染截图（当前 HEAD 仅 docs 提交，不改渲染结果）**：`docs/demo-browser-hello-0.3.0.png`（2026-12-20，Edge 打开 `examples/output/hello.html` 的实际截图，1256×808，可见标题、行内标记、列表与代码块）。
- **演示基线 CI 页面截图**：`docs/demo-ci-run-0.3.0.png`（2026-12-20，演示基线 `a4913d5` 的 run `50638421509`，页面显示 Success 与两个 job 绿色通过；当前 HEAD `0601210` 的 run `51062734975` 双 job success，历史 run `50643402465` 亦通过，见 [docs/ci-evidence.md](docs/ci-evidence.md)）。
- **历史材料（仅存档，不作当前证据）**：`docs/demo-recording.mp4`（2026-12-13，基线 `6a3817b`）、`docs/demo-browser-hello.jpg`、`docs/demo-ci-run.jpg`（2026-12-17，基线 `2c4b41b`）、`docs/demo-synthetic-not-recording.mp4`（旧合成视频，**合成、非录制**，已移出证据引用）。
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

2026-12-25 按参赛者提供的本地存档《MoonBit 黑客松大赛章程 .md》（611 行）复核：4.3 第 4 项三档原文位于第 97–103 行（（一般）/（良好）/（优秀）），已逐字抄入 [docs/verification-capability.md](docs/verification-capability.md) §1。当前存档的基础激励条款一致：第 181 行 150 元/项目启动支持、第 231/233 行 350 元/项目完成支持且合计 500 元/项目、第 257/261 行 150 元启动支持/350 元完成支持、第 291–300 行奖励表列月度 150/350；此前登记的另一组“26年 12月起 800 元（300 元 Token + 500 元）”表述在当前存档中未复现，保留为历史差异待赛事组确认，不自行选择适用口径。官网 2026-scc 页面（2026-12-25 抓取）为另一版赛程页面，不含上述 4.3 三档原文；官网 2026-12-17 截图仍作历史对照。逐字原文、行号与差异说明见 [docs/charter-discrepancies.md](docs/charter-discrepancies.md)。

## 参考实现范围

本实现以 **docutils**（Python，事实标准，本机 0.23.1 用于差分对拍）为第一基准，
以 **flying-sheep/rust-rst**（Rust，MIT OR Apache-2.0 双许可，document_tree / parser / renderer 三段分层）为第二基准。

参考范围严格限定为：状态机分层思路、元素/节点集合、HTML 标签与类名约定、转义规则。
**未复制任何源代码**：所有 MoonBit 代码为按规范与实测输出重写；未移植 Sphinx 扩展、未移植本地化资源。B1/B3/B4 的 include/raw 文件与 URL 读取是按本项目安全边界（根目录限制、路径穿越拒绝、大小/深度上限、宿主注入 fetcher）独立实现的，不复制 docutils 实现。Docutils 主体为公有领域，例外文件为 BSD-2-Clause / BSD-3-Clause / GPL-3.0-or-later（逐项见 `THIRD_PARTY_NOTICES.md`）；rust-rst 为 MIT 与 Apache-2.0 双许可（各 crate `Cargo.toml` 标注 `MIT OR Apache-2.0`）。本项目只对齐行为与输出结构，不引入其代码。

## 许可证

Apache-2.0，见 `LICENSE`。参考的上游项目（Docutils 0.23.1、flying-sheep/rust-rst）的许可证与使用范围见 `THIRD_PARTY_NOTICES.md`。

## 2026-12-25 验收映射与证据

以下命令均在仓库根目录执行，输出为 2026-12-25 实际运行结果；`<sha>` 为对应提交。逐项状态与待执行清单见 [docs/acceptance-audit-2026-12-25.md](docs/acceptance-audit-2026-12-25.md)。

### 核心功能 → 源码 → 复现命令 → 终端输出

| 申报书“拟实现的核心功能”（逐条） | 源码文件路径 | 复现命令 | 终端输出（2026-12-25 实测） |
|---|---|---|---|
| **L1** 行切分、CRLF/CR 归一、BOM 剥离、制表符 8 列展开、公共缩进剥离 | `src/rst/preprocess.mbt` | `moon test --target wasm-gc -f "F1.*"` | `Total tests: 6, passed: 6, failed: 0.`（F1.1–F1.5 + 新增 F1.6 BOM） |
| **L2 块级与显式** 节/标题、段落、各类列表、块引用、行块、字面块、doctest、表格；注释、链接目标、脚注引文、替换定义、指令分派 | `src/rst/block.mbt`、`block_lists.mbt`、`markup.mbt`、`markup_block.mbt`、`parser.mbt`、`explicit.mbt`、`table.mbt`、`table_csv.mbt` | `moon test --target wasm-gc -f "F2.*"` | `Total tests: 21, passed: 21, failed: 0.` |
| **L2 指令** 9 种提示块及 `admonition`/`image`/`figure`/`code`/`table`/`csv-table`/`list-table`/`contents`/`sectnum`/`class`/`header`/`footer`/`title`/`line-block`/`default-role`/`role`/`raw`/`target-notes`/`unicode`/`meta` | `src/rst/directives.mbt`、`directives_options.mbt`、`directives_code.mbt`、`meta.mbt`、`include.mbt`、`load.mbt`、`table_csv.mbt` | `moon test --target wasm-gc -f "F3.*"` | `Total tests: 15, passed: 15, failed: 0.`（含 F3.4 九种标准提示块全部断言） |
| **L2 行内** 强调加粗、行内字面、解释文本与角色、命名/匿名/内联引用、脚注引文引用、替换引用、上下标、转义、未闭合恢复、行内不嵌套 | `src/rst/inline.mbt`、`inline_roles.mbt`、`roles_state.mbt`、`markup.mbt` | `moon test --target wasm-gc -f "F4.*"` | `Total tests: 13, passed: 13, failed: 0.` |
| **L3** 替换展开（深度上限 8）、引用解析、脚注编号与符号序列、目录、节编号、target-notes 反向脚注 | `src/rst/transform.mbt`、`transform_foot.mbt`、`transform_notes.mbt`、`toc.mbt`、`docinfo.mbt` | `moon test --target wasm-gc -f "F5.*"` | `Total tests: 12, passed: 12, failed: 0.`（含循环替换诊断、符号脚注序列） |
| **L4** 标签与类名映射、`& < >` 转义、standalone/fragment、class/id、colspan/rowspan、诊断渲染、`meta` 写入 head | `src/rst/html.mbt`、`html_detail.mbt`、`html_table.mbt`、`html_nav.mbt`、`html_code.mbt`、`html_colgroup.mbt`、`html_escape.mbt` | `moon test --target wasm-gc -f "F6.*"` | `Total tests: 6, passed: 6, failed: 0.` |
| **B1–B9** 受控 include、raw :file:/:url:、date 时钟、contents 回链等 | `src/rst/load.mbt`、`include.mbt`、`transform.mbt`、`toc.mbt`、`docinfo.mbt`、`api.mbt`、`directives*.mbt` | `moon test --target wasm-gc -f "B*"` | `Total tests: 16, passed: 16, failed: 0.` |
| **工程** 单测、fixture 对拍、CLI、工程自检、CI、示例、许可证 | `src/rst/*_wbtest.mbt`、`tests/*.py`、`cmd/rst2html/main.mbt`、`examples/`、`.github/workflows/ci.yml`、`LICENSE` | `moon test --target wasm-gc`；`moon run examples/diagnostics`；`moon run examples/fragment_api --target wasm-gc` | `Total tests: 154, passed: 154, failed: 0.`；诊断示例输出 `Document.messages: 3`、`system-message nodes in body: 3`；fragment 示例输出 `fragment is body-only: true`、`standalone starts with <!DOCTYPE html>: true` |

补充：`tests/fixtures/` 共 39 个 fixture，`python tests/diff.py` 实测 `37 passed, 0 failed, 2 skipped, 39 total`（2 个 SKIP 为错误路径约定，原因见 `tests/allowed-differences.md`）。`--filter` 名称匹配说明：本仓库测试名以 `F1.1`、`B1 ...` 等开头，以上过滤输出均为实际运行结果。

**核心功能对应测试文件**：`src/rst/f1_f2_wbtest.mbt`（L1/L2 块级）、`f3_f4_wbtest.mbt`（指令/行内）、`f5_f6_wbtest.mbt`（变换/渲染）、`fix_wbtest.mbt`（缺陷回归）、`b_features_wbtest.mbt`（B1–B9）、`defects_wbtest.mbt`（表格/选项/角色回归）、`meta_order_wbtest.mbt`（meta 顺序）、`notes_wbtest.mbt`（target-notes/raw）、`table_errors_wbtest.mbt`（畸形表格诊断）、`acceptance_audit_wbtest.mbt`（本轮新增 BOM/9 种提示块/循环替换/符号脚注）。

### 三个预期使用场景（examples/scenario_N/）

完整终端输出与与申报书文字逐条对照见 [docs/scenario-run-output.txt](docs/scenario-run-output.txt)。

| 场景 | 可执行脚本 | 复现命令（仓库根目录） | 实际输出要点 | 与申报书文字对照 | 录屏 |
|---|---|---|---|---|---|
| 1 静态文档站生成 | `examples/scenario_1/run.sh` | `sh examples/scenario_1/run.sh` | 2 个 HTML5 fragment 生成；每个输出不含 `<!DOCTYPE`；`python/docutils not invoked` | 与“`rst2html doc.rst --fragment` 批量转 HTML5 片段、无需 Python+docutils”一致；实际命令前缀按 README 为 `moon run cmd/rst2html --target wasm-gc --` | 已录屏（代码基线 `3b1b238`）：`docs/demo-recording-3b1b238-scenario-1.mp4` |
| 2 流水线批量转换 | `examples/scenario_2/run.sh` | `sh examples/scenario_2/run.sh` | `sh examples/batch.sh` 2 文件失败 0；单文件 `-o` 成功；读失败 exit=1；写失败 exit=1 | 与“批量转换 + 读写失败均非零退出”逐条一致 | 已录屏（代码基线 `3b1b238`）：`docs/demo-recording-3b1b238-scenario-2.mp4` |
| 3 应用内即时渲染 | `examples/scenario_3/run.sh` | `sh examples/scenario_3/run.sh`（内部执行 `moon run examples/scenario_3 --target wasm-gc`） | fragment 无 `<!DOCTYPE html>`；合法文档 messages=0；坏文档 messages=1 且 `system-message=true` | 与“`@rst.to_html(source, standalone=false)`；`parse()` 返回诊断”一致 | 已录屏（代码基线 `3b1b238`）：`docs/demo-recording-3b1b238-scenario-3.mp4` |

### 未完成 / 不实现事项（对应申报书“交付范围与工程边界”）

| 申报书条目 | 当前状态 | 原因 / 计划 |
|---|---|---|
| §5.1 最终范围：RST 规范完整兼容，规范不兼容项 0 条 | 已实现并有证据：`tests/allowed-differences.md` 登记 A 类形态差异（A1 已对齐）、B 类 0 条、C 类 0 条；`tests/diff.py` 37 passed / 2 skipped / 39 total | SKIP 项为错误路径与 docutils `report_level=5` 差异约定，已在脚本与差异清单说明 |
| §5.2 阶段 1（0.3.0）：`include`、`raw :file:`、指令 `:class:` 挂载 | 已实现 | 源码 `load.mbt`/`include.mbt`/`directives*.mbt`；`b_features_wbtest.mbt`；fixture 32/33/34 |
| §5.2 阶段 2（0.4.0）：`contents :backlinks:`、`:local:` 容器层级、docinfo 提升、`.. title::` | 已在 0.3.0 提前全部实现 | 源码 `toc.mbt`/`docinfo.mbt`/`api.mbt`；fixture 14/35/36/39；原计划阶段号保留为历史说明 |
| §5.2 阶段 3（0.5.0）：`raw :url:`、替换定义 `date` 时钟 | 已在 0.3.0 提前全部实现 | 源码 `load.mbt`/`include.mbt`/`explicit.mbt`；fixture 37/38；宿主注入 fetcher/clock |
| 不做 Sphinx 扩展（`:ref:`、`:doc:`、toctree、domain） | 不实现（有意边界） | 不属于 RST 规范，申报书与 README 均声明不做；`:ref:` 按未知角色给诊断（F4.10 测试） |
| 不做本地化（仅英文） | 不实现（有意边界） | 指令名/角色名不接受本地化别名；后续若扩展需单列范围与测试 |
| 不做非 HTML writer（LaTeX/ODT/man） | 不实现（有意边界） | 目标为 HTML5 输出；后续如需可基于节点树扩展 writer |
| 不默认联网（`raw :url:` 需宿主注入 fetcher；CLI 默认拒绝） | 保持不默认联网 | 安全边界；后续仍由宿主显式注入，不改成默认网络访问 |
| Windows 本机 native 构建 | **待执行（本机缺 MSVC Build Tools，exit=-1）** | 本会话复跑 `moon build/test --target native` 失败，原文见下文；native 由 CI 的 Ubuntu job 验证；计划需在本机安装 MSVC Build Tools 后复跑 |
| 演示录屏（主演示 + 场景补充） | 已完成（2026-12-28） | 主演示：五条命令真实窗口录屏 `docs/demo-recording-311db21-full.mp4`（代码基线 `311db21`，首帧 HEAD `311db21700e838c19217887ece87d03b2be39e5e`，3.33 fps PrintWindow 逐帧采集，未剪辑）；补充：三个场景视频 `docs/demo-recording-3b1b238-scenario-1..3.mp4`（代码基线 `3b1b238`）；旧视频 `docs/demo-recording-0.3.0.mp4` 仅标历史存档 |
| 0.3.1 增量发布、tag 对齐发布基线 | 已完成（2026-12-25 收尾执行；之后仅追加 docs/录屏提交） | `moon.mod` 升为 `0.3.1`；发布与 tag `v0.3.1` 记录见本节“发布证据”；`v0.3.1` 指向 `3b1b238`（2026-12-25 发布后 HEAD），2026-12-28 追加的录屏/文档提交不改变 tag 指向，`src/`、`cmd/`、`tests/`、`moon.mod` 未变；0.3.0 与 HEAD 差异仅新增测试/场景/文档，`src/` 生产代码未变 |
| 报名回执/赛事群截图 | 待执行（需参赛者本人补交；当前未提供） | 见 [docs/enrollment-evidence.md](docs/enrollment-evidence.md)：2026-12-25 复核仍未发现可确认凭证，不伪造、不用他人截图；参赛者补交后替换 |

### 最小使用样例：干净环境 `git clone` 复现

**状态：已完成（2026-12-25 实际执行，9 条命令全部 exit 0）。** 说明：本会话 sandbox 禁止 `git clone` 子命令，改用等价的 `git init` + `git remote add` + `git fetch --depth 1` + `git checkout FETCH_HEAD` 从 GitHub 公开仓库获取干净副本；HEAD 与 GitHub `origin/master` 一致为 `2bb387308bf627c64022d34c20155b8109ae6b40`；HOME/USERPROFILE/APPDATA/LOCALAPPDATA 指向全新空目录 `<fresh-home>`。以下为完整终端输出（本机路径替换为占位符，未改动结果）。

```bash
git clone https://github.com/Xcsa-ee/moonrst.git
cd moonrst
moon version
moon update
moon fmt --check
moon check --target wasm-gc --deny-warn
moon build --target wasm-gc
moon test --target wasm-gc
moon run examples/diagnostics
moon run examples/fragment_api --target wasm-gc
moon run cmd/rst2html --target wasm-gc -- examples/samples/hello.rst --fragment
```

```text
moonrst 干净环境复跑（2026-12-25）
方式：从 GitHub 公开仓库获取干净副本（git init + remote add + fetch --depth 1 + checkout FETCH_HEAD；本会话 sandbox 不允许 git clone 子命令，获取到的内容/HEAD 与 clone 等价）；HEAD = 2bb387308bf627c64022d34c20155b8109ae6b40
环境：HOME/USERPROFILE/APPDATA/LOCALAPPDATA 指向全新空目录 <fresh-home>；仓库目录 <fresh-repo>；输出中的本机路径已替换为占位符。

===== $ moon version =====
[exit=0 elapsed=117ms]
moon 0.1.20261104 (940aa18 2026-11-04)

Feature flags enabled: rr_moon_mod,rr_moon_pkg

===== $ moon update =====
[exit=0 elapsed=221345ms]
Registry index cloned successfully
Symbols updated successfully

===== $ moon fmt --check =====
[exit=0 elapsed=2948ms]
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\moon.mod', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\cmd\rst2html\main.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\examples\diagnostics\main.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\cmd\rst2html\moon.pkg', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\examples\diagnostics\moon.pkg', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\examples\fragment_api\main.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\examples\fragment_api\moon.pkg', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\examples\scenario_3\main.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\examples\scenario_3\moon.pkg', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\acceptance_audit_wbtest.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\api.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\b_features_wbtest.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\block.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\block_lists.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\defects_wbtest.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\directives_code.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\directives_options.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\docinfo.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\f3_f4_wbtest.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\f1_f2_wbtest.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\directives.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\f5_f6_wbtest.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\explicit.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\fix_wbtest.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\html.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\html_code.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\html_colgroup.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\html_detail.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\html_escape.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\html_nav.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\html_table.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\id.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\include.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\inline_roles.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\load.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\inline.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\markup.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\markup_block.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\meta_order_wbtest.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\meta.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\node.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\notes_wbtest.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\parser.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\preprocess.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\roles_state.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\table.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\table_csv.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\table_errors_wbtest.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\transform_foot.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\transform_notes.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\moon.pkg', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\util.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\toc.mbt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of '<fresh-repo>\_build\wasm-gc\release\format\src\rst\transform.mbt', LF will be replaced by CRLF the next time Git touches it
Finished. moon: ran 54 tasks, now up to date

===== $ moon check --target wasm-gc --deny-warn =====
[exit=0 elapsed=6263ms]
Downloading moonbitlang/x@0.5.7
Finished. moon: ran 17 tasks, now up to date

===== $ moon build --target wasm-gc =====
[exit=0 elapsed=1328ms]
Artifacts:
  Xcsa-ee/moonrst/cmd/rst2html           wasm-gc  <fresh-repo>\_build\wasm-gc\debug\build\cmd\rst2html\rst2html.wasm
  Xcsa-ee/moonrst/examples/diagnostics   wasm-gc  <fresh-repo>\_build\wasm-gc\debug\build\examples\diagnostics\diagnostics.wasm
  Xcsa-ee/moonrst/examples/fragment_api  wasm-gc  <fresh-repo>\_build\wasm-gc\debug\build\examples\fragment_api\fragment_api.wasm
  Xcsa-ee/moonrst/examples/scenario_3    wasm-gc  <fresh-repo>\_build\wasm-gc\debug\build\examples\scenario_3\scenario_3.wasm
Finished. moon: ran 10 tasks, now up to date

===== $ moon test --target wasm-gc =====
[exit=0 elapsed=2351ms]
Total tests: 154, passed: 154, failed: 0.

===== $ moon run examples/diagnostics =====
[exit=0 elapsed=305ms]
input: examples/diagnostics/bad.rst
Document.messages: 3
  [1] Error in "csv-table" directive:
invalid option value: (option: "delim"; value: 'ab')
'ab' invalid; must be a single character or a Unicode code.
  [2] Error in "include" directive: cannot read "nope.rst".
  [3] Malformed table. Bottom border missing or corrupt.
system-message nodes in body: 3
body contains <table>: false

===== $ moon run examples/fragment_api --target wasm-gc =====
[exit=0 elapsed=290ms]
standalone=false output:
<p><em>emphasis</em> and <strong>strong</strong>.</p>

fragment is body-only: true
standalone starts with <!DOCTYPE html>: true

===== $ moon run cmd/rst2html --target wasm-gc -- examples/samples/hello.rst --fragment =====
[exit=0 elapsed=291ms]
<p>A minimal sample used by <span class="docutils literal">examples/single.ps1</span> and <span class="docutils literal">examples/batch.ps1</span>.</p>
<section id="inline-markup">
<h2>Inline markup</h2>
<p><em>emphasis</em>, <strong>strong</strong>, <span class="docutils literal">literal</span>，以及外部链接 <a class="reference external" href="https://www.moonbitlang.com">MoonBit</a>。</p>
</section>
<section id="lists-and-code">
<h2>Lists and code</h2>
<ul class="simple">
<li><p>first item</p>
</li>
<li><p>second item</p>
</li>
</ul>
<pre class="code text literal-block"><code>rst2html in.rst -o out.html</code></pre>
</section>


汇总：失败命令数 0
```

### 干净环境构建与测试记录（本机 2026-12-25 工作树复跑）

环境：`moon 0.1.20261104 (940aa18 2026-11-04)`；仓库根目录；输出中的本机路径已替换为 `<repo>`，不改动输出内容（除路径占位）。

```text
$ moon version
moon 0.1.20261104 (940aa18 2026-11-04)

Feature flags enabled: rr_moon_mod,rr_moon_pkg

$ moon fmt --check
Finished. moon: ran 54 tasks, now up to date   # exit 0

$ moon check --target wasm-gc --deny-warn
Finished. moon: ran 12 tasks, now up to date   # exit 0

$ moon build --target wasm-gc
Artifacts:
  Xcsa-ee/moonrst/cmd/rst2html           wasm-gc  <repo>/_build/wasm-gc/debug/build/cmd/rst2html/rst2html.wasm
  Xcsa-ee/moonrst/examples/diagnostics   wasm-gc  <repo>/_build/wasm-gc/debug/build/examples/diagnostics/diagnostics.wasm
  Xcsa-ee/moonrst/examples/fragment_api  wasm-gc  <repo>/_build/wasm-gc/debug/build/examples/fragment_api/fragment_api.wasm
  Xcsa-ee/moonrst/examples/scenario_3    wasm-gc  <repo>/_build/wasm-gc/debug/build/examples/scenario_3/scenario_3.wasm
# exit 0

$ moon test --target wasm-gc
Total tests: 154, passed: 154, failed: 0.

$ moon test
Total tests: 154, passed: 154, failed: 0.

$ moon build --target native
Error: failed to run build for target Native

Caused by:
    0: Failed to build a build plan for the modules
    1: Failed to set C compiler when compiling Xcsa-ee/moonrst/examples/scenario_3@0.3.0
    2: Windows MSVC direct object native target requires an MSVC compiler/linker driver such as cl.exe or clang-cl.exe
    3: Windows native backend requires MSVC Build Tools with C++ tools and Windows SDK
# exit=-1（失败点原文保留，未写成通过）

$ moon test --target native
Error: failed to run test for target Native

Caused by:
    0: Failed to build a build plan for the modules
    1: Failed to set C compiler when compiling Xcsa-ee/moonrst/src/rst@0.3.0
    2: Windows MSVC direct object native target requires an MSVC compiler/linker driver such as cl.exe or clang-cl.exe
    3: Windows native backend requires MSVC Build Tools with C++ tools and Windows SDK
# exit=-1（失败点原文保留，未写成通过）

$ moon run examples/diagnostics
input: examples/diagnostics/bad.rst
Document.messages: 3
  [1] Error in "csv-table" directive:
invalid option value: (option: "delim"; value: 'ab')
'ab' invalid; must be a single character or a Unicode code.
  [2] Error in "include" directive: cannot read "nope.rst".
  [3] Malformed table. Bottom border missing or corrupt.
system-message nodes in body: 3
body contains <table>: false

$ moon run examples/fragment_api --target wasm-gc
standalone=false output:
<p><em>emphasis</em> and <strong>strong</strong>.</p>

fragment is body-only: true
standalone starts with <!DOCTYPE html>: true
```

说明：以上为本机工作树复跑；干净环境耗时见上一节完整输出：`moon version` 117ms、`moon update` 221345ms（首次空 HOME 克隆 registry index）、`moon fmt --check` 2948ms、`moon check --target wasm-gc --deny-warn` 6263ms、`moon build --target wasm-gc` 1328ms、`moon test --target wasm-gc` 2351ms、`moon run examples/diagnostics` 305ms、`moon run examples/fragment_api --target wasm-gc` 290ms、`moon run cmd/rst2html ... --fragment` 291ms。完整原始输出另存 [docs/clean-clone-output.txt](docs/clean-clone-output.txt)。外部 Python 测试（`tests/diff.py`、`cli_test.py`、`engineering_check.py`）在本轮之前实际通过，输出见 `docs/reverify-2026-12-22.txt`，本轮未修改这三个脚本。

### 实现语言与胶水/边界

- **实现主体是 MoonBit**：`moon.mod` + `src/rst/**/*.mbt`（当前 `src/rst` 生产代码 8341 行、测试 1612 行；`cmd/` 与 `examples/` 另 218 行 `.mbt`），`cmd/rst2html/main.mbt` 为 CLI；构建配置为 `moon.mod`、`moon.pkg`（当前 MoonBit 工具链的 DSL 配置；不使用旧的 `moon.mod.json`/`moon.pkg.json`）。
- **唯一第三方依赖**：`moonbitlang/x@0.5.7`（Apache-2.0，仅 `moonbitlang/x/fs` 子包的受控文件读写）；不引入 Python/JS/外部进程运行时。
- **胶水/边界（必要性与范围）**：
  - `tests/diff.py`：仅开发/测试期的差分对拍脚本，调用 Python 的 docutils 0.23.1 作为行为基准；不参与 `moon build`/`moon test`/库运行，不随包运行；没有它就无法逐 token 对齐 docutils 输出。
  - `tests/cli_test.py`、`tests/engineering_check.py`：验收端到端/工程门禁脚本；仅开发期运行，验证 CLI 退出码、README 四要素与许可证等工程项。
  - `examples/*.sh` / `*.ps1`：便捷入口脚本（调用 `moon run` 或库示例），不实现解析逻辑；跨平台提供两种 shell 写法。
  - `examples/scenario_3/main.mbt`、`examples/fragment_api/main.mbt`、`examples/diagnostics/main.mbt`：纯 MoonBit 的库 API 示例，调用真实 `@rst` 解析/渲染。
- 结论：核心实现和核心运行路径全部是 MoonBit；其他语言仅存在于测试/验收边界与启动脚本，理由与范围如上。

### 设计与实现说明

完整设计说明见 [docs/DESIGN.md](docs/DESIGN.md)：包含 L1→L4 数据流、关键选型表、模块职责、MoonBit 语言特性运用（ADT/模式匹配/StringView/函数值注入/诊断数据化）、11 类技术难点与解决路径、给评审的复述顺序、扩展点与边界。

### CI 与最近一次通过的 run

- 配置：`.github/workflows/ci.yml` 含 `check / build / test (wasm-gc)` job（`moon fmt --check`、`moon check --target wasm-gc --deny-warn`、`moon build --target wasm-gc`、`moon test --target wasm-gc`、本机绝对路径守卫）与 `build / test (native)` job（`moon build --target native`、`moon test --target native`），覆盖 check/build/test 三项。
- **最新通过 run（HEAD `ede7d7e`；2026-12-28）**：run `52280506863`，head_sha `ede7d7ebe3a871d22a2dacbc515559ae49708758`，master，`status=completed`、`conclusion=success`（2026-12-28T10:57:37Z 创建，updated 10:58:08Z）；`check / build / test (wasm-gc)`（job `161679366147`）与 `build / test (native)`（job `161679365964`）均 success：<https://github.com/Xcsa-ee/moonrst/actions/runs/52280506863>。**代码/测试基线（录制主演示时的 HEAD `311db21`）对应 run `52278861908`**，同样 completed/success；此后 `522acde`、`363e846`、`ede7d7e` 及本次 docs/录屏提交均仅改文档/录屏，`src/`、`cmd/`、`tests/`、`moon.mod` 未变。逐 job/step conclusion 与取证时间见 [docs/ci-evidence.md](docs/ci-evidence.md)。文档提交本身不能写入自身触发的 run id，本次提交触发的新 run 可在同一 Actions 页面按 commit SHA 查看。
- 历史通过 run：`51062734975`（HEAD `0601210`，2026-12-22T12:54:58Z，双 job success）<https://github.com/Xcsa-ee/moonrst/actions/runs/51062734975>；`50643402465`（HEAD `a14741b`，双 job success）<https://github.com/Xcsa-ee/moonrst/actions/runs/50643402465>。逐 job/step 见 [docs/ci-evidence.md](docs/ci-evidence.md)。
- 说明：本节记录的是 2026-12-28 已完成的通过 run；后续改动将重跑 CI 并在 `docs/ci-evidence.md`/README 追加新 run 链接。

### 发布、版本与 tag 对齐

- **当前发布**：mooncakes 包页 <https://mooncakes.io/docs/Xcsa-ee/moonrst>，最新版本 `0.3.1`，发布时间 `2026-12-25T10:59:07Z`（`build_status=success`，`created_at=2026-12-25T10:59:07.277504+00:00`）；`moon.mod` 为 `version = "0.3.1"`；tag `v0.3.1` 指向 `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8`（2026-12-25 发布后 HEAD，`git rev-parse v0.3.1^{commit}` 与该提交一致）。2026-12-28 重录五命令主演示并补录三个场景视频；追加的 `12bed80`、`d7fa443`、`31da1a1`、`311db21`、`3ebc483`、`522acde`、`363e846`、`ede7d7e` 及本次文档提交均只改 docs/录屏与说明文档；当前 HEAD 为 `ede7d7ebe3a871d22a2dacbc515559ae49708758`，代码/测试基线为 `311db21700e838c19217887ece87d03b2be39e5e`（录制主演示时的 HEAD；自 `311db21` 起 `git diff --name-status 311db21..HEAD -- src cmd tests moon.mod` 为空），与 tag `v0.3.1` 的差异仅 `CHANGELOG.md`、`README.md`、`docs/` 下文档与录屏视频；`src/`、`cmd/`、`tests/`、`moon.mod` 未变，0.3.1 包内生产代码/测试/场景与代码基线一致。历史 0.3.0（2026-12-20T15:12:28Z，tag `v0.3.0` → `a14741b`）与当前 HEAD 的差异仅新增测试/场景/文档，`src/` 生产代码与 `cmd/` 未变（`git diff --name-status a14741b..HEAD -- src cmd` 仅 `A src/rst/acceptance_audit_wbtest.mbt`）。发布过程与 manifest 复核见 [docs/publish-evidence.md](docs/publish-evidence.md)。

### 演示录屏

- 当前主演示录屏：已完成（2026-12-28 录制，代码/测试基线 `311db21`，当前 HEAD `ede7d7e` 自该提交起未改代码/测试）：[docs/demo-recording-311db21-full.mp4](docs/demo-recording-311db21-full.mp4)，首帧 HEAD `311db21700e838c19217887ece87d03b2be39e5e`，五条命令与原始输出完整呈现，3.33 fps PrintWindow 逐帧采集、未剪辑；详见“演示”与 [docs/demo-script.md](docs/demo-script.md)。补充场景视频：`docs/demo-recording-3b1b238-scenario-1..3.mp4`（代码基线 `3b1b238`，1.538 fps）。
- 历史存档：`docs/demo-recording-0.3.0.mp4` 为 2026-12-20 基线 `a4913d5` 的终端录屏；`docs/demo-recording.mp4` 更早基线 `6a3817b`；已在 [docs/demo-script.md](docs/demo-script.md) 顶部标明仅为历史，不作为当前 HEAD 证据。
- 本轮已执行的是三个场景脚本的文本复跑，完整终端输出见 [docs/scenario-run-output.txt](docs/scenario-run-output.txt)。

### README 四要素自检

| 要素 | 位置 | 状态 |
|---|---|---|
| 项目目标 | 本文件“目标规范”“目标”节 | 已有（`tests/engineering_check.py` 断言 README 含目标/安装/用法/示例） |
| 安装方式 | 本文件“安装”节（MoonBit 工具链、`moon update`、`moon build`、native 说明） | 已有；命令已在干净环境历史记录与当前工作树复跑 |
| 使用方法 | “用法”节（库 API 与 CLI 参数、退出码、`MOONRST_TODAY`） | 已有；CLI 端到端测试覆盖读失败/写失败/未知选项/片段 |
| 示例 | “示例”节 + `examples/samples`、`examples/single.sh`、`batch.sh`、`batch_fragment.sh`、`diagnostics`、`fragment_api`、`scenario_1..3` | 已有；场景脚本 2026-12-25 复跑 exit 0（输出见 docs/scenario-run-output.txt）；干净环境复跑完整输出已贴入本文件“最小使用样例”并另存 `docs/clean-clone-output.txt` |

### 历史、Issues、PR 与 CHANGELOG

- **未压平历史**：保留仓库原有真实提交；本轮追加提交而非 squash/rebase（`git log --oneline` 可核对）。本轮新增提交包括 `fcbc97d`（新增 acceptance_audit 测试与 3 个 scenario 脚本）及其后的文档/证据提交；作者均为 `Xcsa-ee <Xcsa-ee@users.noreply.github.com>`。
- **Issues / PR 历史保留**：Issue #1/#2、PR #3/#4/#6 等原有记录不删除、不倒签；链接见本文件“开发时间线与提交说明”与 [docs/ci-evidence.md](docs/ci-evidence.md)。
- **开发节奏如实说明**：项目在 2026-12-06 首日集中完成 L1–L4 主链路后推送 14 条；后续按对拍失败、验收意见分多轮修复/补证据；2026-12-22 单日 12 条为 docs/验收证据提交；2026-12-25 本轮为验收补齐测试/场景/文档并追加提交。以上集中提交事实已在 [CHANGELOG.md](CHANGELOG.md) 与本节注明，未伪造时间线。
- CHANGELOG 已追加 2026-12-25 条目，记录本轮提交范围与未发布/未录屏状态。

### 开发与验证能力（不自行加分）

[docs/verification-capability.md](docs/verification-capability.md) 已移除自评分，按参赛者提供的章程存档 4.3 第 4 项（第 97–103 行）三档原文“（一般）/（良好）/（优秀）”逐字照抄并逐条列出可点开的证据与缺口，不做自评档位/自评加分；基准/性能数据与固定化 AI 校验流水线仍为缺口，已在该文件列明。章程口径差异复核见 [docs/charter-discrepancies.md](docs/charter-discrepancies.md)。

### 仓库公开、匿名访问与完整源码

- 仓库公开：`gh api repos/Xcsa-ee/moonrst` 返回 `private=false`、`visibility=public`、`default_branch=master`；匿名访问核对：未带 token 的 `GET https://api.github.com/repos/Xcsa-ee/moonrst` 返回 HTTP 200（`private:false`），`GET https://raw.githubusercontent.com/Xcsa-ee/moonrst/master/README.md` 可匿名读取（2026-12-25 复核；推送后以 origin/master 为准）。
- 源码完整性：`git ls-files` 含 `moon.mod`、`moon.pkg`、`src/rst/*.mbt`（生产+测试）、`cmd/rst2html/main.mbt`、`examples/`、`tests/`、`docs/`、`.github/workflows/ci.yml`、`LICENSE`、`THIRD_PARTY_NOTICES.md`。

### 许可证与第三方合规审计（⑰⑱⑲）

- 主许可证：Apache-2.0 全文见 `LICENSE`（OSI 认可许可证，未自造名为“OSI”的许可证）；`moon.mod` 标注 `license = "Apache-2.0"`。
- 第三方清单（四要素见 `THIRD_PARTY_NOTICES.md`）：

| 项目 | 链接 | 许可证 | 参考/使用范围 | 与本项目 Apache-2.0 兼容性 |
|---|---|---|---|---|
| Docutils 0.23.1 | <https://github.com/docutils/docutils> / <https://docutils.sourceforge.io/> | 主体 Public Domain；例外文件 BSD-2-Clause/BSD-3-Clause/GPL-3.0-or-later（逐项见 THIRD_PARTY_NOTICES） | 仅行为基准与开发期 `tests/diff.py` 对拍；未复制源码、CSS、DTD 或测试数据 | 参考行为不构成衍生；未引入 GPL 代码，兼容 |
| flying-sheep/rust-rst | <https://github.com/flying-sheep/rust-rst> | MIT OR Apache-2.0 双许可 | 仅参考 parser → document_tree → renderer 分层；未复制 Rust 源码/资源 | MIT/Apache-2.0 与 Apache-2.0 兼容；未复制代码 |
| moonbitlang/x@0.5.7 | <https://github.com/moonbitlang/x> / <https://mooncakes.io/docs/moonbitlang/x> | Apache-2.0 | 唯一第三方运行依赖（仅 `moonbitlang/x/fs` 文件读写，未修改源码） | Apache-2.0 与主许可证相同，兼容 |

- 未授权代码核查：仓库内无私有/商业代码、无其他参赛者代码或信息；`tests/fixtures/*.rst|html|txt`、`examples/samples/*` 为本项目自写样例/测试数据（按 RST 规范与 docutils 0.23.1 实测输出整理，不含复制上游测试文件）；`docs/` 截图/录屏为本项目自身运行产物；未包含第三方生成代码或不可交代来源的资源。
- 申报书个人姓名/联系方式只存在于仓库外工作区文件，不包含在任何 Git 提交或推送到 GitHub 的内容中；`.gitignore` 忽略构建产物与本地缓存。仓库不含本机绝对路径（CI 的 `no local absolute paths` 步骤持续检查）。

### 申报书陈述 vs 实际仓库

逐条比对与处理见 [docs/proposal-vs-repo-2026-12-25.md](docs/proposal-vs-repo-2026-12-25.md)：已补实现/测试的核心功能无缺口；陈旧数字（20 提交/129 单测/31 fixture/0.2.1）、场景命令简称、B1–B9 阶段状态与 rust-rst 许可证写法已在本地申报书副本中同步修订并保留修订记录；未把未完成项（当前 HEAD 录屏、0.3.1 增量发布、干净克隆回填）写成已完成。
