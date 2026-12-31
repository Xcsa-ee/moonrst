# 演示脚本、证据范围与时间点

> **口径提示（2026-12-31）**：本文为演示与历史证据说明，文中 150/154 单测、39 fixture、旧 run 等均为录制当时快照；当前数字与 CI 口径以 README / CHANGELOG / [docs/status-2026-12-31.md](status-2026-12-31.md) 为准。

> **2026-12-28 状态：五条命令真实窗口录屏主演示已完成（代码基线 `311db21`）。** 主视频 `docs/demo-recording-311db21-full.mp4`（录制于 2026-12-28 18:50:51–18:51:32 +08:00，首帧显示 `git rev-parse HEAD` 输出 `311db21700e838c19217887ece87d03b2be39e5e`，同一窗口依次执行 `moon test`、`sh examples/single.sh`、`sh examples/batch.sh`、`moon run examples/diagnostics`、`python tests/diff.py` 并显示每条 `[exit=0]`；PrintWindow 0.30 秒间隔逐帧真实采集，3.33 fps，未剪辑未合成，未跳命令）。三个场景演示视频（`docs/demo-recording-3b1b238-scenario-1..3.mp4`，代码基线 `3b1b238`）为补充；历史 `docs/demo-recording-0.3.0.mp4` 仅作历史存档保留。**2026-12-31（0.3.3）起主视频与三个历史录屏已移出工作树以减小仓库/发布包体积，见下方「历史证据文件」一节的取回命令。**

## 主演示：五条命令真实窗口录屏（2026-12-28，代码基线 `311db21`）

| 项目 | 内容 |
|---|---|
| 视频 | `docs/demo-recording-311db21-full.mp4`（H.264/yuv420p，1498×770，33.90 s，113 帧，3.33 fps，无音轨） |
| SHA-256 | `98b9b454309da5f7c38d28c862fe82bfe281be03b3f10dd3e22b1105e5d9dade` |
| 录制时间 | 2026-12-28 18:50:51–18:51:32 +08:00 |
| 首帧 HEAD | `git rev-parse HEAD` 输出 `311db21700e838c19217887ece87d03b2be39e5e`（录制时本地 HEAD；CI run `52278861908` 的 head_sha 与此相同） |
| 采集方式 | 可见 Windows 控制台（标题 `MOONRST_FULL_DEMO`）；`PrintWindow` 固定 0.30 秒间隔抓取窗口真实像素（窗口 1499×770，3.33 fps，无丢帧/裁剪/重排），113 帧按原顺序用 ffmpeg 编码；不剪辑、不合成、不加字幕；不是 30 fps 连续桌面录屏 |
| 命令与结果 | ① `moon test` → `Total tests: 154, passed: 154, failed: 0.`，`[exit=0]`；② `sh examples/single.sh` → `rst2html examples/samples/hello.rst -> examples/output/hello.html (target=wasm-gc)`、`OK: examples/output/hello.html`，`[exit=0]`；③ `sh examples/batch.sh` → `OK: hello.rst`、`OK: nested/tables.rst`、`共 2 个文件，失败 0 个`，`[exit=0]`；④ `moon run examples/diagnostics` → `Document.messages: 3` + 3 条诊断原文 + `system-message nodes in body: 3` + `body contains <table>: false`，`[exit=0]`；⑤ `python tests/diff.py` → 全部 PASS/SKIP 行及 `37 passed, 0 failed, 2 skipped, 39 total`，`[exit=0]` |
| 配套文本证据 | 同一组命令（及 `moon clean`、fmt/check/build/cli_test/engineering_check）的 2026-12-28 原始输出见 `docs/verify-output.txt` 首节 |

录制批处理先打印 `git rev-parse HEAD` 并等待采集开始、再依次执行上述五条命令；帧与 `full_manifest.json` 保存在仓库外 `.demo-work/`（未纳入 Git）。录制后新增的提交仅改文档/录屏文件，`src/`、`cmd/`、`tests/`、`moon.mod` 未变。旧合成视频 `docs/demo-synthetic-not-recording.mp4` 为**合成、非录制**，已移出证据引用。

## 补充：三个场景演示视频（代码基线 `3b1b238`，2026-12-28 录制）

