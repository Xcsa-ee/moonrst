# 更新日志

v0.3.0 指向 a14741b，为 0.3.0 发布基线；分节依据 mooncakes 上的发布版本、提交信息中的版本声明，以及 `0.1.0` 包内实测功能边界（`0.1.0` 的 `table_csv.mbt` 尚无 `:delim:` 支持，即不含 70cdbba）。条目逐条转写自 `git log`，未补写未发生的变更。

## 0.3.3 — 2026-12-31（已发布）

- **修复**：嵌套枚举列表缺少 `simple` 类。`html_detail.mbt` 的 `render_list_open/close` 原先把 `in_simple` 同时用于 `<ol>` 与 `<ul>` 且退出时无条件重置，导致 fixture `41-nested-lists` 的内层 `<ol class="loweralpha simple">` 丢类、同层第二个 `<ul>` 误带 `simple`。现按 docutils 的两套写法分开：`<ol>`/`<dl>` 只要自身 compactable 就恒输出 `simple`（`visit_enumerated_list`），只有 `<ul>` 使用 `compact_simple` 压制并把父级状态压栈 / 退栈恢复（`visit_bullet_list`、`depart_bullet_list`）。`tests/diff.py` 由 `43 passed / 1 failed` 变为 `44 passed, 0 failed, 2 skipped, 46 total`。新增单测 5 条（`list_simple_wbtest.mbt`，`list_simple` / `item_is_simple` 判定 + 渲染回归）与 2 条列表续行边界单测（`block_lists_wbtest.mbt`）。
- **表格**：网格表分隔线判定抽为 `table.mbt::is_grid_separator`，支持跨行/跨列单元格的局部边框（形如 `|      +------+------+`）与列边界处的 `+`/`|`，`grid_table_error` 只校验列边界字符；新增 fixture `40-table-spans`（行/列合并对拍）。
- **诊断**：`Inline::Problematic` 携带完整诊断文本（`inline_roles.mbt`、`html_detail.mbt`），`problematic` span 与 `Document.messages` 使用同一措辞；新增 fixture `46-inline-error`，`43`–`46` 统一走 `ERROR_FIXTURES` 的「诊断文本 + 恢复内容」断言。
- **CLI**：`cmd/rst2html/main.mbt` 的参数解析与执行流程移入 `cmd/rst2html/cli.mbt`（`CliIo` 可注入读写与时钟），新增 `cli_wbtest.mbt` 覆盖参数错误、读写失败与片段/完整文档分支；`main` 只负责注入进程 IO。
- **工程自检**：`tests/engineering_check.py` 由文本存在性检查升级为实跑示例——在系统临时目录执行 `single.sh`、`batch.sh`、`batch_fragment.sh`、`scenario_1..3/run.sh`、`moon run examples/diagnostics`、`moon run examples/fragment_api`，断言退出码、产物文件、关键 HTML 片段、诊断计数与脚本报告行；并交叉校验 `tests/diff.py` 的 `SKIP`/`PROJECT_ONLY`/`ERROR_FIXTURES` 分类表与 fixture 文件一致、`ALLOWED_STRIP` 只保留 A3 两条数学转换规则、版本号与 CHANGELOG/README 同步。
- **CI**：`wasm-gc` job 新增 `moon version --all | tee moon-version.txt` 并作为 artifact 上传（`actions/upload-artifact@v4`），同时显式断言 `moonc >= 1.0.0-rc3`（主/次/补丁语义比较，兼容 `1.0.0` 正式版与更高 `rcN`）。
- **文档**：新增 `docs/feature-audit.md`，把申报书「拟实现的核心功能」逐条映射到源码符号 / 测试名 / README 小节，并登记与申报书 0.2.1 快照的数字差异（申报书文件本身未改动）；README 补齐 `unicode` 替换定义内码位转义与 `date` 宿主时钟说明，更新工具链断言、版本、测试数、fixture 数、对拍结果、覆盖率与 CI badge。
- **体积清理**：移除四个历史大录屏（`demo-recording-0.3.0.mp4`、`demo-recording-311db21-full.mp4`、`demo-recording.mp4`、`demo-synthetic-not-recording.mp4`，合计 4,307,518 字节 / 约 4.1 MiB），保留三个场景补充录屏（合计 207,023 字节）；`docs/demo-script.md` 记录取回命令，`README` 同步说明。
- **数字**：单元测试 155 → 184 条；对拍 fixture 39 → 46 个；`tests/diff.py` 为 `44 passed, 0 failed, 2 skipped, 46 total`；`moon coverage report -f summary` 为 `4079/4855`（约 84.0%，`src/rst` 库代码 3610/4302 约 83.9%）。
- **发布**：`2026-12-31T18:14:30+08:00` 发布到 mooncakes，manifest `build_status=success`、`latest_version=0.3.3`、`checksum=0b913dfc2af6edf008383f84fe7fc812a63556690640e713656e16e5b4a9e812`；包 `_build/publish/Xcsa-ee-moonrst-0.3.3.zip` 为 940,560 字节，SHA-256 与 manifest `checksum` 一致，解包后与 `git archive HEAD` 逐文件比对 155/155 相同（换行归一化；zip 省略 `.github/`、`.gitignore`、`.moonbit-version`）。annotated tag `v0.3.3` 指向 `389bd60`（发布前的版本提交），其后的 3 个提交相对 tag 只改 4 份文档与 `tests/engineering_check.py`（新增本机绝对路径扫描），发布所用 HEAD 为 `41e123d`。首次上传曾被注册表以 `403 User mismatch` 拒绝（本机会话账号与模块所有者不一致，账号名已脱敏），切换为 `Xcsa-ee` 后成功；完整记录见 `docs/publish-evidence.md`。

