# 演示脚本、证据范围与时间点

> **2026-12-25 重要状态：当前 HEAD 的三个场景录屏为待执行。** 本文件下方描述的 `docs/demo-recording-0.3.0.mp4` 录制于**历史基线 `a4913d5`，非当前 HEAD 证据**（2026-12-20）；本会话 sandbox 拒绝外部 PowerShell/桌面录屏/视频编码进程（升级审批被拒绝），未重录当前 HEAD，不伪造、不剪辑、不用旧版冒充。当前 HEAD 的终端复现证据见 `examples/scenario_1..3/` 与 `docs/scenario-run-output.txt`，入口命令与 README 完全一致；旧录屏仅作历史记录保留，后续需在可录屏环境按当前 HEAD 重录并写明 commit SHA 与时间点。

整理时间：2026-12-15（Asia/Shanghai）；补充官网截图：2026-12-17；2026-12-19 复核 0.3.0 范围；**2026-12-20 22:48 +08:00 按演示/录屏基线 `a4913d5` 重录终端视频并重拍浏览器/CI 截图（历史基线，非当前 HEAD）**。

全部终端命令在仓库根目录执行；前置：MoonBit 工具链（`moon 0.1.20261104`）；`python tests/diff.py` 另需 docutils 0.23.1。需固定日期的对拍/演示可设置 `MOONRST_TODAY=2026-12-19`（CLI 可复现钩子；`tests/diff.py` 自动设置）。

## 代码路径核对（2026-12-22）

`git diff --name-only a4913d5..HEAD` 实际输出：`CHANGELOG.md README.md THIRD_PARTY_NOTICES.md docs/acceptance-rectification-2026-12-22.md docs/charter-discrepancies.md docs/ci-evidence.md docs/demo-browser-hello-0.3.0.png docs/demo-ci-run-0.3.0.png docs/demo-recording-0.3.0.mp4 docs/demo-script.md docs/enrollment-evidence.md docs/publish-evidence.md docs/reverify-2026-12-22.txt docs/verification-capability.md docs/verify-output.txt`（`git diff --name-only a4913d5..HEAD -- src cmd tests` 为空）。这些文件均为文档/证据/演示文件，无 `src/`、`cmd/`、`tests/` 代码路径变化。

录屏首帧 `git rev-parse HEAD` 输出为 `a4913d5bcdbe7d0719515853a659816e38b76f53`（演示/录屏基线，第 47 条）；本轮开始时当前 HEAD 为 `0601210d1562afaef47f916d4c88cc52694a2b38`（第 62 条）；从 `a4913d5` 到 `0601210` 以及本轮追加的验收整改文档提交，均不改 `src/`、`cmd/`、`tests/`（见上方实际 diff 输出）。因此录屏仍是同一代码/测试树的实际终端操作记录；本轮未重录、未替换 `docs/demo-recording-0.3.0.mp4`，不剪辑、不合成。

## 当前证据文件（2026-12-20 重录/重拍；演示/录屏基线 `a4913d5`（第 47 条），当前 HEAD `0601210`（第 62 条），其间提交仅 docs/README/CHANGELOG、不改 `src/`、`cmd/`、`tests/`）

| 文件 | 时间 / 录制方式 | 实际内容 / 证据范围 |
|---|---|---|
| `docs/demo-recording-0.3.0.mp4` | 2026-12-20 22:48 +08:00；991×518，70 帧 × 1 fps，PrintWindow 逐帧采集，无剪辑、无声 | **演示/录屏基线 `a4913d5bcdbe7d0719515853a659816e38b76f53`（第 47 条）；当前 HEAD `0601210`（第 62 条），其间提交仅 docs/README/CHANGELOG、不改 `src/`、`cmd/`、`tests/`**。首帧标题显示 `git rev-parse HEAD` 输出；随后依次执行并显示：`moon test --target wasm-gc`（`Total tests: 150, passed: 150, failed: 0.`）、`sh examples/single.sh`（`OK: examples/output/hello.html`）、`sh examples/batch.sh`（2 文件、失败 0）、`sh examples/batch_fragment.sh`（2 文件、失败 0）、`moon run examples/diagnostics`（`Document.messages: 3`、3 条诊断、`system-message nodes in body: 3`）、`python tests/diff.py`（`37 passed, 0 failed, 2 skipped, 39 total`，含 2 条 SKIP 原因显示）、`moon run examples/fragment_api --target wasm-gc`。覆盖：终端命令 1–8；不含浏览器与 CI 页面。 |
| `docs/demo-browser-hello-0.3.0.png` | 2026-12-20（Edge 通过 CDP 截图，1256×808） | 浏览器打开 `examples/output/hello.html` 的实际渲染：标题 "Hello reStructuredText"、行内标记、列表、代码块；对应场景 3 的浏览器预览。 |
| `docs/demo-ci-run-0.3.0.png` | 2026-12-20（Edge 打开 GitHub Actions 页面截图，1256×808） | 演示基线 `a4913d5` 的 run `50638421509` / head `a4913d5`，页面显示 **Success**、`check / build / test (wasm-gc)` 与 `build / test (native)` 两个 job 均绿色通过；当前 HEAD `0601210` 的 run `51062734975` 双 job success，历史 `a14741b` 的 run `50643402465` 亦通过，逐 job/step 文本见 `docs/ci-evidence.md`。 |
| `docs/demo-official-must-read.jpg` / `-2.jpg` | 2026-12-17 静态截图（519×835） | 官网 OSC2026“参赛必读/重要信息清单”栏目上下段；用于章程/官网口径对照，见 `docs/charter-discrepancies.md`。 |

