# 验收整改记录（2026-12-22）

本文件记录按验收意见逐项处理的文档与证据整改，不改 `src/`、`cmd/`、`tests/`。验收基线：本地 HEAD `a14741b`（第 50 条提交）、`moon test` 150/150、`tests/diff.py` 37 passed / 0 failed / 2 skipped / 39 total、mooncakes `Xcsa-ee/moonrst` 0.3.0（`created_at=2026-12-20T15:12:28Z`、`build_status=success`）、CI run `50643402465`（run_number 44，双 job success）。

| 项 | 处理结果 | 证据路径 |
|---|---|---|
| 1 报名与赛事群凭证 | 2026-12-22 复核仓库 `docs/`、工作区与本机常见图片目录，仍未发现报名回执或赛事群截图；按“禁止编造未验证事实”红线，结论维持“未提供”，作为阻断项保留，不生成占位图；需参赛者本人补交后更新 | `docs/enrollment-evidence.md` |
| 2 当前 HEAD CI 记录 | 记录 `a14741b` 的 run `50643402465`（run_number 44，head_sha `a14741ba9523880dfdf8811c6ba0d93db6e9fa25`，completed/success，wasm-gc 与 native 双 job 全部 success）；运行列表补入 `50638421509`（a4913d5，run_number 42）与 `50639634797`（6ed879b，run_number 43） | `docs/ci-evidence.md`、`README.md` |
| 3 发布口径与 README 快照 | CHANGELOG v0.3.0 与 `docs/charter-discrepancies.md` §4 统一为已发布口径（2026-12-20T15:12:28Z；moon publish CLI 上传失败后经 `https://mooncakes.io/api/v0/publish` multipart 接口完成）；核对 mooncakes 0.3.0 `resource.json` 的 `readme_content` 与仓库 README：快照 392 行/21,849 字符、仓库 393 行/22,041 字符，`exact_equal=false`，按 a14741b 对比差异仅限“发布证据”两条，验收整改后当前 README 与快照差异扩展为 4 个文档段落（CI/基线口径、开发时间线/提交说明、发布证据、演示与证据范围），无功能/API/安装/使用/支持范围差异，不发布 0.3.1，差异范围已显式登记 | `CHANGELOG.md`、`docs/charter-discrepancies.md` §4、`docs/publish-evidence.md`、`README.md` |
| 4 演示基线对齐 | README 与 `docs/demo-script.md` 统一为“演示/录屏基线 `a4913d5`（第 47 条），当前 HEAD `a14741b`（第 50 条），其后 3 条仅 docs 提交、不改 `src/`、`cmd/`、`tests/`”；已用 `git rev-list --count` 与 `git diff --name-status a4913d5..a14741b` 核对（3 条提交只改 `CHANGELOG.md`、`README.md`、`docs/`） | `README.md`、`docs/demo-script.md` |
| 5 申报书同步 | 外部申报书文件 `../moonrst-项目申报书.md`（不在 moonrst 仓库内）追加 2026-12-20 0.3.0 验收基线（50 commits、150 tests、39 fixtures/37 PASS/2 SKIP、HEAD `a14741b`、mooncakes 0.3.0、CI 双 job success），§5.2 的 B1–B9 标为 0.3.0 已实现，§5.1“规范不兼容项 0 条”保留；原申报时 0.2.1 快照（20 commits/129 tests/31 fixture）以“申报时状态（原文保留）”保留 | `../moonrst-项目申报书.md`；本文件 |
| 6 参考来源措辞与第三方依赖 | 申报书 §七 flying-sheep/rust-rst 统一为 `MIT OR Apache-2.0` 双许可，并保留名称、链接、许可证、参考范围四要素；`THIRD_PARTY_NOTICES.md` 增补唯一第三方依赖 `moonbitlang/x@0.5.7` 的许可证（Apache-2.0）与用途（`moonbitlang/x/fs` 受控文件读取/CLI 读写） | `../moonrst-项目申报书.md` §七、`THIRD_PARTY_NOTICES.md` |
| 7 提交记录清晰度 | README 增补提交约定：证据/文档类改动按验收项合并提交并在正文注明对应真实开发提交（`0a241a9`–`c868be6`、`ac367b9`、`50fcccc`），功能改动配套 issue/PR，不补造或改写历史；本次整改按项提交 | `README.md`“开发时间线与提交说明” |
| 8 开发与验证能力 | 新增验证能力证据：缺陷发现—修复—防回归案例表（引用 `src/rst/defects_wbtest.mbt`、`fix_wbtest.mbt`、`table_errors_wbtest.mbt`、`meta_order_wbtest.mbt` 等及对应修复 commit）、AI 校验环节记录（2026-12-22 验收复核的实际执行项）；基准/性能数据尚未采集，因此按章程 4.3 第 4 项自评保持“良好”，不自评“优秀” | `docs/verification-capability.md`、`../moonrst-项目申报书.md` §九 |
| 9 全局红线 | 本次仓库修改仅涉及文档/证据，不改申报书承诺范围，不把未运行命令或未发布版本写成已完成；报名凭证缺失如实保留为阻断项 | 本文件、`docs/enrollment-evidence.md` |