## 2026-12-31 验收收尾（仅文档与验证脚本，版本保持 0.3.3）

- 新增 `docs/status-2026-12-31.md`（唯一当前口径：0.3.3、184 单测、46 fixture、三 job CI、最新 run、mooncakes manifest、覆盖率与日期）、`docs/verify-2026-12-31.txt`（本地实跑输出、HEAD、时间与 exit code）与 `docs/acceptance-snapshot-2026-12-31.md`（最终验收快照审计）。
- README 补充 `python -m pip install docutils==0.23.1` 与 Python 版本说明，确认 0.3.3 / 184 / 46 / 三 job 数字，并说明 `v0.3.3` tag 与当前 HEAD 仅差文档和 `tests/engineering_check.py`，生产代码一致；版本保持 0.3.3，不发布 0.3.4、不移动 tag。
- 更新 `docs/feature-audit.md`：184/46/0.3.3 基线、申报书 §4 → 源码 → 测试/fixture/CI → 状态（已确认/存疑/待验证）矩阵，以及“§5.1 完整兼容声明目前仅由 46 fixture 支撑”的边界说明；工作区旧版申报书（0.2.1 快照）未修改。
- 处理过期文档口径：`docs/DESIGN.md` 同步 46/184/三 job；`tests/allowed-differences.md` §C 由 39 改为 46；`docs/ci-evidence.md`、`docs/verify-output.txt`、`docs/verification-capability.md`、`docs/proposal-acceptance-baseline.md`、`docs/proposal-vs-repo-2026-12-25.md`、`docs/acceptance-audit-2026-12-25.md`、`docs/acceptance-rectification-2026-12-22.md`、`docs/charter-discrepancies.md`、`docs/proposal-revision-diff.md`、`docs/demo-script.md`、`docs/publish-evidence.md` 增加历史快照提示或同步当前口径；`docs/proposal-acceptance-baseline.md` 明确为仓库内脱敏对齐存档、不是提交版申报书；`docs/proposal-vs-repo-2026-12-25.md` 更正“申报书已同步”与工作区实际旧版不符之处。
- `tests/engineering_check.py` 增加版本号、单测数静态计数、fixture 数与当前口径文档（README/status/feature-audit/allowed-differences/DESIGN）一致性检查，以及当前文档中的历史过期数字（154/150/39/双 job）扫描；不改变 `src/`、`cmd/`、`moon.mod` 与 fixtures。
- 脱敏：移除 `CHANGELOG.md` 与 `docs/publish-evidence.md` 中的非项目账号名/备份路径字样。

## 2026-12-31 验收收尾（二：补齐回归覆盖，版本保持 0.3.3）

- 新增 3 个 docutils 对拍 fixture：`47-unicode-subst`（`unicode` 替换定义 `0xA9`/`0x263A`）、`48-unclosed-inline`（未闭合行内标记恢复）、`49-pull-quote-highlights`（`pull-quote` 与 `highlights` 指令）；`tests/diff.py` 由 `44 passed, 0 failed, 2 skipped, 46 total` 变为 **`47 passed, 0 failed, 2 skipped, 49 total`**。
- 新增单测 `F3.5 pull-quote 与 highlights 指令`（`src/rst/f3_f4_wbtest.mbt`），单测总数 184 → **185**；`docs/feature-audit.md` §9 矩阵中 `unicode`、未闭合行内恢复、`pull-quote`/`highlights` 由“存疑/待验证”关闭为“已确认”，§5.1 全规范声明超出 fixture 覆盖范围的边界说明保留。
- README/status/DESIGN/allowed-differences/verification-capability/engineering_check 数字同步为 185 单测、49 fixture、47/0/2/49；`tests/engineering_check.py` 静态计数与一致性检查更新为 185/49。
- 仅新增测试与 fixture，不改变 `src/` 非测试生产代码、`cmd/`、`moon.mod` 与运行时语义；版本保持 0.3.3，不发布 0.3.4、不移动 tag `v0.3.3`；README 说明当前 HEAD 相对 tag 额外包含新增 fixture 47–49 与 `f3_f4_wbtest.mbt` 单测，非测试生产源码一致。

