# 开发与验证能力证据（按《MoonBit 黑客松大赛章程》4.3 第 4 项）

> **2026-12-31 当前口径**（唯一当前口径见 [status-2026-12-31.md](status-2026-12-31.md)）：`moon test --target wasm-gc` 为 **185/185**（`src/rst/*_wbtest.mbt` 177 条 + `cmd/rst2html/cli_wbtest.mbt` 8 条）；`tests/diff.py` 为 **47 passed, 0 failed, 2 skipped, 49 total**；覆盖率 `4079/4855`（约 84.0%）；mooncakes 最新发布 `0.3.3`（`build_status=success`，`checksum=0b913dfc…a9e812`）；CI 三个 job（`wasm-gc` / `native` / `docutils`），master run `52946809992`（head `b2e805d`）与 tag `v0.3.3` run `52925806662`（head `389bd60`）全部 success。
>
> **历史快照提示**：下文 2026-12-22 / 2026-12-28 记录中的 150/154 单测、39 fixture、0.3.0/0.3.1、双 job、run `52280506863`/`50643402465` 等均为当时数字，保留供追溯；以 README / CHANGELOG / `docs/status-2026-12-31.md` 为准。第 1 节已按“不做自评加分”重写。

整理时间：2026-12-22（Asia/Shanghai，历史快照）。当时验收基线：HEAD `a14741b`（第 50 条提交）、`moon test` 150/150、`tests/diff.py` 37 passed / 0 failed / 2 skipped / 39 total、mooncakes `Xcsa-ee/moonrst` 0.3.0（`created_at=2026-12-20T15:12:28Z`、`build_status=success`）、CI run `50643402465` 双 job success；2026-12-22 文档整改后复跑结果见第 3 节与 `docs/reverify-2026-12-22.txt`。

## 1. 章程 4.3 第 4 项原文（逐字照抄）与证据（不做自评加分）

**来源**：参赛者提供的本地存档《MoonBit 黑客松大赛章程 .md》第 4.3 节“季度优秀社区项目评选准则（8，9，10）”第 4 项“开发与验证能力（25分）”，原文位于该存档第 97–103 行。逐字照抄如下（三档全部保留原文用词）：

> 4. 开发与验证能力（25分）：
>
> （一般）开发过程随意，主要依赖未经校验的 AI 结果
>
> （良好）代码规范，合理使用 MoonBit 工具链、测试和调试手段，能够验证核心结果并沉淀部分回归检查
>
> （优秀）形成稳定、可重复的任务拆解和验证闭环，综合使用 Harness、回归、基准、自动化及 AI 校验，并能展示其实际发现和防止错误的效果

以下只列原文与可点开的证据/缺口，**不做自评档位、不按档位申请加分**，由评审对照原文判断：

| 原文档位 | 原文（逐字） | 仓库对应证据（可点开核对） | 证据缺口（如实列出） |
|---|---|---|---|
| 一般 | （一般）开发过程随意，主要依赖未经校验的 AI 结果 | `moon fmt --check`、`moon check --target wasm-gc --deny-warn`、`moon test --target wasm-gc`（185/185）、CI `.github/workflows/ci.yml`（三 job：`wasm-gc` / `native` / `docutils`；master 最新通过 run `52946809992`，head `b2e805d`；tag `v0.3.3` run `52925806662`，head `389bd60`）；`docs/verification-capability.md` 第 2 节缺陷“发现—修复—防回归”表；`docs/acceptance-audit-2026-12-25.md` 与 `tests/*.py` 的实际命令输出 | 是否存在“未经校验的 AI 结果”属评审判断；仓库不自行下结论 |
| 良好 | （良好）代码规范，合理使用 MoonBit 工具链、测试和调试手段，能够验证核心结果并沉淀部分回归检查 | `moon fmt --check`、`moon check --target wasm-gc --deny-warn`（CI 与本地均 exit 0）；185 条 MoonBit 单测（`src/rst/*_wbtest.mbt` 177 条 + `cmd/rst2html/cli_wbtest.mbt` 8 条）+ 49 fixture 对拍（`tests/diff.py`：47 passed / 0 failed / 2 skipped / 49 total）；CLI 端到端（`tests/cli_test.py`）；工程自检（`tests/engineering_check.py`）；缺陷表见本文第 2 节；2026-12-31 本地实跑记录见 `docs/verify-2026-12-31.txt` | 无（以上均有对应文件/命令与输出） |
| 优秀 | （优秀）形成稳定、可重复的任务拆解和验证闭环，综合使用 Harness、回归、基准、自动化及 AI 校验，并能展示其实际发现和防止错误的效果 | 有回归测试、CI 自动门禁（`.github/workflows/ci.yml` 的 wasm-gc/native/docutils 三 job）、缺陷回归案例（第 2 节）、逐项验收证据台账（`docs/acceptance-audit-2026-12-25.md`）；AI 校验实际发现/阻断的不实陈述记录见第 3 节 | **基准/性能数据未采集**（未新增 `tests/bench.py` 或性能门槛）；**AI 校验未形成每次变更固定自动化流水线**（目前是人工/会话复核记录）；**Harness 尚未工程化为可重复运行的固定脚本** |

