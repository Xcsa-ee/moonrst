# CI 证据（0.2.2，master 6a3817b）

取证时间：2026-12-13（Asia/Shanghai）。数据源为 GitHub REST API 匿名请求，仓库 `private: false`、默认分支 `master`：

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

2026-12-13 的文档提交 `ee2d24f` 触发 run `49074113800`，`check / build / test (wasm-gc)` 与 `build / test (native)` 均 success，失败 step 为空：<https://github.com/Xcsa-ee/moonrst/actions/runs/49074113800>。该 run 的 `head_sha` 是文档提交而非代码基线，故不替换上文的代码证据，只证明文档改动没有破坏构建。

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