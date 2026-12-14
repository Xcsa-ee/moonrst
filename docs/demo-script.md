# 演示脚本（3–5 分钟）

用于现场演示或录屏，全部命令均在仓库根目录执行。前置：MoonBit 工具链（`moon 0.1.20261104`）；`python tests/diff.py` 另需 docutils 0.23.1。

| 时间 | 画面 | 命令 / 动作 | 预期 |
|---|---|---|---|
| 0:00–0:20 | 终端 | `git rev-parse HEAD`；`git log -1 --format="%H %ad %s" --date=iso` | 显示 HEAD SHA 与提交信息 |
| 0:20–0:50 | 终端 | `moon test` | `Total tests: 135, passed: 135, failed: 0.` |
| 0:50–1:20 | 终端 | `sh examples/single.sh` | `OK: examples/output/hello.html` |
| 1:20–1:50 | 终端 | `sh examples/batch.sh` | `OK: hello.rst`、`OK: nested/tables.rst`、`共 2 个文件，失败 0 个` |
| 1:50–2:20 | 浏览器 | 打开 `examples/output/hello.html` | 标题、列表、表格、代码块正常渲染 |
| 2:20–3:00 | 终端 | `moon run examples/diagnostics` | `Document.messages: 3`，3 条诊断与 3 个 system-message 节点 |
| 3:00–3:40 | 终端 | `export MOON_CLI="moon run cmd/rst2html --target wasm-gc --"`；`python tests/diff.py` | `29 passed, 0 failed, 2 skipped, 31 total` |
| 3:40–4:00 | 浏览器 | 打开 CI run 页面 | `check / build / test (wasm-gc)` 与 `build / test (native)` 均 success，head SHA 与 `git rev-parse HEAD` 一致 |

录制要点：终端字号调到 18pt 以上；先 `moon clean` 再录，避免缓存让命令瞬间结束；不要剪辑掉失败输出；若 `moon update` 出现 `os error 5`，按 README 安装节的说明处理并保留画面。

`docs/demo-recording.mp4` 是 2026-12-13 按本脚本在独立终端窗口采集的真实屏幕录制（3 分 48 秒，1 fps，未剪辑）。**为什么是 1 fps**：采集脚本 `winrec.py` 用 Windows GDI `PrintWindow` 每秒调用一次抓取窗口像素并保存一帧，共 228 帧（mp4 `stts` 记录 228 帧 × 1 秒 = 228 秒），再由 ffmpeg 编码；因此 1 fps 是采集端原始采样率，不是从高帧率视频抽帧，也不是剪辑或拼接。第一帧显示 `git rev-parse HEAD` 的 `6a3817b`，随后覆盖 `moon test`、`sh examples/single.sh`、`sh examples/batch.sh`、`moon run examples/diagnostics`、`python tests/diff.py` 五条命令及退出码，结尾停在 `29 passed, 0 failed, 2 skipped, 31 total`。该录制不含浏览器打开 HTML 的段落（第 11 行）与 CI 页面段落（第 14 行），这两段可按脚本现场演示。

旧文件 `docs/demo-synthetic-not-recording.mp4` 是早前按命令输出与页面截图合成的无声演示，**不是桌面录制**，文件名已显式标注，仅作历史保留。