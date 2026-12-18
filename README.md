# moonrst — 纯 MoonBit 的 reStructuredText 解析器 + HTML5 渲染器

[更新日志](CHANGELOG.md) · [完整验证输出](docs/verify-output.txt) · [演示](#演示) · [发布证据](docs/publish-evidence.md) · [开发时间线](#开发时间线与提交说明) · [诊断样例](examples/diagnostics/) · [章程口径差异](docs/charter-discrepancies.md)

按本项目自定的 F1–F7 功能编号实现：F1 行预处理、F2 块级结构、F3 显式标记与指令、F4 行内标记、F5 变换、F6 API 与 CLI、F7 对拍与工程门禁。输入 RST 文本，输出 HTML5。
不依赖 Python，不调用 docutils，全部逻辑用 MoonBit 编写。F 编号只用于测试文件、提交信息与差异清单定位，不依赖仓库外文档。

## 目标规范

**目标规范：reStructuredText Markup Specification，以 docutils 0.23.1 的解析与 HTML5 输出行为为实现基准。**

后续所有行为判断以 docutils 0.23.1 的实测输出为准，不以「直觉更合理」为准。与基准的输出差异只允许两类，且必须登记在 `tests/allowed-differences.md`：结构等价、锚点形态不同的纯输出差异，以及有明确计划与理由的阶段性未完成项；规范不兼容项不允许保留。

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
  block.mbt / block_lists.mbt         L2 块级状态机（列表类拆分）
  markup.mbt / markup_block.mbt       L2 行级标记识别（行块/doctest 拆分）
  explicit.mbt / directives.mbt       L2 显式标记与指令
  directives_options.mbt             指令选项白名单与工具
  meta.mbt                           `meta` 指令（head 元数据）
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

`examples/` 下有以下示例（Windows PowerShell 与 Unix sh 各一套；库 API 最小样例为 MoonBit 包）：

- 单文件转换：`pwsh examples/single.ps1` / `sh examples/single.sh`
- 目录批量转换（完整 HTML）：`pwsh examples/batch.ps1` / `sh examples/batch.sh`
- HTML5 片段批量转换（`--fragment`）：`pwsh examples/batch_fragment.ps1` / `sh examples/batch_fragment.sh`
- 诊断样例：`moon run examples/diagnostics`，读取 `examples/diagnostics/bad.rst`（含非法 `:delim:`、`.. include::`、截断网格表），打印 `Document.messages` 与渲染结果中的 system-message 节点数。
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

诊断样例 `moon run examples/diagnostics` 的实际输出：

```text
input: examples/diagnostics/bad.rst
Document.messages: 3
  [1] Error in "csv-table" directive:
invalid option value: (option: "delim"; value: 'ab')
'ab' invalid; must be a single character or a Unicode code.
  [2] Error in "include" directive: include is not implemented in this release; it is the only missing standard directive (see tests/allowed-differences.md B1).
  [3] Malformed table. Bottom border missing or corrupt.
system-message nodes in body: 3
body contains <table>: false
```

`Document.messages` 是 `Array[String]`，渲染时同一批诊断会落到 `<div class="system-message">` 节点；样例证明 `parse()` 返回的 `Document` 确实携带诊断，而不是只返回文档树。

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
- `tests/fixtures/*.rst`：31 个对拍用例，覆盖节、列表、定义/字段/选项列表、行内（含"行内标记不可嵌套"的边界）、块与指令、表格、提示块与图片、目录与编号、间接目标、多行替换、副标题、新指令（line-block/default-role/role）、contents 深度/局部目录/anonymous 引用、csv-table 的 `delim/quote/escape`、`number-lines/widths/figwidth` 选项、表格的 `align/width/header-rows/stub-columns`、`sectnum :start:`、`meta` 指令。其中 `15-date`、`19-roles-unknown` 是错误路径，按 `tests/diff.py` 的 `SKIP` 表跳过（原因写在脚本里）；`13-header-footer`、`14-title`、`16-subtitle` 含文档级内容，走 standalone 对拍（fragment 下这些内容不渲染，会被误判为通过）；`30-meta` 额外对拍 `<head>` 内的 meta 标签。
- 对拍脚本通过环境变量 `MOON_CLI` 指定 CLI 前缀，例如
  `$env:MOON_CLI="moon run cmd/rst2html --target wasm-gc --"`。

### 验证命令与实测输出

代码基线 `6a3817b`（0.2.2，共 22 条提交），文档基线 `926bc4f`（2026-12-13），当前 HEAD `b31eeeb`（2026-12-18，共 40 条提交；最新 CI run `50322811881` 双 job success）。**全新目录/无 ~/.moon 缓存复跑**在 HEAD `f77630c`（39 条）上执行（`f77630c..b31eeeb` 仅 `README.md`/`docs/`/`CHANGELOG.md` 文档改动，代码与测试不变）：本地克隆到 `<fresh-repo>`，USERPROFILE/HOME/APPDATA/LOCALAPPDATA 指向新建空目录 `<fresh-home>`，依赖由 `moon update` 重新解析。**14 条命令（README 安装步骤 + 12 条验证命令）的完整原始输出、退出码与耗时**见 [docs/verify-output.txt](docs/verify-output.txt)，取证时间 2026-12-18 22:52:43 +08:00。全部 exit 0：`moon version` 0.1s、`moon update` 561.0s（首次克隆 registry）、`moon fmt --check` 2.3s、`moon check --target wasm-gc --deny-warn` 8.3s、`moon build --target wasm-gc` 1.0s、`moon test --target wasm-gc` 1.9s、`moon test` 0.4s、`python tests/diff.py` 10.4s、`python tests/cli_test.py` 2.1s、`python tests/engineering_check.py` 0.1s、`sh examples/single.sh` 0.5s、`sh examples/batch.sh` 1.2s、`sh examples/batch_fragment.sh` 1.2s、`moon run examples/fragment_api --target wasm-gc` 0.2s；无失败点。

| # | 命令 | 退出码 | 耗时 |
|---|---|---|---|
| 1 | `moon version` | 0 | 0.1s |
| 2 | `moon update` | 0 | 561.0s |
| 3 | `moon fmt --check` | 0 | 2.3s |
| 4 | `moon check --target wasm-gc --deny-warn` | 0 | 8.3s |
| 5 | `moon build --target wasm-gc` | 0 | 1.0s |
| 6 | `moon test --target wasm-gc` | 0 | 1.9s |
| 7 | `moon test` | 0 | 0.4s |
| 8 | `python tests/diff.py` | 0 | 10.4s |
| 9 | `python tests/cli_test.py` | 0 | 2.1s |
| 10 | `python tests/engineering_check.py` | 0 | 0.1s |
| 11 | `sh examples/single.sh` | 0 | 0.5s |
| 12 | `sh examples/batch.sh` | 0 | 1.2s |
| 13 | `sh examples/batch_fragment.sh` | 0 | 1.2s |
| 14 | `moon run examples/fragment_api --target wasm-gc` | 0 | 0.2s |

第 6、7 条均为 `Total tests: 135, passed: 135, failed: 0.`；`moon.mod` 的 `preferred_target = "wasm-gc"`，因此 `moon test` 走 wasm-gc，native 目标由 CI 的 native job 单独执行。第 2 条 `moon update` 耗时 561.0s 是全新缓存首次克隆 registry 所致，exit 0；全部 14 条命令无失败点。

全新目录/无缓存复跑核心原始输出（完整 14 条见 `docs/verify-output.txt`）：

```text
$ moon check --target wasm-gc --deny-warn
Downloading moonbitlang/x@0.5.7
Finished. moon: ran 14 tasks, now up to date
# exit 0（首次无缓存，重新下载依赖）

$ moon test --target wasm-gc
Total tests: 135, passed: 135, failed: 0.
# exit 0

$ moon test
Total tests: 135, passed: 135, failed: 0.
# exit 0

$ python tests/diff.py
29 passed, 0 failed, 2 skipped, 31 total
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

$ moon run examples/fragment_api --target wasm-gc
standalone=false output:
<p><em>emphasis</em> and <strong>strong</strong>.</p>

fragment is body-only: true
standalone starts with <!DOCTYPE html>: true
# exit 0
```

### CI、仓库公开性与基线口径

仓库为 public（GitHub API 返回 `"private": false`，默认分支 `master`）。基线与 run 分开记录（2026-12-18 复核时当前 HEAD `b31eeeb`）：

- **代码基线** `6a3817b`（0.2.2，`git rev-list --count 6a3817b` = 22 条；0.2.2 发布提交 `3e01b40` 为 21 条）：run `48989562632`，`head_sha=6a3817b0816c421efd48a3864d251c818d313338`，`check / build / test (wasm-gc)` 与 `build / test (native)` 均 success：<https://github.com/Xcsa-ee/moonrst/actions/runs/48989562632>。
- **文档基线** `926bc4f`（2026-12-13 文档提交，共 4 条：`e5f316b`、`784c863`、`ee2d24f`、`926bc4f`）：run `49074216434` 两个 job success；其中 `784c863` 的 run `49074003779` 在 `no local absolute paths` 步骤失败（由 `e5f316b` 引入的本机绝对路径引起，`moon check/build/test` 仍 success），`ee2d24f` 修复后 run `49074113800` success。
- **PR #4 合并 HEAD** `266f7d5`（30 条）：run `50054704985` 两个 job success：<https://github.com/Xcsa-ee/moonrst/actions/runs/50054704985>。
- **PR #6 合并 HEAD** `bc181b5`（33 条）：run `50060658296`，`head_sha=bc181b5786323766a286532d4e8fd34fe8af5afe`，两个 job 均 success：<https://github.com/Xcsa-ee/moonrst/actions/runs/50060658296>；PR #6 自身的 PR run `50060652606` 与分支 push run `50060634399` 也 success，Issue #5 已关闭。
- **上一验证 HEAD** `a26abc4`（35 条）：run `50066548376`，`head_sha=a26abc48422e2b2cdf8f87a46fef9e752e76b530`，两个 job 均 success：<https://github.com/Xcsa-ee/moonrst/actions/runs/50066548376>；`7538e0a` 的 run `50065456897` 也 success；`2c4b41b`（36 条）run `50069461530` 也 success。
- **当前 HEAD** `b31eeeb`（2026-12-18，`git rev-list --count HEAD` = 40 条；本轮验收收尾提交 `f81b2f4`、`d7e838d`、`f77630c`、`b31eeeb`）：run `50322811881`，`head_sha=b31eeebfc28cc12f8930ee7ecfaca9de1df0e4cc`，`status=completed`、`conclusion=success`，`check / build / test (wasm-gc)` 与 `build / test (native)` 均 success：<https://github.com/Xcsa-ee/moonrst/actions/runs/50322811881>。
- 复核时间 2026-12-17 通过 GitHub REST API 与 `git` 本地命令取得以上 run/commit 数据；逐 job/step 原文见 [docs/ci-evidence.md](docs/ci-evidence.md)。


## 开发时间线与提交说明

开发时间线（`git log --date=short`，+0800 本地日期）：2026-12-06 00:23 至 2026-12-18，当前 HEAD `b31eeeb` 共 40 条提交。本地日期分布：12-06 14 条、12-07 3 条、12-08 3 条、12-12 2 条、12-13 4 条、12-14 3 条、12-17 7 条、12-18 4 条；按 GitHub/UTC 日期换算，首两条 00:23/00:27（+0800）落在 2026-12-05T16:xxZ，因此 UTC 分布为 12-05 2 条、12-06 12 条、12-07 3 条、12-08 3 条、12-12 2 条、12-13 4 条、12-14 3 条、12-17 7 条、12-18 4 条。没有倒签日期，也没有改写历史。GitHub API 显示仓库创建于 2026-12-05T16:22:38Z；实际提交高度集中在 2026-12-06（本地 14 条 / UTC 12 条），并非从首日起持续公开迭代。后续维护按真实日期提交，并保留工单/PR 记录，不补造历史记录。

**为什么集中在 12-06**：项目在本地从零实现，首日完成 L1–L4 主链路、指令与测试骨架后一次性推送，因此 00:23–23:51 之间有 14 条提交；随后按对拍失败和验收意见逐条修复，12-07、12-08、12-12 各有少量提交。该分布是实际开发与推送方式，未通过改写时间或拆分空提交平滑时间线；每条提交都对应可复现的代码差异与测试变化。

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
| `6a3817b` | 12-12 | 验收证据：CHANGELOG、验证输出、CI 记录、诊断样例、演示 |

其余 5 条为纯格式化（`1f32568`）、申报书增删（`7635c47`、`674f5e8`、`864b4a3`）与一次 merge（`a74679e`）。按此口径，`6a3817b` 的 22 条中 17 条为功能与工程实质变更；`6a3817b` 之后另有 18 条文档/示例/CI 记录提交（`e5f316b`、`784c863`、`ee2d24f`、`926bc4f`、`0e8f7dc`、`7aea8d3`、`43b0749`、`266f7d5`、`79a0960`、`3ea9dc5`、`bc181b5`、`7538e0a`、`a26abc4`、`2c4b41b`、`f81b2f4`、`d7e838d`、`f77630c`、`b31eeeb`），当前 HEAD 共 40 条，代码/测试仍与代码基线 `6a3817b` 相同。

**真实处理记录**（GitHub API 实测均在 2026-12-12T15:07Z 创建，早于验收/合并，未倒签）：

| 记录 | 标题 | 状态（API 时间） | 链接 |
|---|---|---|---|
| Issue #1 | 验收 P0：版本、测试数、README 引用与 CHANGELOG | closed；created `2026-12-12T15:07:28Z`，closed `2026-12-12T15:08:22Z` | <https://github.com/Xcsa-ee/moonrst/issues/1> |
| Issue #2 | 验收 P1/P2：CI 证据、演示材料、诊断样例与验证输出 | closed；created `2026-12-12T15:07:35Z`，closed `2026-12-12T15:08:22Z` | <https://github.com/Xcsa-ee/moonrst/issues/2> |
| PR #3 | docs: 补齐验收证据（CHANGELOG、验证输出、CI 记录、诊断样例与演示） | merged（squash，合并提交 `6a3817b`）；created `2026-12-12T15:07:45Z`，merged `2026-12-12T15:08:21Z` | <https://github.com/Xcsa-ee/moonrst/pull/3> |

Issue #1/#2 与 PR #3 均创建于 2026-12-12 15:07 UTC（北京时间 23:07），早于合并/验收；它们不是为 12-06 历史提交补造的。后续变更继续使用工单/PR 记录，并保留真实日期。

## 发布证据

- 包页面：<https://mooncakes.io/docs/Xcsa-ee/moonrst>，页面显示 `0.2.2 (latest)` 与 `moon add Xcsa-ee/moonrst@0.2.2`。
- 清单 API：`version=0.2.2`、`latest_version=0.2.2`、`build_status=success`、`created_at=2026-12-12T14:31:45.716855+00:00`。
- 干净空模块 `moon add Xcsa-ee/moonrst@0.2.2` + `moon build` 的原始输出、页面截图与取证时间见 [docs/publish-evidence.md](docs/publish-evidence.md)。
- 注意：mooncakes 0.2.2 页面展示的是发布时（2026-12-12）的 README 快照，其中仍有 `rst-功能清单-实现方式-依据.md` 的旧引用；该引用已在本仓库 HEAD 删除并改为直接描述 F1–F7。本次未发布新版本，因此包页 README 与仓库 HEAD 仍不一致，**仅 README 快照滞后**；0.2.2 包内源码与发布源码不受影响。若需包页文本与仓库一致，需发布新版本（如 0.2.3）。

## 演示

- 真实窗口录屏（3 分 48 秒，1 fps 采样，无声，历史基线 `6a3817b`）：[docs/demo-recording.mp4](docs/demo-recording.mp4)。**为什么是 1 fps**：采集脚本用 Windows GDI `PrintWindow` 每秒抓取 1 帧窗口像素（mp4 `stts` 记录 228 帧 × 1 秒，合计 228 秒），再由 ffmpeg 编码成 mp4；不是剪辑，也不是从更高帧率抽帧。录制对象是仓库根目录的独立终端窗口，像素来自实际窗口渲染，未剪辑、未拼接、未用截图合成；第一帧为 `git rev-parse HEAD` 输出 `6a3817b0816c421efd48a3864d251c818d313338`，随后依次执行 `moon test`、`sh examples/single.sh`、`sh examples/batch.sh`、`moon run examples/diagnostics`、`python tests/diff.py`，保留各自退出码与原始输出。**证据范围仅为上述终端命令段**：录屏未包含浏览器打开 `examples/output/hello.html` 与 CI run 页面两段；这两段正式以下方静态截图为准（录屏本身不覆盖），不能据此录屏声称已覆盖。
- 旧版 4 分 10 秒视频保留为 [docs/demo-synthetic-not-recording.mp4](docs/demo-synthetic-not-recording.mp4)：文件名已显式标注 synthetic / not recording。它是按命令输出与页面截图**合成**的无声演示，**不是桌面录制**，只保留为历史，不作为“关键场景得到验证”的证据。
- 浏览器渲染截图：[docs/demo-browser-hello.jpg](docs/demo-browser-hello.jpg)，为 `examples/output/hello.html` 的渲染结果（第 7 行，2026-12-17）。
- 官网赛事必读栏目截图（2026-12-17）：[docs/demo-official-must-read.jpg](docs/demo-official-must-read.jpg) 与 [docs/demo-official-must-read-2.jpg](docs/demo-official-must-read-2.jpg)，为官网 OSC2026“参赛必读/重要信息清单”栏目的上、下两段（含“基础激励为 150 元启动支持 + 350 元完成支持”）；官网口径与本地章程第六章差异见 [docs/charter-discrepancies.md](docs/charter-discrepancies.md)。
- GitHub Actions run 页面截图（2026-12-17）：[docs/demo-ci-run.jpg](docs/demo-ci-run.jpg)，对应 run [50069461530](https://github.com/Xcsa-ee/moonrst/actions/runs/50069461530)（HEAD `2c4b41b`）；页面显示 `Success`，两个 job 均 completed successfully。该截图不属于终端录屏范围。
- 录屏覆盖顺序、未录段落与复现步骤：[docs/demo-script.md](docs/demo-script.md)。

## 支持范围

已实现（F1.x–F6.x）：

| 层 | 内容 |
|---|---|
| L1 | 行切分、尾随空白、制表符 8 列展开、`\r\n`/`\r` 归一、BOM、公共缩进剥离、空行归一 |
| L2 块级 | 节与标题（含上下装饰线、层级冲突检测）、段落、项目符号/枚举/定义/字段/选项列表、块引用、行块、字面块、引用式字面块、doctest、过渡线、网格表、简单表 |
| L2 显式 | 注释/空注释、超链接目标（含续行 URI）、脚注与引文、替换定义、指令分派与整体回退 |
| 指令 | 9 种提示块 + `admonition`、`image`、`figure`、`code`/`code-block`、`parsed-literal`、`math`、`rubric`、`topic`、`sidebar`、`epigraph`/`pull-quote`/`highlights`、`container`、`compound`、`contents`、`sectnum`、`table`、`csv-table`、`list-table`、`replace`、`target-notes`、`raw`（html 格式）、`class`、`header`、`footer`、`title`、`line-block`、`default-role`、`role`、`date`（仅报上下文错误，见下）、`meta`（standalone 写入 `<head>`，fragment 丢弃） |
| L2 行内 | 强调/加粗、行内字面、解释文本与两种角色词序、命名/匿名/内联引用、脚注与引文引用、替换引用、上下标、缩写、行内数学/代码/原文、转义、未闭合恢复；**行内标记不可嵌套**（内层按字面文本处理，对拍 fixture 31） |
| L3 | 替换展开（深度上限 8）、引用解析（命名 / 匿名 FIFO / 内联）、脚注编号与符号序列、目录生成、节编号、`target-notes` 反向脚注（只对"被引用过且有 URI"的目标生成，插在指令位置） |
| L4 | 元素→标签映射、`& < >` 转义（属性另加引号）、standalone/fragment、class/id、表格 `thead/tbody` + `colspan/rowspan`、诊断渲染 |

## 已知不支持项、当前不做与阶段性未完成

差异分级与逐条计划见 `tests/allowed-differences.md`：A 类为纯输出形态差异（15 条），B 类为阶段性未完成（9 条），C 类为规范不兼容项（现有已登记清单 0 条）。

**当前状态（0.2.2）**：B 类 9 项未完成，因此当前**不是“完整兼容”**；`0.3.0` 的“完整兼容、规范不兼容项 0 条”是完成阶段 1 后的目标节点，不是当前达成状态。

### 当前不做（不属于 RST 规范）

- **不做 Sphinx 扩展**：`:ref:`、`:doc:`、toctree、domain 等均不在范围（F4.10 约定第一版不做 `ref`）。
- **不做本地化**：仅英文；指令名/角色名不接受本地化别名。
- **不做非 HTML writer**：LaTeX/ODT/man 等不实现。

### B 类 9 项未完成（逐条对应 `tests/allowed-differences.md` B1–B9）

| 编号 | 项目 | 当前状态 | 计划阶段 |
|---|---|---|---|
| B1 | `include` 指令（唯一缺失的标准指令） | 专用诊断分支产出 `system_message` + 原文；不读取文件 | 阶段 1（0.3.0）受控只读：限定根目录、拒绝 `..` 与绝对路径、限制大小/递归深度 |
| B2 | `contents :backlinks:` 真实回链 | 只校验 top/entry/none；无 `toc-entry-N` id 与 `toc-backref` | 阶段 2（0.4.0） |
| B3 | `raw :file:` | 拒绝并产出 `system_message` | 阶段 1（0.3.0）复用 B1 路径守卫 |
| B4 | `raw :url:` | 拒绝并产出 `system_message` | 阶段 3（0.5.0）scheme 白名单与超时/大小限制 |
| B5 | 替换定义里的 `date` | 产出诊断、替换为空文本；不回显格式串 | 阶段 3（0.5.0）宿主注入可选时钟 |
| B6 | `contents :local:` 容器层级 | 在 blockquote/compound 内层级推断退回 0 | 阶段 2（0.4.0）渲染期传入父链/容器栈 |
| B7 | 指令 `:class:` 等选项挂载 | 白名单接受但部分未消费（topic/sidebar/epigraph/compound/parsed-literal/rubric/math/header/footer/line-block/target-notes/raw/table 系/code；`:figclass:`/`:subtitle:`） | 阶段 1（0.3.0）逐元素挂载并补 fixture |
| B8 | 文首字段列表提升为 `docinfo` | 统一渲染为 `field-list`，未提升 | 阶段 2（0.4.0） |
| B9 | `.. title::` 的 HTML 呈现 | 无节标题时填入 `<title>`；与 docutils 的 `document['title']` 语义未完全对齐 | 阶段 2（0.4.0） |

### 行为边界（已实现，形态差异见 A 类）

- **`raw` 指令只支持 `html` 格式**：`html` 格式原样直出；其它格式（latex/rst/man 等）在 HTML 输出中丢弃，与 docutils 的 writer 匹配规则一致。`:raw:` 行内角色仍按转义文本输出。
- **`class` 只合并到段落与列表标签**：段落、项目符号列表能落到 `<p class>` / `<ul class>`；其它元素退化为 `<div class>` 包裹（A13）。
- **`title` 的优先级**：`.. title::` 只在没有可提升的节标题时生效（与 docutils 的"节标题优先"一致）。
- **`target-notes` 只处理外部目标**：仅把"被引用过且有 URI"的命名目标转成脚注；内部目标（无 URI）不转，与 docutils 一致。同一目标被多次登记时只生成一条。
- **MathML 不输出**：数学内容保留原始 TeX 文本（A3）。
- **目录/脚注锚点细节**：不输出 `toc-entry-N` id 与 `toc-backref` 回链（A1/B2）。
- **角色表是解析器级全局状态**：`.. role::` 与 `.. default-role::` 的生效范围是整个文档（docutils 的 roles 表同样是进程级注册，差异只在于它按文档顺序注册、影响后续文本；本项目在 `parse()` 入口重置，不做跨文档保留）。
- **`meta` 指令已实现**：`.. meta::` 的 `:key: value`（含 `:attr=value:` 与续行）收集为 `<head>` 的 meta 标签，standalone 输出、fragment 丢弃（fixture 30 与 docutils 逐字对拍）。`unicode`、`role` / `default-role` 也已实现。

## 参考实现范围

本实现以 **docutils**（Python，事实标准，本机 0.23.1 用于差分对拍）为第一基准，
以 **flying-sheep/rust-rst**（Rust，MIT OR Apache-2.0 双许可，document_tree / parser / renderer 三段分层）为第二基准。

参考范围严格限定为：状态机分层思路、元素/节点集合、HTML 标签与类名约定、转义规则。
**未复制任何源代码**：所有 MoonBit 代码为按规范与实测输出重写；未移植 Sphinx 扩展、未移植本地化资源、
未移植 `raw`/`include` 的文件系统语义。Docutils 主体为公有领域，例外文件为 BSD-2-Clause /
BSD-3-Clause / GPL-3.0-or-later（逐项见 `THIRD_PARTY_NOTICES.md`）；rust-rst 为 MIT 与 Apache-2.0 双许可（各 crate `Cargo.toml` 标注 `MIT OR Apache-2.0`）。
本项目只对齐行为与输出结构，不引入其代码。

## 许可证

Apache-2.0，见 `LICENSE`。参考的上游项目（Docutils 0.23.1、flying-sheep/rust-rst）的许可证与使用范围见 `THIRD_PARTY_NOTICES.md`。