## 0.3.2 — 2026-12-30（已发布）

- 修复 Linux/Unix 绝对路径下 `include` / `raw :file:` 路径守卫丢失前导 `/` 的问题：`load.mbt` 的 `normalize_dir` 与 `resolve_guarded` 保留绝对根目录前缀，并新增回归测试 `B1 路径守卫保留 Unix 风格绝对根目录`（单元测试 154 → 155 条）。
- 包含 2026-12-28 验收前清理：公开 API 收敛为 `parse` / `parse_with` / `render_document` / `to_html` / `to_html_with` / `parse_iso_date` / `DateTime` 与文档树类型；重写 README 并移除过期验收材料；新增 `.moonbit-version`（`1.0.0-rc3+59b6157b9`）固定 CI 工具链；新增 docutils CI job（`tests/cli_test.py`、`tests/engineering_check.py`、`tests/diff.py`）；兼容性表述限定为 39 个 fixture 覆盖范围。

## 2026-12-28 验收前清理（不改变功能行为）

- 重写 README 为常规项目文档（目标、功能范围、安装、用法、示例、测试、结构、边界、许可证），移除过程性验收材料与过期待办；补充 `moon add Xcsa-ee/moonrst@0.3.1` 依赖安装方式。
- 收敛 `src/rst` 公开 API：内部辅助函数与内部类型改为私有，`pkg.generated.mbti` 仅保留 `parse` / `parse_with` / `render_document` / `to_html` / `to_html_with` / `parse_iso_date` / `DateTime` 与文档树类型；移除未使用的 `FootDef.body`、`ContentsSpec.local_only` 与 `plain_inline`。
- 新增 `.moonbit-version`（`1.0.0-rc3+59b6157b9`），CI 三个 job 固定该工具链（满足 moonc ≥ 1.0.0-rc3）；新增 docutils job 运行 `tests/cli_test.py`、`tests/engineering_check.py`、`tests/diff.py`。
- 将“完整兼容 / 规范不兼容项 0 条”改为“在现有 39 个 fixture 覆盖范围内对拍”，未覆盖构造不做逐项兼容承诺；同步更新 `tests/allowed-differences.md` 与 `docs/DESIGN.md`。
- `docs/enrollment-evidence.md` 标记为已关闭：按 2026-12-28 验收指南，审核通过选手验收前无需再提交表格或凭证；相关“待执行 / 阻断项”表述已从 README 与验收清单移除。

## 0.3.0 发布后文档与验收证据（2026-12-20）

- `a4913d5` `docs: record 4dfa599 final CI run in evidence and README` — 记录 `4dfa599` 的 run `50618849541`（双 job success）。
- `6ed879b` `docs: record 4dfa599 final CI run and current-HEAD demo evidence (video, browser, CI screenshot)` — 2026-12-20 22:48 +08:00 按演示基线 `a4913d5` 重录 `docs/demo-recording-0.3.0.mp4`（991×518，70 帧），重拍 `docs/demo-browser-hello-0.3.0.png`、`docs/demo-ci-run-0.3.0.png`（run `50638421509`），更新 `docs/demo-script.md` 与 README「演示与证据范围」。
- `e4880f7` `docs: 0.3.0 published to mooncakes (latest 0.3.0, build success); clean consumer verified` — 记录 0.3.0 发布成功与全新工程验证，见 `docs/publish-evidence.md`。
- `a14741b` `docs: finalize 0.3.0 publish and demo evidence; drop stray trace.json` — 最终化发布/演示证据并删除临时 `trace.json`。
- 0.3.0 已于 2026-12-20T15:12:28Z 发布到 mooncakes（`latest_version=0.3.0`、`build_status=success`）；`moon publish` CLI 在打包与解包检查通过后上传失败（`send failed because receiver is gone`），改用同一认证 token 与同一 `_build/publish/Xcsa-ee-moonrst-0.3.0.zip` 通过 `https://mooncakes.io/api/v0/publish` 的 multipart 接口完成（返回 `200 {"status":"ok"}`），见 `docs/publish-evidence.md`。

## 验收整改与复跑证据（2026-12-22，仅文档/证据，版本保持 0.3.0）

