# 演示脚本与现有视频文件范围

整理时间：2026-12-15（Asia/Shanghai）；补充官网截图证据：2026-12-17（Asia/Shanghai）。全部终端命令在仓库根目录执行；前置：MoonBit 工具链（`moon 0.1.20261104`）；`python tests/diff.py` 另需 docutils 0.23.1。

## 现有文件与实际覆盖范围

| 文件 | 状态 | 实际内容 / 证据范围 |
|---|---|---|
| `docs/demo-recording.mp4` | 当前真实窗口录屏（3 分 48 秒，1 fps 采样，无声，228 帧 × 1 秒） | 2026-12-13 录制，首帧 `git rev-parse HEAD` 为 `6a3817b0816c421efd48a3864d251c818d313338`。**仅覆盖终端命令段**：`moon test`、`sh examples/single.sh`、`sh examples/batch.sh`、`moon run examples/diagnostics`、`python tests/diff.py`。**未包含**浏览器打开 `examples/output/hello.html` 与 CI 页面两段。证据范围按终端命令段计。 |
| `docs/demo-synthetic-not-recording.mp4` | 旧版 4 分 10 秒合成视频（594,017 字节） | 按命令输出与页面截图**合成**的无声演示，**不是桌面录制**；仅作历史保留，不得作为“关键场景得到验证”的证据引用。 |
| `docs/demo-browser-hello.jpg` | 浏览器渲染截图（1000×750，2026-12-17） | 浏览器打开 `examples/output/hello.html` 的渲染结果（标题 Hello reStructuredText、行内标记、列表与代码块），对应第 7 行。 |
| `docs/demo-official-must-read.jpg` | 官网“参赛必读”栏目截图上段（519×835，2026-12-17） | 浏览器打开 <https://moonbitlang.github.io/OSC2026/index.html#requirements>，可见“注意事项”“参赛必读”“重要信息清单”及前两条。 |
| `docs/demo-official-must-read-2.jpg` | 官网“参赛必读”栏目截图下段（519×835，2026-12-17） | 同页面向下位置，可见“原创、移植…”“OSI 认可的开源许可证”“基础激励为 150 元启动支持 + 350 元完成支持”等条目；见 `docs/charter-discrepancies.md`。 |
| `docs/demo-ci-run.jpg` | GitHub Actions run 页面截图（2026-12-17） | 打开 <https://github.com/Xcsa-ee/moonrst/actions/runs/50069461530>（HEAD `2c4b41b`），Summary 显示 `Success`；页面/可访问性树显示 `check / build / test (wasm-gc)` 与 `build / test (native)` 两个 job 均 completed successfully；对应第 8 行。 |

当前 `README.md` 与 `docs/` 仅引用本表列出的两个实际 mp4 文件。

## 录屏实际覆盖的终端命令段（按录制顺序）

| 顺序 | 画面 | 命令 / 动作 | 预期 | 现有录屏是否覆盖 |
|---|---|---|---|---|
| 1 | 终端 | `git rev-parse HEAD` | 首帧显示 `6a3817b0816c421efd48a3864d251c818d313338`（0.2.2 代码基线） | 是 |
| 2 | 终端 | `moon test` | `Total tests: 135, passed: 135, failed: 0.` | 是 |
| 3 | 终端 | `sh examples/single.sh` | `OK: examples/output/hello.html` | 是 |
| 4 | 终端 | `sh examples/batch.sh` | `OK: hello.rst`、`OK: nested/tables.rst`、`共 2 个文件，失败 0 个` | 是 |
| 5 | 终端 | `moon run examples/diagnostics` | `Document.messages: 3`，3 条诊断与 3 个 system-message 节点 | 是 |
| 6 | 终端 | `export MOON_CLI="moon run cmd/rst2html --target wasm-gc --"`；`python tests/diff.py` | `29 passed, 0 failed, 2 skipped, 31 total` | 是 |
| 7 | 浏览器 | 打开 `examples/output/hello.html` | 标题、列表、表格、代码块正常渲染 | **是**（录屏未覆盖；静态截图见 `docs/demo-browser-hello.jpg`） |
| 8 | 浏览器 | 打开 CI run 页面 | `check / build / test (wasm-gc)` 与 `build / test (native)` 均 success，head SHA 与当前 HEAD 一致 | **是**（录屏未覆盖；静态截图见 `docs/demo-ci-run.jpg`，run `50069461530` / HEAD `2c4b41b`） |

## 结论与补拍说明

- `docs/demo-recording.mp4` 的证据范围明确限定为第 1–6 行终端命令段（历史基线 `6a3817b`）；第 7 行由 `docs/demo-browser-hello.jpg` 静态截图补充，第 8 行由 `docs/demo-ci-run.jpg` 静态截图补充（run `50069461530` / HEAD `2c4b41b`）；官网“参赛必读”栏目由 `docs/demo-official-must-read.jpg` 与 `docs/demo-official-must-read-2.jpg` 两张静态截图补充（2026-12-17）。
- **正式口径（2026-12-17）**：现有演示证据以上述录屏（仅终端第 1–6 行）+ 第 7–8 行静态截图为准，不再把“等待补拍”作为未完成前提；如需现场演示，按本表执行，并明确终端录屏不包含第 7–8 行。
- 录制要点（后续可选补拍沿用）：终端字号调到 18pt 以上；先 `moon clean` 再录，避免缓存让命令瞬间结束；不要剪辑掉失败输出；若 `moon update` 出现 `os error 5`，按 README 安装节的说明处理并保留画面。