**历史材料（仅存档，不作当前证据）**：`docs/demo-recording.mp4`（2026-12-13，基线 `6a3817b`，135 测试、31 fixture，旧终端第 1–6 行）；`docs/demo-browser-hello.jpg`、`docs/demo-ci-run.jpg`（2026-12-17，基线 `2c4b41b`）；`docs/demo-synthetic-not-recording.mp4`（旧合成视频，非桌面录制，已移出 README 与验收证据引用，未获删除确认故暂留）。

## 演示/录屏基线 `a4913d5` 操作路径（按录屏时间顺序）

| 顺序 | 画面 | 命令 / 动作 | 实测结果（演示基线 `a4913d5`） | 证据 |
|---|---|---|---|---|
| 1 | 终端 | `git rev-parse HEAD` | `a4913d5bcdbe7d0719515853a659816e38b76f53` | 录屏首帧 |
| 2 | 终端 | `moon test --target wasm-gc` | `Total tests: 150, passed: 150, failed: 0.` | 录屏；`docs/verify-output.txt` 第 6 条（`50fcccc` 基线） |
| 3 | 终端 | `sh examples/single.sh` | `OK: examples/output/hello.html` | 录屏；`docs/verify-output.txt` 第 11 条 |
| 4 | 终端 | `sh examples/batch.sh` | `OK: hello.rst`、`OK: nested/tables.rst`、`共 2 个文件，失败 0 个` | 录屏；`docs/verify-output.txt` 第 12 条 |
| 5 | 终端 | `sh examples/batch_fragment.sh` | 两个片段输出、`共 2 个文件，失败 0 个` | 录屏；`docs/verify-output.txt` 第 13 条 |
| 6 | 终端 | `moon run examples/diagnostics` | `Document.messages: 3`，3 条诊断，`system-message nodes in body: 3` | 录屏；`docs/verify-output.txt` 第 14 条 |
| 7 | 终端 | `MOON_CLI=... python tests/diff.py` | `37 passed, 0 failed, 2 skipped, 39 total` | 录屏；`docs/verify-output.txt` 第 8 条 |
| 8 | 终端 | `moon run examples/fragment_api --target wasm-gc` | 三项输出正常 | 录屏；`docs/verify-output.txt` 第 15 条 |
| 9 | 浏览器 | 打开 `examples/output/hello.html` | 标题/行内标记/列表/代码块正常 | `docs/demo-browser-hello-0.3.0.png` |
| 10 | 浏览器 | 打开 CI run 页面（`50638421509`） | Success；wasm-gc 与 native 两 job 绿色通过 | `docs/demo-ci-run-0.3.0.png`；逐 step 见 `docs/ci-evidence.md` |

## 说明与限制

- 录屏为 **1 fps 采样**（每 0.6–0.9 秒抓取一帧终端窗口），由 PrintWindow 逐帧真实采集终端窗口内容，无剪辑、无合成；非整屏桌面录制，不包含浏览器操作过程；浏览器与 CI 页面由同一天的静态截图补充。
- 录制使用演示/录屏基线 `a4913d5`（第 47 条；仅包含对 `docs/ci-evidence.md`、`README.md` 的文档改动，相对 `50fcccc` 无 `src/`、`cmd/`、`tests/` 变更）。当前 HEAD `0601210`（第 62 条），其间提交仅 docs/README/CHANGELOG、不改 `src/`、`cmd/`、`tests/`；因此录屏仍对应同一功能/测试基线。
- 录屏脚本（供复核）：批处理顺序执行上表第 1–8 条命令，窗口标题 `MOONRST_0_3_0_DEMO`；在 2026-12-20 22:42–22:48 +08:00 本机实际运行。
- 重录要点（后续沿用）：先 `moon clean` 避免缓存瞬间结束；保留失败输出不剪辑；不把旧合成视频当作证据。
- 报名回执与赛事群截图仍未提供，需参赛者本人补交，见 `docs/enrollment-evidence.md`。