- 按验收意见补充 `docs/acceptance-rectification-2026-12-22.md`、`docs/verification-capability.md`、`docs/reverify-2026-12-22.txt`；验收基线 `a14741b` 之后的提交仅改文档/证据，不改 `src/`、`cmd/`、`tests/`、`moon.mod`。
- 2026-12-22 复跑：`moon test --target wasm-gc` 与 `moon test` 150/150，`moon fmt --check`、`moon check --target wasm-gc --deny-warn` 通过，`python -X utf8 tests/diff.py` 为 37 passed / 0 failed / 2 skipped / 39 total，CLI 与工程自检全部通过；原始输出见 `docs/reverify-2026-12-22.txt`。
- 未发布新版本：mooncakes 最新仍为 0.3.0；不发布 0.3.1（README 快照差异范围已登记于 `docs/publish-evidence.md` 与 `docs/charter-discrepancies.md` §4）。\n- 2026-12-22 当轮全新空 HOME + 匿名 clone（HEAD `0601210`）按 README 15 条命令复跑全部 exit 0，完整输出/退出码/耗时追加到 `docs/verify-output.txt` 新章节；本机 `moon test --target native` 因缺 MSVC Build Tools 失败（exit=-1，未写成通过），native 以 CI run `51062734975` 的 step 6 `moon test (native)` success 为准；`moon tree` 解析依赖为 `moonbitlang/x@0.5.7`。
- 2026-12-22 全新空 HOME 中 `moon new consumer` + `moon add Xcsa-ee/moonrst@0.3.0` 成功（均 exit 0），补齐 `docs/publish-evidence.md` 待补项 1；未发布 0.3.1。

## v0.3.0 — 2026-12-20（已发布；代码/测试基线 2026-12-19）

发布状态：**已发布**（mooncakes 2026-12-20T15:12:28Z，`latest_version=0.3.0`、`build_status=success`）；`moon publish` CLI 在打包与解包检查通过后上传失败（`send failed because receiver is gone`），改用同一认证 token 与同一发布 zip 通过 `https://mooncakes.io/api/v0/publish` 的 multipart 接口上传完成（返回 `200 {"status":"ok"}`）；详见 `docs/publish-evidence.md`。

- `ac367b9` `feat: implement staged B1-B9 items (guarded loading, date clock, docinfo, backlinks, classes)`
  - B1：新增受控 `include`（根目录限定、拒绝绝对路径与 `..`、上限 200000 字符、递归深度上限 8；支持 literal/code/行切片/marker 切片），源码 `src/rst/load.mbt`、`src/rst/include.mbt`。
  - B3/B4：`raw :file:` 复用路径守卫；`raw :url:` 仅允许 http/https 并交由宿主注入的可选 `url_fetcher`（大小上限 200000 字符），未注入时输出受控诊断，不静默联网。
  - B5：替换定义内 `date` 支持宿主注入时钟（`parse_with` / `to_html_with` 增加 `clock` 参数），未注入时保留诊断并替换为空文本；`DateTime`/strftime 子集随 `load.mbt` 提供；CLI 增加 `MOONRST_TODAY` 可复现钩子。
  - B2/B6：`contents` 的 `toc-entry-N` id 与 `:backlinks: top|entry|none` 回链落地；目录替换递归进入容器并沿真实父链计算 `:local:` 直接子节。
  - B7：指令 `:class:`（topic/sidebar/compound/parsed-literal/rubric/math/line-block/target-notes/raw/table/csv-table/list-table/code）、`figure :figclass:`、`sidebar :subtitle:` 挂载到元素/节点；订正 docutils 0.23.1 中引用/header/footer 指令无 `:class:` 选项。
  - B8：文首字段列表提升为 `<dl class="docinfo">`，规范字段（Author/Version 等）输出专用标签与 class；新增 `src/rst/docinfo.mbt`。
  - B9：`.. title::` 写入 `<title>` 且优先于提升的节标题（按 docutils 0.23.1 实测对齐）；`meta_title` 随 `Document` 暴露。
  - 更新既有单测对 title/docinfo/include 新语义的期望；`moon test --target wasm-gc` 通过（150 条）。
- `50fcccc` `test: add B1-B9 differential fixtures and unit coverage`
  - 新增 `tests/fixtures/32-include*`、`33-raw-file*`、`34-class-options.rst`、`35-contents-backlinks.rst`、`36-docinfo.rst`、`37-date-subst.rst`、`38-raw-url.rst`、`39-contents-local-container.rst` 与 `src/rst/b_features_wbtest.mbt`。
  - `tests/diff.py` 支持 docinfo 拼回 body、include/raw-file 的 `source_path`、固定时钟对拍 date；新增 2 条 project-only 用例（38/39）；当前 39 fixture：37 passed、2 skipped（15-date、19-roles-unknown 原因保留在脚本/差异清单）。
  - `moon test --target wasm-gc`：150 条全部通过；`tests/allowed-differences.md` 同步：B 类 0 条未完成，A1 已对齐保留编号。

## v0.2.2 — 2026-12-12

发布：2026-12-12T14:31:45Z（mooncakes，`build_status=success`）

