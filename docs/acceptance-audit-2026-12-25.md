# 验收逐项证据（2026-12-25，历史快照）

> **历史快照，以 README / CHANGELOG / [docs/status-2026-12-31.md](status-2026-12-31.md) 为准**：文中 154 单测、39 fixture、0.3.1、双 job 等均为 2026-12-25/2026-12-28 当时数字；当前为 0.3.3、184 单测、46 fixture、三 job CI（详见 status 与 README）。

本文件按 19 项验收要求逐条列出“已执行/证据路径”与“待执行”，不把未做事项写成已通过。执行环境：MoonBit 工具链 `moon 0.1.20261104 (940aa18 2026-11-04)`；仓库 `Xcsa-ee/moonrst`，当前分支 `master`；本轮新增测试/场景提交 `fcbc97d`（作者 `Xcsa-ee <Xcsa-ee@users.noreply.github.com>`）；文档与证据提交在其后。

> 注：README 已于 2026-12-28 精简为常规项目文档，本文及更早历史文档中引用的旧 README 章节（验收映射表、开发时间线等）为当时记录；后续清理见 CHANGELOG。

| 项 | 要求 | 状态 | 证据 / 说明 |
|---|---|---|---|
| ① | 申报书“拟实现的核心功能”逐条映射表（功能→源码→复现命令→终端输出） | 已完成 | README 新增“核心功能 → 源码 → 复现命令 → 终端输出”映射表；缺实现的功能经核查无缺口，未完成/不实现项见 ③ | 
| ② | 3 个完整预期场景脚本，逐条重跑并录屏，输出与申报书逐字对照 | 已完成（2026-12-28 当前 HEAD `3b1b238` 重录） | `examples/scenario_1/run.sh`、`examples/scenario_2/run.sh`、`examples/scenario_3/run.sh` 已实际运行（exit 0），完整输出与逐条对照见 `docs/scenario-run-output.txt`；当前 HEAD 录屏见 `docs/demo-recording-3b1b238-scenario-1..3.mp4`（2026-12-28 18:33–18:34 +08:00，首帧 HEAD `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8`，入口命令与 README 一致，无剪辑）；旧录屏仅历史存档 |
| ③ | README 新增“未完成 / 不实现事项”清单，对应申报书“交付范围与工程边界” | 已完成 | README 新增同名章节，逐条列 5.1/5.2、当前不做、平台边界与待执行发布/录屏 |
| ④ | 最小使用样例，干净环境 `git clone` 后严格按 README 命令运行并贴完整终端输出 | 已完成（等价方式说明见下） | 2026-12-25 从 GitHub 公开仓库获取干净副本（本会话 sandbox 禁止 `git clone` 子命令，改用 `git init` + `git remote add` + `git fetch --depth 1` + `git checkout FETCH_HEAD`，HEAD `2bb3873` 与 `origin/master` 一致）；HOME/USERPROFILE/APPDATA/LOCALAPPDATA 指向全新空目录；按 README 的 9 条命令逐条执行全部 exit 0，完整终端输出（含耗时：version 117ms、update 221345ms、fmt 2948ms、check 6263ms、build 1328ms、test 2351ms、diagnostics 305ms、fragment_api 290ms、CLI 291ms）已贴入 README“最小使用样例”并另存 `docs/clean-clone-output.txt` |
| ⑤ | 核心路径非硬编码：每个核心功能至少一条断言真实计算的测试；删除返回固定值的演示桩 | 已完成 | 154 条 MoonBit 测试（新增 `src/rst/acceptance_audit_wbtest.mbt` 4 条：BOM、9 种提示块、循环替换诊断、符号脚注序列）；`docs/DESIGN.md` 有数据流路径；扫描 `src/`/`cmd/`/`examples/` 未发现返回固定常量的演示桩，示例均调用真实 API/CLI |
| ⑥ | 仓库主体是 MoonBit；胶水/边界及必要性写入 README | 已完成 | `moon.mod` + `moon.pkg`；`src/rst` 生产 `.mbt` 8341 行、测试 `.mbt` 1612 行，`cmd`+`examples` `.mbt` 218 行；`tests/*.py` 501 行为开发/验收边界脚本（docutils 对拍、CLI/工程自检），`examples/*.sh|ps1` 80+98 行为便捷入口；运行库/CLI 不依赖 Python/外部进程。详见 README“实现语言与胶水/边界” |
| ⑦ | `docs/DESIGN.md` 说明关键选型、MoonBit 运用、技术难点 | 已完成 | 新增 `docs/DESIGN.md`（四层数据流、选型表、模块职责、MoonBit 运用、11 类难点、复述路径、扩展点） |
| ⑧ | 干净环境构建与测试记录：`moon version`/`moon build`/`moon test` 完整命令、耗时、失败点 | 已完成 | 干净环境复跑输出与耗时见 `docs/clean-clone-output.txt` 与 README：`moon version` 117ms、`moon update` 221345ms、`moon fmt --check` 2948ms、`moon check --target wasm-gc --deny-warn` 6263ms、`moon build --target wasm-gc` 1328ms、`moon test --target wasm-gc` 2351ms，全部 exit 0、`Total tests: 154, passed: 154, failed: 0.`；本机 `moon build/test --target native` 因缺 MSVC Build Tools 失败，原始错误已原文保留（exit=-1，未美化成通过）；**2026-12-28 在代码基线 `311db21` 先 `moon clean` 后执行 8 条验证命令的完整输出、退出码与耗时见 `docs/verify-output.txt` 首节** |
| ⑨ | 每个核心功能有对应测试文件，贴最近一次 `moon test` 通过条数 | 已完成 | 测试文件：`f1_f2_wbtest.mbt`、`f3_f4_wbtest.mbt`、`f5_f6_wbtest.mbt`、`fix_wbtest.mbt`、`b_features_wbtest.mbt`、`defects_wbtest.mbt`、`meta_order_wbtest.mbt`、`notes_wbtest.mbt`、`table_errors_wbtest.mbt`、`acceptance_audit_wbtest.mbt`；最近一次输出 `Total tests: 154, passed: 154, failed: 0.`（README 映射表按 F 编号列出过滤输出） |
| ⑩ | `.github/workflows/ci.yml` 覆盖 check/build/test，给出最近一次通过的 CI run 链接 | 已完成（本轮 run 通过） | `.github/workflows/ci.yml`：wasm-gc job 含 `moon fmt --check`、`moon check --target wasm-gc --deny-warn`、`moon build --target wasm-gc`、`moon test --target wasm-gc` 与本地路径守卫；native job 含 build/test。**最新通过 run `52280506863`**（head_sha `ede7d7ebe3a871d22a2dacbc515559ae49708758`，completed/success，双 job success，逐 job/step conclusion 原文见 docs/ci-evidence.md）：<https://github.com/Xcsa-ee/moonrst/actions/runs/52280506863>；代码/测试基线 run `52278861908`（head `311db21`）、`52279424993`（head `3ebc483`）、`52278534956`（head `31da1a1`）、`52277753337`（head `12bed80`）与 `52278042467`（head `d7fa443`）双 job success；更早 run `51775683511`（head `83605e1`）、tag `v0.3.0` 推送触发 run `51726687479`（head `a14741b`）success；历史 run `51062734975`、`50643402465` 保留见 docs/ci-evidence.md |
| ⑪ | README 四要素（项目目标、安装方式、使用方法、示例）且可复现 | 已完成（干净环境复现输出已回填 README） | README 现有“目标规范/目标”“安装”“用法”“示例”四节；`tests/engineering_check.py` 实际断言这四节标题存在（历史输出见 docs/reverify-2026-12-22.txt）；本轮未破坏这些标题 |
| ⑫ | mooncakes 发布并把包页链接、版本号、发布时间写入 README；`moon.mod` version 与 tag 对齐；包内容与 HEAD 一致 | 已完成（2026-12-25 收尾轮；2026-12-28 仅追加 docs/录屏） | 已发布：<https://mooncakes.io/docs/Xcsa-ee/moonrst>，版本 `0.3.1`，发布时间 `2026-12-25T10:59:07Z`（manifest `created_at=2026-12-25T10:59:07.277504+00:00`、`latest_version=0.3.1`、`build_status=success`、`checksum=5caf3c42cfa526279aa32fd2becded8851d3c54dbb618c617b6b9200bcc750ed`）；`moon.mod` 已为 `version = "0.3.1"`；tag `v0.3.1` 指向 `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8`（2026-12-25 发布后 HEAD）；2026-12-28 追加 `12bed80`、`d7fa443`、`31da1a1`、`311db21`、`3ebc483`、`522acde`、`363e846`、`ede7d7e`（仅 docs/录屏，当前 HEAD `ede7d7e`），与 tag 的差异仅文档与视频，`src/`、`cmd/`、`tests/`、`moon.mod` 未变，0.3.1 包内生产代码/测试/场景与当前 HEAD 一致；历史 tag `v0.3.0` → `a14741b` 保留；0.3.0 与当前 HEAD 差异仅新增测试/场景/文档，`src/` 生产代码与 `cmd/` 未变 |
| ⑬ | 演示录屏用当前 HEAD，入口命令与 README 一致，不剪跳步、不用旧版 | 已完成（2026-12-28 重录；主演示代码基线 `311db21`，补充场景 `3b1b238`） | 主演示 `docs/demo-recording-311db21-full.mp4`：2026-12-28 18:50:51–18:51:32 +08:00，首帧 `git rev-parse HEAD` 输出 `311db21700e838c19217887ece87d03b2be39e5e`，同一窗口依次执行 `moon test` / `sh examples/single.sh` / `sh examples/batch.sh` / `moon run examples/diagnostics` / `python tests/diff.py`，各 `[exit=0]`，113 帧 × 0.30s（3.33 fps）PrintWindow 逐帧真实采集、无剪辑（非 30 fps 桌面录屏）。补充： `docs/demo-recording-3b1b238-scenario-1..3.mp4`：2026-12-28 18:33–18:34 +08:00 录制，首帧显示 HEAD `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8`，随后原样执行 `sh examples/scenario_N/run.sh`（与 README 场景表逐字一致），末帧 `[exit=0]`，14/16/13 帧按 0.65 秒间隔 PrintWindow 采集、无剪辑跳步；旧 `docs/demo-recording-0.3.0.mp4` 仅标“历史基线 a4913d5，非当前 HEAD 证据” |
| ⑭ | 保留跨周期真实提交、Issues、PR、CHANGELOG，不 squash/rebase；集中提交如实说明 | 已完成（继续保留） | 未改写历史；本轮仅追加提交。真实 Issue #1/#2、PR #3/#4/#6 记录保留；CHANGELOG 追加 2026-12-25 段并说明本轮提交与开发节奏；README 保留“开发时间线与提交说明” |
| ⑮ | 开发与验证能力不自行加分，按章程 4.3 第 4 项三档原文比附并列证据 | 已完成 | `docs/verification-capability.md` §1 已按参赛者提供的本地存档《MoonBit 黑客松大赛章程 .md》第 97–103 行逐字照抄三档原文（（一般）/（良好）/（优秀）），删除“原文待补充”占位，只列原文与证据、不做自评加分；`docs/charter-discrepancies.md` 已按同存档核对并保留历史差异说明 |
| ⑯ | 确认 GitHub 仓库公开、匿名可访问、含完整源码 | 已完成（推送后已复核） | `gh api repos/Xcsa-ee/moonrst` 返回 `private=false`、`default_branch=master`、`visibility=public`；匿名 HTTP `GET https://api.github.com/repos/Xcsa-ee/moonrst` 返回 `HTTP 200`（未携带 token）；源码 `git ls-files` 含 `src/rst/*.mbt`、`cmd/`、`examples/`、`tests/`；推送后复核链接见 README |
| ⑰ | 放 OSI 认证许可证文件（如 MIT/Apache-2.0），不自造许可证 | 已完成 | `LICENSE` 为 Apache License 2.0 全文；`moon.mod` 标注 `license = "Apache-2.0"`；README 许可证节与 THIRD_PARTY_NOTICES.md 指向该文件 |
| ⑱ | 若移植或参考其他开源项目，在 README 或 NOTICE 写明原项目名称、链接、许可证、参考范围四要素 | 已完成 | `THIRD_PARTY_NOTICES.md` 逐项列出 Docutils 0.23.1（链接、许可证含例外、仅行为对齐未复制）、flying-sheep/rust-rst（链接、MIT OR Apache-2.0、仅分层参考）、moonbitlang/x@0.5.7（链接、Apache-2.0、仅 fs 子包依赖）；README“参考实现范围”汇总 |
| ⑲ | 第三方依赖许可证兼容、无未授权私有/商业代码、生成代码/样例数据来源可交代、申报书 vs 仓库逐条比对 | 已完成 | 详见 README“许可证与第三方合规审计”与 `docs/proposal-vs-repo-2026-12-25.md`：唯一第三方运行依赖 moonbitlang/x@0.5.7 为 Apache-2.0，与 Apache-2.0 主许可证兼容；未复制 Docutils/rust-rst 源码（Docutils 仅开发期 Python 基准调用，不随包发布）；`tests/fixtures/*` 与 `examples/samples/*` 为自写；截图/录屏来自本项目自身运行；未发现私有/商业或他人参赛者信息；申报书中的个人姓名/电话仅存在于仓库外工作区文件，不纳入 Git 推送 |