> 本节不做自评档位、不做自评加分；此前材料中的自评表述均已由本表取代。

## 2. 缺陷“发现—修复—防回归”案例表

下表只列已有测试与真实提交可核对的事实；发现记录引自缺陷测试注释、对拍记录与提交信息，不补写未记录的发现过程。

| 案例 | 问题/缺陷（发现记录） | 修复提交 | 防回归检查（当前仓库） |
|---|---|---|---|
| 1 | `csv-table` 的 `:delim:`/`:quote:`/`:escape:` 未生效或静默退化（`defects_wbtest.mbt` 缺陷1 注释；多字符 `:delim:` 需给诊断且不出表） | `70cdbba`（2026-12-06，分隔选项生效、指令选项落地、README 更正 unicode 状态）；`3e01b40`（2026-12-12，补负向诊断且不出表） | `src/rst/defects_wbtest.mbt` 缺陷1 组（切分、引号不切、quote、escape、header 同 delim、非法多字符诊断且不出表）；`tests/fixtures/26-csv-delim.rst` |
| 2 | `code :number-lines:`、`table/list-table :widths:`（colgroup）、`figure :figwidth:` 未输出（`defects_wbtest.mbt` 缺陷2 注释） | `70cdbba`（2026-12-06） | `src/rst/defects_wbtest.mbt` 缺陷2 组（行号、起始行号、colgroup 百分比、figwidth）；`tests/fixtures/27-directive-options.rst` |
| 3 | README 曾把 `unicode` 指令状态写错（缺陷3 注释；实测替换定义 + 码位转义可用） | `70cdbba`（2026-12-06） | `src/rst/defects_wbtest.mbt` “缺陷3 unicode 替换定义可用” |
| 4 | 表格 `align/width/header-rows/stub-columns`、`contents` 深度/局部目录/class、`sectnum :start:`、`:name:` 未生效或 id 不统一（P1/P2/P3 注释） | `8de5045`（2026-12-07，表格/目录/节编号选项落地，`:name:` 统一实现） | `src/rst/defects_wbtest.mbt` P1/P2/P3 组；`tests/fixtures/28-table-options.rst`、`29-contents-sectnum.rst` |
| 5 | 畸形网格表/简单表与非法 csv 选项静默退化（表格负向诊断） | `3e01b40`（2026-12-12，0.2.2） | `src/rst/table_errors_wbtest.mbt`（缺底边框/右边框错位/合法表不误报）；`src/rst/defects_wbtest.mbt` 缺陷1 非法 delim 诊断且不出表 |
| 6 | 行内标记被嵌套解析（规范 C 类第 16 条；应内层按字面文本） | `3f97f86`（2026-12-08，0.2.0） | `src/rst/defects_wbtest.mbt` “inline 不嵌套，内层为字面文本”；`tests/fixtures/31-inline-nesting.rst`；`tests/allowed-differences.md` C 类原第 16 条已闭环 |
| 7 | `meta` 块在输出中的顺序与 docutils 不一致 | `c868be6`（2026-12-08，0.2.1） | `src/rst/meta_order_wbtest.mbt` 2 条（块间逆序/块内正序、正文后保持源码序）；`tests/fixtures/30-meta.rst` |
| 8 | 早期验收问题批次：间接目标、多行 replace、副标题、`.. title::` 产生 h1、class/header/footer、替换定义 date 回显格式串、`contents` id/auto-toc、前置目标阻断标题提升 | `a22d150`、`c87683b`、`9668171`、`928c978`（2026-12-06）；`3f97f86`（`.. title::`/meta，2026-12-08） | `src/rst/fix_wbtest.mbt` 对应用例；`tests/fixtures/14-title.rst`、`16-subtitle.rst`、`17-indirect-target.rst`、`18-replace-multiline.rst`、`25-title-after-target.rst` |
| 9 | `include` 落入未知指令 / B1–B9 阶段性缺口（后由专用诊断显式化并实现） | `3e01b40`（显式化缺口，2026-12-12）；`ac367b9`（B1–B9 实现，2026-12-19）；`50fcccc`（fixture 与单测，2026-12-19） | `src/rst/b_features_wbtest.mbt` 15 条；`tests/fixtures/32-include*` 至 `39-contents-local-container.rst`；`src/rst/table_errors_wbtest.mbt` include 缺失诊断 |

## 3. AI 校验环节记录（2026-12-22 验收复核，历史快照）

> 本节为 2026-12-22 历史记录（150 单测 / 39 fixture 等为当时数字）；2026-12-31 当前实跑见 `docs/verify-2026-12-31.txt`，口径见 `docs/status-2026-12-31.md`。

以下为本轮验收复核实际执行并由 AI 助手汇总的检查；未执行的命令不写成已执行：