- 3e01b40 `fix: 补齐第三方声明与表格负向诊断；include 缺口显式化；安装步骤改用 moon update（0.2.2）`
  - 新增 `THIRD_PARTY_NOTICES.md`，登记 Docutils 0.23.1 与 flying-sheep/rust-rst 的许可证与使用范围；README 许可证段指向该文件。
  - `csv-table` 的 `:delim:`/`:quote:`/`:escape:` 非单字符取值、网格表与简单表结构不完整时产出 `system_message`，不再静默退化为畸形表格。
  - `include` 不再落入「未知指令」分支，改用专用诊断明确其为唯一缺失的标准指令。
  - README 安装步骤由 `moon install` 改为 `moon update`（无参 `moon install` 在当前工具链返回 2）。
  - 新增 `src/rst/table_errors_wbtest.mbt`；单元测试由 129 增至 135。

## v0.2.1 — 2026-12-08

- c868be6 `fix: meta 块顺序对齐 docutils；A5/A11 归入 B 类；版本升 0.2.1`
  - 修正 `meta` 指令块在输出中的顺序；差异清单 A5、A11 改归阶段性未完成（B 类）；`moon.mod` 升至 0.2.1。
- 9013942 `docs: 按最终范围/阶段性未完成重排差异清单与 README`
  - 差异清单与 README 按「最终范围之外 / 阶段性未完成 / 行为边界」重排，B 类补齐计划节点。

## v0.2.0 — 2026-12-08

- 3f97f86 `feat: 实现 meta 指令并按规范禁止行内标记嵌套（0.2.0）`
  - `.. meta::` 收集 `:key: value`（含 `:attr=value:` 与续行）写入 standalone 的 `<head>`，fragment 丢弃；行内标记不再嵌套解析，内层按字面文本处理。
- e5f8759 `docs: register stub-columns overflow and local-contents nesting as known differences`
  - 将 `stub-columns` 溢出与 `contents :local:` 容器内层级登记为已知差异。
- 533b3ab `docs: 注明 contents :backlinks: 仅做取值校验（回链属允许差异 1/2）`
  - 明确 `:backlinks:` 当前只校验取值，不输出真实回链。
- 8de5045 `feat: 表格/目录/节编号选项落地，:name: 统一实现`
  - 表格 `align/width/header-rows/stub-columns`、`contents` 深度与局部目录、`sectnum :start:` 选项生效；`:name:` 统一为元素 id。
- 70cdbba `fix: csv-table 分隔选项生效、四个指令选项落地、README 更正 unicode 状态`
  - `csv-table` 的 `:delim:`/`:quote:`/`:escape:` 生效；补齐四个指令选项；README 更正 `unicode` 指令状态。

## v0.1.0 — 2026-12-06

初始发布。以下为 0.2.0 之前的仓库提交（含申报书增删等仓库整理，不影响包内容）。

- a74679e `merge: align with remote proposal removal` — 合并远端申报书移除后的历史。
- 864b4a3 `docs: remove proposal from published repository` — 从已发布仓库移除申报书。
- 674f5e8 `docs: remove proposal from repository` — 从仓库移除申报书。
- 7635c47 `docs: add project proposal and correct preferred target in README` — 加入项目申报书，更正 README 的 preferred target。
- 9d073bb `ci: exclude .mooncakes from local-path guard` — 本地绝对路径检查排除 `.mooncakes`。
- 1f32568 `style: moon fmt on moon.mod` — 仅格式化 `moon.mod`。
- 197f0f7 `ci: preferred_target=wasm-gc, add native job, guard against local absolute paths` — CI 固定 wasm-gc、新增 native job、增加本机绝对路径守卫。
- 928c978 `fix(P2-5/P2-6): 复核角色口径、修 contents id 与 auto-toc、修前置目标阻断标题提升` — 复核角色注册口径；修正 `contents` 的 id 与自动目录；修正前置目标阻断标题提升。
- 9668171 `feat(P1-4): 补 line-block / default-role / role 三个指令` — 新增 `line-block`、`default-role`、`role`。
- c87683b `fix(P1-3): 替换定义里的 date 明确不支持，不再回显格式串` — 替换定义中的 `date` 产出诊断，不再回显格式串。
- a22d150 `fix(P0-1): standalone fixture 对拍改为比真实文档级内容` — standalone 对拍改为比较真实文档级内容。
- beb8be4 `ci: pin wasm-gc target, add moon update before resolving deps` — CI 固定 wasm-gc 目标，解析依赖前执行 `moon update`。
- 0a241a9 `moonrst: reStructuredText parser and HTML5 renderer in MoonBit` — 初始实现：L1 预处理、L2 块级/显式/行内解析、L3 变换、L4 HTML 渲染、CLI 与对拍脚本。

## 验收与证据文档记录（2026-12-12 至 2026-12-20，历史保留）

