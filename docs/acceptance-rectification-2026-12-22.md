# 验收整改记录（2026-12-22，历史快照）

> **历史快照，以 README / CHANGELOG / [docs/status-2026-12-31.md](status-2026-12-31.md) 为准**：文中 150 单测、39 fixture、0.3.0、双 job 等均为当时数字。文中“申报书已同步/更新”的说法对应当时仓库外修订草稿与对齐存档，**当前工作区实际 `moonrst-项目申报书.md` 仍是 0.2.1 旧版（129 单测 / 31 fixture / 20 提交），本轮未修改该文件**，更正见 `docs/proposal-vs-repo-2026-12-25.md` 顶部与 `docs/proposal-acceptance-baseline.md` 顶部说明。

本文件记录按验收意见逐项处理的文档与证据整改，不改 `src/`、`cmd/`、`tests/`。验收基线：本地 HEAD `a14741b`（第 50 条提交）、`moon test` 150/150、`tests/diff.py` 37 passed / 0 failed / 2 skipped / 39 total、mooncakes `Xcsa-ee/moonrst` 0.3.0（`created_at=2026-12-20T15:12:28Z`、`build_status=success`）、CI run `50643402465`（run_number 44，双 job success）。

> 后续状态（2026-12-28）：按当前验收指南，审核通过的选手验收前无需再提交任何表格或凭证，本文件中的“报名凭证/阻断项”条目已关闭，见 `docs/enrollment-evidence.md`。

| 项 | 处理结果 | 证据路径 |
|---|---|---|
| 1 报名与赛事群凭证 | 2026-12-22 复核仓库 `docs/`、工作区与本机常见图片目录，仍未发现报名回执或赛事群截图；按“禁止编造未验证事实”红线，2026-12-22 记录为未提供；后续状态：按 2026-12-28 验收指南该项已关闭（见顶部说明） | `docs/enrollment-evidence.md` |
| 2 当前 HEAD CI 记录 | 记录 `a14741b` 的 run `50643402465`（run_number 44，head_sha `a14741ba9523880dfdf8811c6ba0d93db6e9fa25`，completed/success，wasm-gc 与 native 双 job 全部 success）；运行列表补入 `50638421509`（a4913d5，run_number 42）与 `50639634797`（6ed879b，run_number 43） | `docs/ci-evidence.md`、`README.md` |
| 3 发布口径与 README 快照 | CHANGELOG v0.3.0 与 `docs/charter-discrepancies.md` §4 统一为已发布口径（2026-12-20T15:12:28Z；moon publish CLI 上传失败后经 `https://mooncakes.io/api/v0/publish` multipart 接口完成）；核对 mooncakes 0.3.0 `resource.json` 的 `readme_content` 与仓库 README：快照 392 行/21,849 字符、仓库 393 行/22,041 字符，`exact_equal=false`，按 a14741b 对比差异仅限“发布证据”两条，验收整改后当前 README 与快照差异扩展为 5 个文档段落（验证命令与实测输出、CI/基线口径、开发时间线/提交说明、发布证据、演示与证据范围），无功能/API/安装/使用/支持范围差异，不发布 0.3.1，差异范围已显式登记 | `CHANGELOG.md`、`docs/charter-discrepancies.md` §4、`docs/publish-evidence.md`、`README.md` |
| 4 演示基线对齐 | 第一轮曾对齐到验收基线 `a14741b`（第 50 条）；第三轮按当前 HEAD `0601210`（第 62 条）更新 README 与 `docs/demo-script.md`，并在 `docs/demo-script.md` 顶部贴出 `git diff --name-only a4913d5..HEAD` 实际输出（15 个文件均为文档/证据/演示，`src`/`cmd`/`tests` 为空）与首帧 HEAD 差异说明；未重录、未剪辑、未合成 | `README.md`、`docs/demo-script.md` |
| 5 申报书同步 | 外部申报书文件 `../moonrst-项目申报书.md`（不在 moonrst 仓库内）追加 2026-12-20 0.3.0 验收基线（50 commits、150 tests、39 fixtures/37 PASS/2 SKIP、HEAD `a14741b`、mooncakes 0.3.0、CI 双 job success），§5.2 的 B1–B9 标为 0.3.0 已实现，§5.1“规范不兼容项 0 条”保留；原申报时 0.2.1 快照（20 commits/129 tests/31 fixture）以“申报时状态（原文保留）”保留 | `../moonrst-项目申报书.md`；本文件 |
| 6 参考来源措辞与第三方依赖 | 申报书 §七 flying-sheep/rust-rst 统一为 `MIT OR Apache-2.0` 双许可，并保留名称、链接、许可证、参考范围四要素；`THIRD_PARTY_NOTICES.md` 增补唯一第三方依赖 `moonbitlang/x@0.5.7` 的许可证（Apache-2.0）与用途（`moonbitlang/x/fs` 受控文件读取/CLI 读写） | `../moonrst-项目申报书.md` §七、`THIRD_PARTY_NOTICES.md` |
| 7 提交记录清晰度 | README 增补提交约定：证据/文档类改动按验收项合并提交并在正文注明对应真实开发提交（`0a241a9`–`c868be6`、`ac367b9`、`50fcccc`），功能改动配套 issue/PR，不补造或改写历史；本次整改按项提交 | `README.md`“开发时间线与提交说明” |
| 8 开发与验证能力 | 新增验证能力证据：缺陷发现—修复—防回归案例表（引用 `src/rst/defects_wbtest.mbt`、`fix_wbtest.mbt`、`table_errors_wbtest.mbt`、`meta_order_wbtest.mbt` 等及对应修复 commit）、AI 校验环节记录（2026-12-22 验收复核的实际执行项）；基准/性能数据尚未采集，因此按章程 4.3 第 4 项自评保持“良好”，不自评“优秀” | `docs/verification-capability.md`、`../moonrst-项目申报书.md` §九 |
| 9 全局红线 | 本次仓库修改仅涉及文档/证据，不改申报书承诺范围，不把未运行命令或未发布版本写成已完成；报名凭证项已按 2026-12-28 验收指南关闭 | 本文件、`docs/enrollment-evidence.md` |


