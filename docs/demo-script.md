# 演示脚本、证据范围与时间点

整理时间：2026-12-15（Asia/Shanghai）；补充官网截图：2026-12-17；2026-12-19 按 0.3.0 验收要求复核范围、移出旧合成视频引用并如实登记未重录项。

全部终端命令在仓库根目录执行；前置：MoonBit 工具链（`moon 0.1.20261104`）；`python tests/diff.py` 另需 docutils 0.23.1。需固定日期的对拍/演示可设置 `MOONRST_TODAY=2026-12-19`（CLI 可复现钩子；`tests/diff.py` 自动设置）。

## 当前证据文件与实际覆盖范围

| 文件 | 时间 / 状态 | 实际内容 / 证据范围 |
|---|---|---|
| `docs/demo-recording.mp4` | 2026-12-13 录制（3 分 48 秒，1 fps，无声，228 帧） | **历史基线 `6a3817b`（0.2.2，135 测试，31 fixture）**。首帧 `git rev-parse HEAD` 为 `6a3817b0816c421efd48a3864d251c818d313338`。仅覆盖终端命令段：`moon test`、`sh examples/single.sh`、`sh examples/batch.sh`、`moon run examples/diagnostics`、`python tests/diff.py`；**未包含** `sh examples/batch_fragment.sh`、浏览器打开 `examples/output/hello.html`、CI run 页面。不得把该录屏当作当前 0.3.0 HEAD（`50fcccc`）的完整演示。 |
| `docs/demo-browser-hello.jpg` | 2026-12-17 静态截图（1000×750） | 浏览器打开 `examples/output/hello.html` 的渲染结果；属于旧静态截图，未在 2026-12-19 当前 HEAD 下重新截取。 |
| `docs/demo-ci-run.jpg` | 2026-12-17 静态截图 | 对应 run `50069461530` / HEAD `2c4b41b`（0.2.2 时期），**不是当前 run**；当前 run `50504372173` / `50fcccc` 的逐 job/step 证据以 `docs/ci-evidence.md` 的 API 原文为准。 |
| `docs/demo-official-must-read.jpg` | 2026-12-17 静态截图（519×835） | 官网 OSC2026“参赛必读/重要信息清单”栏目的上段；仅作章程/官网口径对照，见 `docs/charter-discrepancies.md`。 |
| `docs/demo-official-must-read-2.jpg` | 2026-12-17 静态截图（519×835） | 同栏目下段（含“基础激励为 150 元启动支持 + 350 元完成支持”）；口径差异仍需赛事组确认。 |

`docs/demo-synthetic-not-recording.mp4`（旧 4 分 10 秒合成视频）已**移出 README 与验收证据引用**；它不是桌面录制，不作为“关键场景得到验证”的证据。未获删除确认，因此文件暂保留在原路径作为历史归档，不参与任何结论。

## 当前 0.3.0 代码基线（50fcccc）操作路径与现有证据

2026-12-20 19:12:42 +08:00 在全新目录/无缓存环境（`<fresh-repo>` + 空 `<fresh-home>`，见 `docs/verify-output.txt`）实际执行的命令与结果如下；这些是**文本原始输出记录**（`docs/verify-output.txt`），不是新录屏：

| 顺序 | 画面 | 命令 / 动作 | 当前结果（0.3.0 / 50fcccc） | 当前证据指针 |
|---|---|---|---|---|
| 1 | 终端 | `git rev-parse HEAD` | `50fcccca42bcca62aa3dfab691258021bdd2bc4d`（0.3.0 验证基线，第 43 条提交；历史录屏首帧为 6a3817b） | `docs/verify-output.txt` 头部；录屏仅为旧 6a3817b |
| 2 | 终端 | `moon test` | `Total tests: 150, passed: 150, failed: 0.` | `docs/verify-output.txt` 第 7 条；`docs/ci-evidence.md` 50fcccc run |
| 3 | 终端 | `sh examples/single.sh` | `OK: examples/output/hello.html` | `docs/verify-output.txt` 第 11 条 |
| 4 | 终端 | `sh examples/batch.sh` | `OK: hello.rst`、`OK: nested/tables.rst`、`共 2 个文件，失败 0 个` | `docs/verify-output.txt` 第 12 条 |
| 5 | 终端 | `sh examples/batch_fragment.sh` | 两个片段输出、`共 2 个文件，失败 0 个` | `docs/verify-output.txt` 第 13 条；旧录屏未覆盖 |
| 6 | 终端 | `moon run examples/diagnostics` | `Document.messages: 3`，第 2 条为 `include` 缺失文件诊断 `cannot read "nope.rst"` | `docs/verify-output.txt` 第 14 条；旧录屏是旧诊断文案 |
| 7 | 终端 | `export MOON_CLI=...`；`python tests/diff.py` | `37 passed, 0 failed, 2 skipped, 39 total`（2 个 skip 原因见脚本与差异清单） | `docs/verify-output.txt` 第 8 条；旧录屏为 29/2/31 |
| 8 | 终端 | `moon run examples/fragment_api --target wasm-gc` | 三项输出正常 | `docs/verify-output.txt` 第 15 条 |
| 9 | 浏览器 | 打开 `examples/output/hello.html` | 旧静态截图仍为 `docs/demo-browser-hello.jpg`（2026-12-17）；当前 HEAD 下未重新截图 | 旧截图仅历史；未重拍 |
| 10 | 浏览器 | 打开最新 CI run 页面 | 代码基线 run `50504372173`（`50fcccc`）、发布准备 run `50618297818`（`dc7efbc`）与证据收尾 run `50618649211`（`628cab9`）均双 job success，逐 step 见 `docs/ci-evidence.md`；当前 HEAD 下未重新截图 | API 文本证据 `docs/ci-evidence.md`；截图未更新 |

## 未完成项（如实说明，不写“已通过”）

1. **未在干净环境按当前 HEAD 重录完整视频**：本执行环境没有可用的桌面录屏链路（无 ffmpeg，且浏览器/截屏自动化未获授权），因此没有生成新的 `mp4`。`docs/demo-recording.mp4` 仍是 `6a3817b` 的历史录屏，范围仅旧终端第 1–6 行；不能据此声称当前 HEAD 的完整操作路径已录屏通过。
2. **未重拍浏览器与 CI 页面截图**：`docs/demo-browser-hello.jpg`、`docs/demo-ci-run.jpg` 仍是 2026-12-17 旧图；当前 CI 结果以 `docs/ci-evidence.md` 的 GitHub API 原文（run `50504372173` 逐 job/step）为准。
3. **重录脚本（供有图形环境的验收者补录，顺序与时间点）**：
   - 00:00 终端：`git rev-parse HEAD`（当前应为验收时 HEAD；0.3.0 验证基线为 `50fcccc`）
   - 随后：`moon test` → `sh examples/single.sh` → `sh examples/batch.sh` → `sh examples/batch_fragment.sh` → `moon run examples/diagnostics` → `python tests/diff.py`
   - 浏览器：打开 `examples/output/hello.html`（应显示 Hello reStructuredText、列表/表格/代码块）
   - 浏览器：打开最新 CI run 页面（应与当前 HEAD SHA 一致、双 job success）
   - 录制要点：终端字号 18pt 以上；先 `moon clean`；保留失败输出不剪辑；不把旧合成视频当作证据。
4. **报名回执与赛事群截图**仍未提供，需参赛者本人补交，见 `docs/enrollment-evidence.md`。