- 验收证据补齐：新增本文件、README「验证命令与实测输出」「演示」章节、`examples/diagnostics/` 可运行诊断样例；版本与测试数口径统一为 0.2.2 / 135。
- 2026-12-17 验收收尾（一）：清理 README 示例命令与 `docs/enrollment-evidence.md` 中的本机路径表述；在 `docs/charter-discrepancies.md` 明确登记 mooncakes 0.2.2 包页 README 快照滞后（仍引用已删除的 `rst-功能清单-实现方式-依据.md`），仓库保持 0.2.2、未发布 0.2.3；报名与赛事群凭证维持“未提供”。
- 2026-12-17 验收收尾（二）：`docs/demo-script.md` 与 README“演示”节改为正式口径——`docs/demo-recording.mp4` 仅作 `6a3817b` 终端第 1–6 步历史录屏，第 7–8 行以 `docs/demo-browser-hello.jpg`、`docs/demo-ci-run.jpg` 静态截图为证（后者更新为 HEAD `2c4b41b` 的 run `50069461530`），不再以“等待补拍”作为未完成前提；旧合成视频仍仅作历史。
- 2026-12-17 验收收尾（三）：README 增列“当前不做”与 B1–B9 逐条未完成表；明确当前 0.2.2 不是“完整兼容”，0.3.0 的“完整兼容、规范不兼容项 0 条”只是完成阶段 1 后的目标口径。
- 2026-12-18 验收收尾（四）：在全新目录（本地克隆）与全新空 USERPROFILE/HOME（无 `.moon` 缓存）中按 README 安装/验证/示例步骤复跑 14 条命令并全部 exit 0；`docs/verify-output.txt` 替换为本次原始输出（HEAD `f77630c`，39 条提交；`moon update` 首轮克隆 registry 561.0s，`moon check` 重新下载 `moonbitlang/x@0.5.7` 8.3s，其余见文件），无失败点；README 验证表同步为 14 条。
- 2026-12-18 验收收尾（五，0.2.2 历史记录）：将当时申报书验收状态与 README、`docs/verify-output.txt`、`docs/ci-evidence.md` 统一到当时的 HEAD `b31eeeb`（40 条提交）与 CI run `50322811881`（双 job success）；清理本机/个人路径表述。该条为 0.2.2 历史记录，当前验证基线见 0.3.0 的 `50fcccc` 与 run `50504372173`。
- 2026-12-19/20 0.3.0 验收更新：实现 B1–B9 并补齐 39 fixture / 150 单测（`ac367b9`、`50fcccc`）；CI run `50504372173` 双 job success；`docs/verify-output.txt` 重跑记录（见文件）；`moon.mod` 升至 0.3.0，`moon publish --dry-run` 通过打包/检查但实际发布因认证账号与 `Xcsa-ee` 不一致被 403 拒绝，当时尚未发布；0.3.0 随后于 2026-12-20T15:12:28Z 经 `https://mooncakes.io/api/v0/publish` 的 multipart 接口发布成功（`latest_version=0.3.0`、`build_status=success`，见 `docs/publish-evidence.md`）；演示已于 2026-12-20 重录/重拍，报名凭证仍未提供（见 `docs/enrollment-evidence.md`）。
## 2026-12-25 验收补齐（work in progress，按 19 项要求）

本轮为验收补齐而追加，**不改写历史提交**；作者均为 `Xcsa-ee <Xcsa-ee@users.noreply.github.com>`。

- `fcbc97d` `feat: add acceptance audit tests and executable scenario scripts (items 1-2,5,9)`
  - 新增 `src/rst/acceptance_audit_wbtest.mbt` 4 条真实计算测试：F1.6 BOM 剥离、F3.4 九种标准提示块、F5.1 替换循环终止并诊断、F5.3 符号脚注序列；`moon test --target wasm-gc` 由 150 增至 154/154。
  - 新增 `examples/scenario_1/run.sh`、`examples/scenario_2/run.sh`、`examples/scenario_3/{main.mbt,moon.pkg,run.sh}`，按申报书三个使用场景可执行；本轮实际运行 exit 0，输出见 `docs/scenario-run-output.txt`。
- 随后的 docs/证据提交（见 `git log`）：
  - README 新增核心功能映射表、三个场景对照、未完成/不实现事项、最小使用样例（干净克隆待回填）、非硬编码与语言边界、CI/发布/录屏状态、四要素自检、历史与能力档位、公开匿名访问、许可证/第三方审计、申报书比对。
  - 新增 `docs/DESIGN.md`、`docs/acceptance-audit-2026-12-25.md`、`docs/proposal-vs-repo-2026-12-25.md`、`docs/scenario-run-output.txt`。
  - `docs/verification-capability.md` 移除自评分，改为按章程 4.3 第 4 项三档原文（2026-12-25 收尾轮按本地存档第 97–103 行逐字补录：（一般）/（良好）/（优秀））逐档列证据。
  - `docs/demo-script.md` 与 README 顶部当时明确：当前 HEAD 录屏为待执行（2026-12-28 已按 HEAD `3b1b238` 重录完成），旧视频仅历史，不作为当前 HEAD 证据。