## 边界与章程口径复核（2026-12-22 第二轮）

### 1. 修改范围：仅文档/证据

- 验收基线 `a14741b` 之后的提交只改 `README.md`、`CHANGELOG.md`、`THIRD_PARTY_NOTICES.md`、`docs/`（含本文件、`docs/verification-capability.md` 与 `docs/reverify-2026-12-22.txt`）；`git diff --name-status a14741b..HEAD` 未出现 `src/`、`cmd/`、`tests/`、`moon.mod` 改动。
- 本轮未改 `moon.mod`：仍为 `version = "0.3.0"`、`license = "Apache-2.0"`、依赖 `"moonbitlang/x@0.5.7"`；因此未引入新的运行时或构建依赖，也未改变已发布 0.3.0 的包内容。

### 2. 项目边界确认：纯 MoonBit、零外部运行时依赖

- 实现语言：全部实现源码为 MoonBit（`src/rst/*.mbt`、`cmd/rst2html/main.mbt`、`examples/*/*.mbt`）。
- 依赖边界：唯一第三方模块依赖为 MoonBit 生态模块 `moonbitlang/x@0.5.7` 的 `fs` 子包（仅文件读写，Apache-2.0，见 `THIRD_PARTY_NOTICES.md` §3）；不存在 Python、JS 或外部进程运行时依赖；docutils 仅在开发期由 `tests/diff.py` 作为差分对拍基准调用，不参与构建/运行、不随包发布。
- 验收可运行、可展示：`examples/` 有可运行示例；`docs/verify-output.txt` 与 `docs/reverify-2026-12-22.txt` 记录实际命令输出；演示录屏/浏览器/CI 材料在 `docs/demo-*` 与 `docs/demo-script.md`。
- 不做生态对比：本次未新增竞品或生态对比内容，申报书与 README 既有的生态定位说明保持原口径，不改变申报承诺范围。
- 报名与赛事群凭证：2026-12-22 时未提供；按 2026-12-28 验收指南该项已关闭（见 `docs/enrollment-evidence.md`）。