## 边界与章程口径复核（2026-12-22 第二轮）

### 1. 修改范围：仅文档/证据

- 验收基线 `a14741b` 之后的提交只改 `README.md`、`CHANGELOG.md`、`THIRD_PARTY_NOTICES.md`、`docs/`（含本文件、`docs/verification-capability.md` 与 `docs/reverify-2026-12-22.txt`）；`git diff --name-status a14741b..HEAD` 未出现 `src/`、`cmd/`、`tests/`、`moon.mod` 改动。
- 本轮未改 `moon.mod`：仍为 `version = "0.3.0"`、`license = "Apache-2.0"`、依赖 `"moonbitlang/x@0.5.7"`；因此未引入新的运行时或构建依赖，也未改变已发布 0.3.0 的包内容。

### 2. 项目边界确认：纯 MoonBit、零外部运行时依赖

- 实现语言：全部实现源码为 MoonBit（`src/rst/*.mbt`、`cmd/rst2html/main.mbt`、`examples/*/*.mbt`）。
- 依赖边界：唯一第三方模块依赖为 MoonBit 生态模块 `moonbitlang/x@0.5.7` 的 `fs` 子包（仅文件读写，Apache-2.0，见 `THIRD_PARTY_NOTICES.md` §3）；不存在 Python、JS 或外部进程运行时依赖；docutils 仅在开发期由 `tests/diff.py` 作为差分对拍基准调用，不参与构建/运行、不随包发布。
- 验收可运行、可展示：`examples/` 有可运行示例；`docs/verify-output.txt` 与 `docs/reverify-2026-12-22.txt` 记录实际命令输出；演示录屏/浏览器/CI 材料在 `docs/demo-*` 与 `docs/demo-script.md`。
- 不做生态对比：本次未新增竞品或生态对比内容，申报书与 README 既有的生态定位说明保持原口径，不改变申报承诺范围。
- 阻断项不遗漏：报名与赛事群凭证仍为“未提供”（`docs/enrollment-evidence.md`），需参赛者本人补交，不能计为已完成。

### 3. 本地交付与发布记录一致性

- `moon.mod`：`name = "Xcsa-ee/moonrst"`、`version = "0.3.0"`、`license = "Apache-2.0"`、`import { "moonbitlang/x@0.5.7" }`。
- mooncakes manifest（`docs/publish-evidence.md`）：`version = "0.3.0"`、`latest_version = "0.3.0"`、`build_status = "success"`、`metadata.license = "Apache-2.0"`、`deps = {"moonbitlang/x": "0.5.7"}`，与本地 `moon.mod` 一致。
- 包页 README 快照与仓库 README 的差异范围已登记于 `docs/publish-evidence.md` 与 `docs/charter-discrepancies.md` §4（仅 4 个文档段落，无功能/API/安装/使用/支持范围差异；不发布 0.3.1）。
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