- 如实记录的未完成项（未写成通过）：当前 HEAD 录屏（2026-12-25 收尾轮时仍待执行，**2026-12-28 已按 HEAD `3b1b238` 重录三个场景视频**，见下方“2026-12-28”条目）；mooncakes 0.3.1 增量发布与 tag 对齐当前 HEAD（2026-12-25 收尾轮执行，见下方新条目）；干净克隆复跑输出回填（已完成）；章程三档原文（已按参赛者本地存档补录）。
- 说明：第一轮时新增测试/场景/文档使 HEAD 与已发布 0.3.0 包内容不一致，当时 sandbox 仅允许 `moon publish --dry-run`，未发布 0.3.1；第二轮（2026-12-25 收尾）已发布 0.3.1，见下方“2026-12-25 收尾轮”。历史 0.3.0 发布记录与时间线保留在前文。

## 2026-12-25 收尾轮（验收方 5 项要求 + 申报书脱敏入仓）

- 章程原文：按参赛者提供的本地存档《MoonBit 黑客松大赛章程 .md》（611 行）第 97–103 行逐字补录 4.3 第 4 项三档原文（（一般）/（良好）/（优秀））到 `docs/verification-capability.md`，删除“原文待补充”；`docs/charter-discrepancies.md` 按同存档核对并保留历史口径差异说明。
- 发布：`moon.mod` version 升为 `0.3.1`；`moon publish --dry-run` 打包并通过解包 `moon check`；经 `https://mooncakes.io/api/v0/publish` multipart 上传成功（HTTP 200 `{"status":"ok"}`）；manifest 复核 `latest_version=0.3.1`、`build_status=success`、`created_at=2026-12-25T10:59:07.277504+00:00`、`checksum=5caf3c42cfa526279aa32fd2becded8851d3c54dbb618c617b6b9200bcc750ed`；README“发布证据”写入包页/版本/发布时间/checksum，并如实写明 0.3.0 与 HEAD 差异仅新增测试/场景/文档、`src/` 生产代码与 `cmd/` 未变；tag `v0.3.1` 指向发布后 HEAD。
- 口径统一：`CHANGELOG.md` 第 3 行改为“v0.3.0 指向 a14741b，为 0.3.0 发布基线”；README 与 `docs/verification-capability.md` 的最新通过 run 改为 `51727885463`（head `9600cbc`）；改动后推送重跑 CI，新 run 链接见 README/`docs/ci-evidence.md`。
- 申报书：脱敏后的验收基准版本存入 `docs/proposal-acceptance-baseline.md`；原申报书副本到修订版的脱敏 diff 存入 `docs/proposal-revision-diff.md`；含姓名/联系方式版本仍只在仓库外，不推送。
- 未完成 / 待执行（不写成已完成）：当前 HEAD 三个场景录屏（2026-12-25 时本会话 sandbox 拒绝外部 PowerShell/录屏/ffmpeg 进程，未重录；旧视频仅标历史基线 `a4913d5`，非当前 HEAD 证据；**2026-12-28 已按 HEAD `3b1b238` 重录完成**）；报名回执/赛事群截图需参赛者本人补交，`docs/enrollment-evidence.md` 维持“未提供（阻断项）”。

## 2026-12-28 补充录屏（三个场景，代码基线 `3b1b238`）

- 按当前 HEAD `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8` 重录三个申报书场景演示视频：`docs/demo-recording-3b1b238-scenario-1.mp4`、`docs/demo-recording-3b1b238-scenario-2.mp4`、`docs/demo-recording-3b1b238-scenario-3.mp4`（录制于 2026-12-28 18:33–18:34 +08:00）。
- 入口命令与 README 场景表逐字一致：`sh examples/scenario_1/run.sh`、`sh examples/scenario_2/run.sh`、`sh examples/scenario_3/run.sh`；视频首帧显示 `git rev-parse HEAD` 输出 `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8`，末帧 `[exit=0]`。
- 录制方式：可见 Windows 控制台窗口 + `PrintWindow` 逐帧采集（1499×770，0.65 秒间隔，1.538 fps，无丢帧/裁剪/重排），ffmpeg 按原顺序编码为 H.264 MP4（1498×770，yuv420p，无音轨），未剪辑、未合成、未用旧版冒充；帧数 14/16/13，时长 8.45/9.75/7.80 秒，SHA-256 见 README“演示与证据范围”与 `docs/demo-script.md`。
- 旧 `docs/demo-recording-0.3.0.mp4` 仅标“历史基线 `a4913d5`，非当前 HEAD 证据”。
- 未完成 / 待执行：报名回执/赛事群截图仍需参赛者本人补交，`docs/enrollment-evidence.md` 维持“未提供（阻断项）”。

## 2026-12-28 收尾口径同步