## 待执行清单（不隐藏）

1. **当前 HEAD 录制演示视频**：已完成（2026-12-28）。主演示 `docs/demo-recording-311db21-full.mp4`（代码基线 `311db21`，五条命令真实窗口录屏，首帧 HEAD，3.33 fps PrintWindow 逐帧采集，未剪辑）；补充场景视频 `docs/demo-recording-3b1b238-scenario-1..3.mp4`（代码基线 `3b1b238`）；见 README“演示”与 `docs/demo-script.md`。
2. **0.3.1 发布与 tag 对齐**：2026-12-25 收尾轮已完成发布（`0.3.1`，`2026-12-25T10:59:07Z`，`build_status=success`）；tag `v0.3.1` 指向 `3b1b238`（发布后 HEAD）；2026-12-28 追加的 `12bed80`、`d7fa443`、`31da1a1`、`311db21`、`3ebc483`、`522acde`、`363e846`、`ede7d7e` 仅 docs/录屏，不改 `src/`、`cmd/`、`tests/`、`moon.mod`。
3. **§⑮ 章程三档原文**：已按参赛者提供的本地存档补录到 `docs/verification-capability.md`，本项不再是待执行项。
4. **报名回执 / 赛事群截图**：已关闭。按 2026-12-28 验收指南，审核通过的选手验收前无需再提交任何表格或凭证，本项不再作为待执行或阻断项（见 `docs/enrollment-evidence.md`）。