### 3. 本地交付与发布记录一致性

- `moon.mod`：`name = "Xcsa-ee/moonrst"`、`version = "0.3.0"`、`license = "Apache-2.0"`、`import { "moonbitlang/x@0.5.7" }`。
- mooncakes manifest（`docs/publish-evidence.md`）：`version = "0.3.0"`、`latest_version = "0.3.0"`、`build_status = "success"`、`metadata.license = "Apache-2.0"`、`deps = {"moonbitlang/x": "0.5.7"}`，与本地 `moon.mod` 一致。
- 包页 README 快照与仓库 README 的差异范围已登记于 `docs/publish-evidence.md` 与 `docs/charter-discrepancies.md` §4（按 `a14741b` 对比仅“发布证据”2 条；验收整改后扩展为 5 个文档段落：验证命令与实测输出、CI/基线口径、开发时间线/提交说明、发布证据、演示与证据范围；无功能/API/安装/使用/支持范围差异；不发布 0.3.1）。
- 参考项目与唯一第三方依赖的许可证/使用范围见 `THIRD_PARTY_NOTICES.md`（Docutils 0.23.1、flying-sheep/rust-rst 的 MIT OR Apache-2.0 双许可、moonbitlang/x@0.5.7 的 Apache-2.0）。

### 4. 按章程 5.1 阶段三验收要求逐项复核

章程 5.1 阶段三原文：“申请完成支持的项目应满足以下要求，上传到 Github”

1. “项目以 MoonBit 为主要实现语言；” → 满足：实现与唯一依赖均为 MoonBit（见上节）。
2. “GitHub 仓库公开可访问，提交记录清晰；” → 满足：仓库 `private: false`（`docs/ci-evidence.md`）；提交约定与时间线见 `README.md`“开发时间线与提交说明”，本轮整改按项提交并保留历史。
3. “源代码结构清晰，能够完成声明的核心功能；” → 满足：`src/rst/` 按 L1–L4 分层，支持范围见 `README.md`；`moon test` 150/150。
4. “提供 README，说明项目目标、安装方式、使用方法和示例，并可复现；” → 满足：`README.md` 含目标/安装/用法/示例；`docs/verify-output.txt` 记录 15 条命令全部 exit 0，`docs/reverify-2026-12-22.txt` 记录本轮复跑。
5. “使用持续集成工具并且覆盖检查、构建、测试流程；” → 满足：`.github/workflows/ci.yml` 的 wasm-gc（`moon fmt --check`、`moon check --deny-warn`、`moon build`、`moon test`）与 native（`moon build`、`moon test`）双 job；验收基线 run `50643402465` 双 job success（`docs/ci-evidence.md`）。
6. “提供至少一个可运行示例或最小使用样例；” → 满足：`examples/single.sh`、`batch.sh`、`batch_fragment.sh`、`examples/diagnostics`、`examples/fragment_api`；输出见 `docs/verify-output.txt` 与 `docs/reverify-2026-12-22.txt`。
7. “提供完整测试，覆盖核心功能路径；” → 满足：150 条 MoonBit 单测 + 39 个 fixture（`37 passed, 0 failed, 2 skipped, 39 total`；SKIP 原因见 `tests/allowed-differences.md`）。
8. “发布到 mooncakes.io；” → 满足：0.3.0 已发布（2026-12-20T15:12:28Z，`build_status=success`），见 `docs/publish-evidence.md`。
9. “采用 OSI 认可的开源许可证；如参考或移植其他开源项目，应符合原项目许可证要求。” → 满足：本项目 Apache-2.0（`LICENSE`、`moon.mod`）；参考边界与第三方依赖许可证见 `THIRD_PARTY_NOTICES.md`。