- CI 最新通过 run 更新为 `52279424993`（head `3ebc483f7b5d8e4347ed7f69a9262ce14c0125b3`，completed/success，wasm-gc 与 native 双 job success），见 README“CI 与最近一次通过的 run”与 `docs/ci-evidence.md`。
- tag 口径：`v0.3.1` 指向 `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8`（2026-12-25 发布后 HEAD）；2026-12-28 追加的 `12bed80`、`d7fa443`、`31da1a1`、`311db21`、`3ebc483`、`522acde`、`363e846`、`ede7d7e` 仅含 docs/录屏，当前 HEAD 为 `ede7d7e`，与 tag 的差异仅 `CHANGELOG.md`、`README.md`、`docs/` 下若干文档与三个视频，`src/`、`cmd/`、`tests/`、`moon.mod` 未变，0.3.1 包内生产代码/测试/场景与当前 HEAD 一致。
- `docs/proposal-acceptance-baseline.md` 已注明 2026-12-28 录屏与 CI；脱敏基准未改动个人信息；`docs/proposal-revision-diff.md` 为 2026-12-25 原申报书副本到修订版的脱敏 diff，保留作验收依据。

## 2026-12-28 验收项补齐（仅文档与录屏；实现代码未改）

- 主演示：新增五条命令真实窗口录屏 `docs/demo-recording-311db21-full.mp4`（录制时本地 HEAD `311db21700e838c19217887ece87d03b2be39e5e`，首帧即 `git rev-parse HEAD` 输出；同一窗口依次执行 `moon test`、`sh examples/single.sh`、`sh examples/batch.sh`、`moon run examples/diagnostics`、`python tests/diff.py` 并显示每条 `[exit=0]`；PrintWindow 固定 0.30 秒间隔抓取窗口像素 1499×770，113 帧 / 33.90 s / 3.33 fps，ffmpeg 顺序编码，未剪辑未合成；是真实窗口逐帧采样，不是 30 fps 连续桌面录屏）。README“演示”与 `docs/demo-script.md` 改为指向该真实录制，三个场景视频作为补充（代码基线 `3b1b238`）。
- CI 口径：代码/测试基线 `311db21` 对应 run `52278861908`（head_sha `311db21700e838c19217887ece87d03b2be39e5e`，master，双 job success；匿名 REST API 取证 2026-12-28 18:48:54 +08:00）；2026-12-28 最终 HEAD `ede7d7e` 的最新通过 run 为 `52280506863`（双 job success）。逐 job/step 的 `conclusion` 原文与取证时间见 `docs/ci-evidence.md`。文档提交无法写入自身触发的 run id，后续仅文档/录屏提交不改代码。
- 0.2.2 发布证据：`docs/publish-evidence.md` 首节补 0.2.2 包页 URL、截图（`docs/publish-page-0.2.2.png` 显示 `0.2.2 (latest)`）与版本化 manifest 截图（`docs/publish-manifest-0.2.2.png` 显示 `created_at=2026-12-12T14:31:45.716855+00:00`，即 `2026-12-12T14:31:45Z`）；并记录仓库外新建空 consumer 的 `moon add Xcsa-ee/moonrst@0.2.2` + `moon build` 实测输出（退出码/耗时/原始输出）。
- `docs/verify-output.txt` 首节改为 2026-12-28 在代码基线 `311db21` 上先 `moon clean` 后依次执行 8 条验证命令（fmt/check/build/test-wasm-gc/test/diff/cli_test/engineering_check）的完整原始输出、退出码与毫秒耗时，并保留旧 0.3.0 输出为文末“历史存档”；README 新增当前干净验证小节与命令表。
- 工作区申报书副本重命名为 `moonrst-项目申报书-superseded-20261228.md` 并在首行标注“历史版本，不作为提交依据”；最终提交的申报书为 `moonrst-项目申报书.md`，已补 Issue #1/#2 与 PR #3 完整链接、标题、状态及统一 CI 口径。
- 报名回执/赛事群截图仍未提供（`docs/enrollment-evidence.md` 维持“未提供（阻断项）”，不伪造）。

## 2026-12-28 最新 CI 与 tag 口径（收尾）

- 最新通过 CI run：`52280506863`（head `ede7d7ebe3a871d22a2dacbc515559ae49708758`，run_number 58，`completed`/`success`，wasm-gc 与 native 双 job success），链接 <https://github.com/Xcsa-ee/moonrst/actions/runs/52280506863>。
- 代码/测试基线：`311db21700e838c19217887ece87d03b2be39e5e`（主演示录制时的 HEAD）；对应 run `52278861908` 双 job success。`311db21..ede7d7e` 仅 docs/录屏变更（`git diff --name-status 311db21..HEAD -- src cmd tests moon.mod` 为空）。
- tag 口径：`v0.3.1` 指向 `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8`（2026-12-25 发布后 HEAD）；当前 HEAD `ede7d7e` 与 tag 的差异仅 `CHANGELOG.md`、`README.md`、`docs/` 下文档与录屏视频，`src/`、`cmd/`、`tests/`、`moon.mod` 未变。
- 报名回执/赛事群截图仍**待执行**（需参赛者本人补交），`docs/enrollment-evidence.md` 维持“未提供（阻断项）”。