全部命令在仓库根目录执行；前置：MoonBit 工具链 `moon 0.1.20261104 (940aa18 2026-11-04)`、Git for Windows 的 `sh`（录制批处理临时把 Git 的 `bin` 目录加入 PATH，仅用于本次采集）。录制环境：Windows 可见控制台窗口（标题 `MOONRST_SCENARIO_1..3`），按 0.65 秒间隔用 `PrintWindow` 逐帧采集窗口内容（1499×770，1.538 fps，无丢帧、无裁剪、无重排），用 ffmpeg 将全部帧按原顺序编码为 H.264 MP4（1498×770，yuv420p，无音轨）；未剪辑、未合成、未用旧版冒充。逐帧 PNG 与录制清单保存在仓库外工作区 `.demo-work/`（未纳入 Git）。

| 场景 | 视频 | 首帧 HEAD（commit SHA） | 录制时间（+08:00） | 入口命令（与 README 场景表逐字一致） | 末帧结果 | 帧数 / 时长 | SHA-256 |
|---|---|---|---|---|---|---|---|
| 1 静态文档站生成 | `docs/demo-recording-3b1b238-scenario-1.mp4` | `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8` | 2026-12-28 18:33:07–18:33:18 | `sh examples/scenario_1/run.sh` | `scenario_1: 2 fragment(s) generated, failed 0; python/docutils not invoked`、`[exit=0]` | 14 帧 / 8.45 s | `3aaa5347f38d6e3f400746865cee261154d5c42ce9a5be200899d77a80466934` |
| 2 流水线批量转换 | `docs/demo-recording-3b1b238-scenario-2.mp4` | `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8` | 2026-12-28 18:34:14–18:34:26 | `sh examples/scenario_2/run.sh` | 批量 2 文件失败 0、单文件 `-o` 成功、读失败 `exit=1`、写失败 `exit=1`、`[exit=0]` | 16 帧 / 9.75 s | `016433b43714e9281e70edabae9f19fcaa524c77b79deb401c3c3c368f43bcb3` |
| 3 应用内即时渲染 | `docs/demo-recording-3b1b238-scenario-3.mp4` | `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8` | 2026-12-28 18:34:02–18:34:12 | `sh examples/scenario_3/run.sh` | fragment 无 `<!DOCTYPE html>`、合法文档 `messages=0`、坏文档 `messages=1` 且 `system-message=true`、`[exit=0]` | 13 帧 / 7.80 s | `d60730555ee0b0d1e5202a4042aa29ab4fd8f0a8be6db1cf5dc3e8f45ff8cf95` |

说明：录制时工作区干净（场景 1 首帧可见 `git status --short` 为空）；视频内显示的是命令输出，与 `docs/scenario-run-output.txt` 的 2026-12-25 文本复跑一致。仓库外的录制批处理先打印 `git rev-parse HEAD` 再调用同一入口命令，不修改任何源码或测试。

整理时间：2026-12-15（Asia/Shanghai）；补充官网截图：2026-12-17；2026-12-19 复核 0.3.0 范围；**2026-12-20 22:48 +08:00 按演示/录屏基线 `a4913d5` 重录终端视频并重拍浏览器/CI 截图（历史基线，非当前 HEAD）**。

全部终端命令在仓库根目录执行；前置：MoonBit 工具链（`moon 0.1.20261104`）；`python tests/diff.py` 另需 docutils 0.23.1。需固定日期的对拍/演示可设置 `MOONRST_TODAY=2026-12-19`（CLI 可复现钩子；`tests/diff.py` 自动设置）。

## 代码路径核对（2026-12-22）

`git diff --name-only a4913d5..HEAD` 实际输出：`CHANGELOG.md README.md THIRD_PARTY_NOTICES.md docs/acceptance-rectification-2026-12-22.md docs/charter-discrepancies.md docs/ci-evidence.md docs/demo-browser-hello-0.3.0.png docs/demo-ci-run-0.3.0.png docs/demo-recording-0.3.0.mp4 docs/demo-script.md docs/enrollment-evidence.md docs/publish-evidence.md docs/reverify-2026-12-22.txt docs/verification-capability.md docs/verify-output.txt`（`git diff --name-only a4913d5..HEAD -- src cmd tests` 为空）。这些文件均为文档/证据/演示文件，无 `src/`、`cmd/`、`tests/` 代码路径变化。

录屏首帧 `git rev-parse HEAD` 输出为 `a4913d5bcdbe7d0719515853a659816e38b76f53`（演示/录屏基线，第 47 条）；本轮开始时当前 HEAD 为 `0601210d1562afaef47f916d4c88cc52694a2b38`（第 62 条）；从 `a4913d5` 到 `0601210` 以及本轮追加的验收整改文档提交，均不改 `src/`、`cmd/`、`tests/`（见上方实际 diff 输出）。因此录屏仍是同一代码/测试树的实际终端操作记录；本轮未重录、未替换 `docs/demo-recording-0.3.0.mp4`，不剪辑、不合成。