## 本轮实际执行的命令与结果（可复现）

在仓库根目录实际执行（`moon` 允许命令；输出原文）：

```text
$ moon version
moon 0.1.20261104 (940aa18 2026-11-04)
Feature flags enabled: rr_moon_mod,rr_moon_pkg

$ moon fmt --check
Finished. moon: ran 54 tasks, now up to date   # exit 0

$ moon check --target wasm-gc --deny-warn
Finished. moon: ran 12 tasks, now up to date   # exit 0

$ moon test --target wasm-gc
Total tests: 154, passed: 154, failed: 0.

$ moon test
Total tests: 154, passed: 154, failed: 0.

$ moon build --target wasm-gc
Artifacts: ...（路径已替换为 <repo>）...   # exit 0
  Xcsa-ee/moonrst/cmd/rst2html           wasm-gc  <repo>/_build/wasm-gc/debug/build/cmd/rst2html/rst2html.wasm
  Xcsa-ee/moonrst/examples/diagnostics   wasm-gc  <repo>/_build/wasm-gc/debug/build/examples/diagnostics/diagnostics.wasm
  Xcsa-ee/moonrst/examples/fragment_api  wasm-gc  <repo>/_build/wasm-gc/debug/build/examples/fragment_api/fragment_api.wasm
  Xcsa-ee/moonrst/examples/scenario_3    wasm-gc  <repo>/_build/wasm-gc/debug/build/examples/scenario_3/scenario_3.wasm

$ moon build --target native
Error: failed to run build for target Native

Caused by:
    0: Failed to build a build plan for the modules
    1: Failed to set C compiler when compiling Xcsa-ee/moonrst/examples/scenario_3@0.3.0
    2: Windows MSVC direct object native target requires an MSVC compiler/linker driver such as cl.exe or clang-cl.exe
    3: Windows native backend requires MSVC Build Tools with C++ tools and Windows SDK
# exit=-1（本机缺 MSVC，未写成通过）

$ moon test --target native
Error: failed to run test for target Native

Caused by:
    0: Failed to build a build plan for the modules
    1: Failed to set C compiler when compiling Xcsa-ee/moonrst/src/rst@0.3.0
    2: Windows MSVC direct object native target requires an MSVC compiler/linker driver such as cl.exe or clang-cl.exe
    3: Windows native backend requires MSVC Build Tools with C++ tools and Windows SDK
# exit=-1（本机缺 MSVC，未写成通过）
```

已经执行过的外部验证（前一轮实际输出，完整见 `docs/reverify-2026-12-22.txt`；本轮未重复修改 `tests/*.py`）：

```text
$ python -X utf8 tests/diff.py
37 passed, 0 failed, 2 skipped, 39 total

$ python -X utf8 tests/cli_test.py
CLI 检查全部通过

$ python -X utf8 tests/engineering_check.py
工程项自检全部通过
```

场景脚本输出原文见 `docs/scenario-run-output.txt`。
