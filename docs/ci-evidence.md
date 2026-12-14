# CI 证据（0.2.2，代码基线 6a3817b；文档基线 926bc4f）

取证时间：2026-12-13（Asia/Shanghai）；2026-12-14（Asia/Shanghai）复核 API 返回值与本文一致。数据源为 GitHub REST API 匿名请求，仓库 `private: false`、默认分支 `master`：

- 运行列表：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs?per_page=5>
- 本次 run：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/48989562632>
- 逐 job/step：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/48989562632/jobs>

## 结论

- run id：`48989562632`
- head_sha：`6a3817b0816c421efd48a3864d251c818d313338`（与取证时 `git rev-parse HEAD`、master HEAD 一致）
- status / conclusion：`completed` / `success`
- created_at：`2026-12-12T15:08:23Z`
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/48989562632>

运行列表同一页还返回 `48985902696`（head `3e01b40`，0.2.2 发布提交，同样 success）。该 run 是上一个提交的记录，本文件不再作为当前证据；两处并存的原因是发布提交与验收文档 PR 合并后各触发一次 CI。申报书、README、本文件统一引用与代码基线一致的 `48989562632`（取证时 master 为 `6a3817b`）。

**口径说明**：本文件本身若随文档提交进入仓库，会再次改变 master HEAD；因此这里固定引用**代码基线** `6a3817b` 的 run。文档提交只改材料，不改变构建与测试结果；其自身 run 可在运行列表按最新 head 核对。

## 后续文档提交的运行

2026-12-13 同一轮文档提交共 4 条（`e5f316b`、`784c863`、`ee2d24f`、`926bc4f`），均只改文档，不改代码。GitHub API 运行列表：

| 文档提交 | run id | 结论 |
|---|---|---|
| `e5f316b` | 无 | API 按 head_sha 查询 `total_count=0`，无对应 run |
| `784c863` | [49074003779](https://github.com/Xcsa-ee/moonrst/actions/runs/49074003779) | `build / test (native)` success；`check / build / test (wasm-gc)` failure（`moon fmt/check/build/test` 均 success，失败的是第 10 步 `no local absolute paths`） |
| `ee2d24f` | [49074113800](https://github.com/Xcsa-ee/moonrst/actions/runs/49074113800) | 两个 job 均 success，失败 step 为空 |
| `926bc4f`（本次记录时 HEAD） | [49074216434](https://github.com/Xcsa-ee/moonrst/actions/runs/49074216434) | 两个 job 均 success |

`784c863` 失败原因：上一提交 `e5f316b` 在 `docs/publish-evidence.md`、`docs/verify-output.txt` 写入了本机用户目录与仓库盘符的绝对路径，被 CI 的 `no local absolute paths` 步骤拦截；`ee2d24f` 将两处替换为 `%TEMP%` 与 `<repo>` 后通过。该失败是文档内容合规问题，`moon check`/`build`/`test` 在失败 run 中仍为 success。`926bc4f` 的 run `49074216434` 的 `head_sha` 是文档提交而非代码基线，故不替换上文的代码证据，只证明文档改动没有破坏构建。

**独立复核**：2026-12-14 通过浏览器上下文匿名请求 GitHub REST API 复核：run `48989562632` 的 `head_sha=6a3817b0816c421efd48a3864d251c818d313338`、`status=completed`、`conclusion=success`，两个 job 均 `completed/success`、无失败 step；与本文一致。

## Job：`check / build / test (wasm-gc)` — success

job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/48989562632/job/150680729297>

| # | step | conclusion |
|---|---|---|
| 1 | Set up job | success |
| 2 | Run actions/checkout@v4 | success |
| 3 | Install MoonBit | success |
| 4 | moon version | success |
| 5 | moon update | success |
| 6 | moon fmt --check | success |
| 7 | moon check --deny-warn | success |
| 8 | moon build | success |
| 9 | moon test | success |
| 10 | no local absolute paths | success |
| 20 | Post Run actions/checkout@v4 | success |
| 21 | Complete job | success |

## Job：`build / test (native)` — success

job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/48989562632/job/150680729543>

| # | step | conclusion |
|---|---|---|
| 1 | Set up job | success |
| 2 | Run actions/checkout@v4 | success |
| 3 | Install MoonBit | success |
| 4 | moon update | success |
| 5 | moon build (native) | success |
| 6 | moon test (native) | success |
| 12 | Post Run actions/checkout@v4 | success |
| 13 | Complete job | success |

## 仓库公开性

`GET https://api.github.com/repos/Xcsa-ee/moonrst` 返回 `"private": false`、`"default_branch": "master"`。未登录浏览器可直接打开仓库与上述 run 页面。