- **Git 基线核对**：`git rev-list --count a4913d5` = 47、`git rev-list --count a14741b` = 50；`git log --format=%h %ad %s a4913d5..a14741b` 3 条；`git diff --name-status a4913d5..a14741b` 仅 `CHANGELOG.md`、`README.md`、`docs/demo-browser-hello-0.3.0.png`、`docs/demo-ci-run-0.3.0.png`、`docs/demo-recording-0.3.0.mp4`、`docs/demo-script.md`、`docs/publish-evidence.md`，不改 `src/`、`cmd/`、`tests/`。
- **本地工具链复核（仓库根目录）**：`moon test --target wasm-gc` → `Total tests: 150, passed: 150, failed: 0.`（exit 0）；`moon fmt --check` → exit 0；`moon check --target wasm-gc --deny-warn` → exit 0。
- **GitHub REST API（`gh api`）复核**：仓库 `private: false`、默认分支 `master`；最新 run `51062734975`（head_sha `0601210d1562afaef47f916d4c88cc52694a2b38`、run_number 45、completed/success）job `check / build / test (wasm-gc)` id `157662962301` steps 1–10 与 20/21 全部 success（含独立 step 6 `moon fmt --check`），job `build / test (native)` id `157662961543` steps 1–6 与 12/13 全部 success（含 step 6 `moon test (native)`）；run `50643402465`（head_sha `a14741ba9523880dfdf8811c6ba0d93db6e9fa25`、run_number 44、completed/success），job `check / build / test (wasm-gc)` id `156268477850` steps 1–10 与 20/21 全部 success，job `build / test (native)` id `156268477547` steps 1–6 与 12/13 全部 success；run `50638421509`（a4913d5，run_number 42）与 `50639634797`（6ed879b，run_number 43）均为 completed/success。
- **Mooncakes 复核**：`https://mooncakes.io/api/v0/manifest/Xcsa-ee/moonrst` 返回 `latest_version=0.3.0`、`build_status=success`、`created_at=2026-12-20T15:12:28.242706+00:00`；`resource.json` 的 `readme_content` 与仓库 README 比对结果及差异范围见 `docs/publish-evidence.md` 与 `docs/charter-discrepancies.md` §4；`moonbitlang/x@0.5.7` 的 `meta_info.license = "Apache-2.0"` 与上游 `moon.mod` 的 `license = "Apache-2.0"` 双源核对，见 `THIRD_PARTY_NOTICES.md` §3。
- **报名凭证项**：早期材料曾将报名回执/赛事群截图列为待补材料；按 2026-12-28 验收指南，审核通过的选手验收前无需再提交任何表格或凭证，该项已关闭，见 `docs/enrollment-evidence.md`。
- **2026-12-22 复跑（文档整改后确认）**：在仓库根目录实际执行 `moon test --target wasm-gc`、`moon test` 均为 `Total tests: 150, passed: 150, failed: 0.`（exit 0）；`moon fmt --check` exit 0；`moon check --target wasm-gc --deny-warn` exit 0；`python -X utf8 tests/diff.py` → `37 passed, 0 failed, 2 skipped, 39 total`（exit 0）；`python -X utf8 tests/cli_test.py` → `CLI 检查全部通过`（exit 0）；`python -X utf8 tests/engineering_check.py` → `工程项自检全部通过`（exit 0）。完整原始输出与退出码见 `docs/reverify-2026-12-22.txt`（Windows 控制台以 `-X utf8` 执行同一批 Python 脚本）。
- **2026-12-22 当轮全新空 HOME + 匿名 clone 复跑（克隆 HEAD `0601210`）**：GitHub 公开仓库 clone 到 `<fresh-repo>`，HOME/USERPROFILE/APPDATA/LOCALAPPDATA 指向空目录 `<fresh-home>`；README 15 条命令全部 exit 0（`moon test --target wasm-gc` 与 `moon test` 150/150、`tests/diff.py` 37 passed / 0 failed / 2 skipped / 39 total、CLI/工程自检与 5 个示例通过）；`moon tree` 显示依赖解析为 `moonbitlang/x@0.5.7`。本机 `moon test --target native` exit=-1（缺 MSVC Build Tools，原始错误见 `docs/verify-output.txt`），native 以 CI run `51062734975`（HEAD `0601210`，双 job success，含 step 6 `moon test (native)` success）为准，不写成已通过。原始输出见 `docs/verify-output.txt` 2026-12-22 新章节。
- **本轮 AI 校验的实际发现与防止错误**：发现并阻止了 4 类不实陈述/口径矛盾——（1）报名与赛事群凭证缺失却要求改为“已提供”；（2）当前 HEAD `a14741b` 的 CI 记录缺失且运行列表漏记 `50638421509`；（3）CHANGELOG 与 `docs/charter-discrepancies.md` §4 仍写“0.3.0 尚未发布”且发布内容放在“未发布”标题下；（4）README/`docs/demo-script.md` 把录屏基线 `a4913d5` 写成当前 HEAD。另核对出 mooncakes README 快照差异仅限文档段落，未宣称不存在的 0.3.1 发布。
- **差距**：没有自动化 AI 校验流水线/固定脚本，也没有基准/性能数据；因此开发与验证能力自评保持“良好”，不自评“优秀”。
