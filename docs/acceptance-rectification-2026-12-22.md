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