## 历史证据文件（2026-12-20 重录/重拍；演示/录屏基线 `a4913d5`（第 47 条），当时 HEAD `0601210`（第 62 条），其间提交仅 docs/README/CHANGELOG、不改 `src/`、`cmd/`、`tests/`）

> **2026-12-31（0.3.3）：下列历史大录屏已从工作树移除**（仓库与发布包体积从约 4.1 MiB 起算的文档资产中剔除），只保留三个场景的小体积补充录屏。取回方式（任一历史提交都在，未改写历史）：
>
> ```bash
> git show v0.3.2:docs/demo-recording-311db21-full.mp4 > demo-recording-311db21-full.mp4
> git show v0.3.2:docs/demo-recording-0.3.0.mp4 > demo-recording-0.3.0.mp4
> git show v0.3.2:docs/demo-recording.mp4 > demo-recording.mp4
> git show v0.3.2:docs/demo-synthetic-not-recording.mp4 > demo-synthetic-not-recording.mp4
> ```
>
> 下表中的时间、分辨率、内容描述与实测输出仍为当时快照，未改动。

| 文件 | 时间 / 录制方式 | 实际内容 / 证据范围 |
|---|---|---|
| `docs/demo-recording-0.3.0.mp4` | 2026-12-20 22:48 +08:00；991×518，70 帧 × 1 fps，PrintWindow 逐帧采集，无剪辑、无声 | **演示/录屏基线 `a4913d5bcdbe7d0719515853a659816e38b76f53`（第 47 条）；当前 HEAD `0601210`（第 62 条），其间提交仅 docs/README/CHANGELOG、不改 `src/`、`cmd/`、`tests/`**。首帧标题显示 `git rev-parse HEAD` 输出；随后依次执行并显示：`moon test --target wasm-gc`（`Total tests: 150, passed: 150, failed: 0.`）、`sh examples/single.sh`（`OK: examples/output/hello.html`）、`sh examples/batch.sh`（2 文件、失败 0）、`sh examples/batch_fragment.sh`（2 文件、失败 0）、`moon run examples/diagnostics`（`Document.messages: 3`、3 条诊断、`system-message nodes in body: 3`）、`python tests/diff.py`（`37 passed, 0 failed, 2 skipped, 39 total`，含 2 条 SKIP 原因显示）、`moon run examples/fragment_api --target wasm-gc`。覆盖：终端命令 1–8；不含浏览器与 CI 页面。 |
| `docs/demo-browser-hello-0.3.0.png` | 2026-12-20（Edge 通过 CDP 截图，1256×808） | 浏览器打开 `examples/output/hello.html` 的实际渲染：标题 "Hello reStructuredText"、行内标记、列表、代码块；对应场景 3 的浏览器预览。 |
| `docs/demo-ci-run-0.3.0.png` | 2026-12-20（Edge 打开 GitHub Actions 页面截图，1256×808） | 演示基线 `a4913d5` 的 run `50638421509` / head `a4913d5`，页面显示 **Success**、`check / build / test (wasm-gc)` 与 `build / test (native)` 两个 job 均绿色通过；当前 HEAD `0601210` 的 run `51062734975` 双 job success，历史 `a14741b` 的 run `50643402465` 亦通过，逐 job/step 文本见 `docs/ci-evidence.md`。 |
| `docs/demo-official-must-read.jpg` / `-2.jpg` | 2026-12-17 静态截图（519×835） | 官网 OSC2026“参赛必读/重要信息清单”栏目上下段；用于章程/官网口径对照，见 `docs/charter-discrepancies.md`。 |

**历史材料（仅存档，不作当前证据；2026-12-31 已全部移出工作树，可用上方取回命令恢复）**：`docs/demo-recording.mp4`（2026-12-13，基线 `6a3817b`，135 测试、31 fixture，旧终端第 1–6 行）；`docs/demo-browser-hello.jpg`、`docs/demo-ci-run.jpg`（2026-12-17，基线 `2c4b41b`）；`docs/demo-synthetic-not-recording.mp4`（旧合成视频，**合成、非录制**，早已移出 README 与验收证据引用；0.3.3 随同批历史大录屏一并移出工作树）。

## 历史演示/录屏基线 `a4913d5` 操作路径（按录屏时间顺序）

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
- 报名回执与赛事群截图：按 2026-12-28 验收指南，审核通过的选手验收前无需提交表格或凭证，该项已关闭（见 `docs/enrollment-evidence.md`）。