补充：章程 4.3 第 4 项“开发与验证能力”已按原文逐字列于 `docs/verification-capability.md` 并自评“良好”，本轮复跑通过后仍不升级为“优秀”（基准/性能数据与持续化 AI 校验流程尚缺）。


### 5. 申报书数字与当前仓库比对（不改申报书原文）

- 申报书验收基线写“50 个提交、150 单测、39 fixture、CI run 50643402465”，与验收基线 `a14741b`（第 50 条提交）一致；当前仓库在验收整改后提交数继续增长（截至 2026-12-22 本轮前共 62 条，HEAD `0601210`），最新 CI run `51062734975`（HEAD `0601210`，run_number 45，双 job success）与申报书基线 run `50643402465`（`a14741b`）是不同时点的真实记录，均成功。
- 申报书保留的“20 个有效提交 / 129 单测 / 31 fixture”已标注为申报时 0.2.1 快照（原文保留），属于历史口径，不是与当前仓库的矛盾。
- 按用户要求不改申报书原文；后续如再有口径更新，只在本文件追加比对说明。


### 6. 当轮干净环境验证、native 本机结果与依赖版本核对（2026-12-22）

- **全新空 HOME + 匿名 clone（HEAD `0601210`，第 62 条提交）**：GitHub 公开仓库重新 clone 到 `<fresh-repo>`（clone exit 0，240.525s），HOME/USERPROFILE/APPDATA/LOCALAPPDATA 指向新建空目录 `<fresh-home>`；按 README 15 条命令逐条执行，全部 exit 0（`moon update` 首次克隆 registry 420.557s；`moon test --target wasm-gc` 与 `moon test` 均 150/150；`tests/diff.py` 37 passed / 0 failed / 2 skipped / 39 total；CLI/工程自检与 5 个示例全部通过）。完整输出、退出码、耗时见 `docs/verify-output.txt` 2026-12-22 新章节。
- **本机 native 结果**：`moon test --target native` exit=-1，原始错误为 `Windows MSVC direct object native target requires an MSVC compiler/linker driver such as cl.exe or clang-cl.exe` / `Windows native backend requires MSVC Build Tools with C++ tools and Windows SDK`；本机缺 C 工具链，不写成已通过；native 以 CI run `51062734975`（HEAD `0601210`，双 job success，step 6 `moon test (native)` success；历史 run `50643402465` 亦通过）为准。
- **依赖版本核对**：`moon.mod` 固定 `import { "moonbitlang/x@0.5.7" }`；干净环境 `moon check` 输出 `Downloading moonbitlang/x@0.5.7`，`moon tree` 输出 `moonbitlang/x -> moonbitlang/x@0.5.7`；mooncakes manifest `deps` 为 `{"moonbitlang/x":"0.5.7"}`，与本地及 CI `moon update` 解析版本一致。
- **测试数据声明**：`THIRD_PARTY_NOTICES.md` 已写明 `tests/fixtures/*.rst` 与 `tests/fixtures/*.html` 均为本项目自写、不含第三方测试数据或复制文件。
- **mooncakes 待补项 1 完成**：全新空 HOME 中 `moon new consumer`（exit 0，259ms）与 `moon add Xcsa-ee/moonrst@0.3.0`（exit 0，405,071ms）成功；输出含 `Registry index cloned successfully`、`Symbols updated successfully`、`Downloading Xcsa-ee/moonrst@0.3.0`、`Downloading moonbitlang/x@0.5.7`，`consumer/moon.mod` 写入 `Xcsa-ee/moonrst@0.3.0`；完整记录见 `docs/publish-evidence.md`“待补项 1 完成记录”。
- **最新 CI 记录**：HEAD `0601210` 对应 run `51062734975`（run_number 45，双 job success；wasm-gc job 独立 step 6 `moon fmt --check` success，native job step 6 `moon test (native)` success），见 `docs/ci-evidence.md` 与 `README.md` CI 段。
