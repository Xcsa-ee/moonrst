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

本仓库附带的 `docs/demo.mp4` 是按上述命令的真实输出与生成页面截图合成的无声演示（非桌面录制），用于无法现场演示时快速核对；真人讲解版可按本脚本重录。