# CI 证据（代码基线 6a3817b；PR #4 合并 266f7d5；PR #6 合并 bc181b5；当前验证 HEAD a26abc4）

取证时间：2026-12-13（Asia/Shanghai）；2026-12-14、2026-12-15 复核；2026-12-17 通过 GitHub REST API 与 `gh api` 多次复核。数据源为 GitHub REST API，仓库 `private: false`、默认分支 `master`：

- 仓库：<https://api.github.com/repos/Xcsa-ee/moonrst>
- 提交列表：<https://api.github.com/repos/Xcsa-ee/moonrst/commits?per_page=100>
- 运行列表：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs?per_page=10>
- 当前验证 HEAD 最新 run：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/50066548376>
- 当前验证 HEAD 最新 run 的 job/step：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/50066548376/jobs>

## 基线与提交数（2026-12-17 复核）

| 基线 | SHA | 提交数（`git rev-list --count`） | 说明 |
|---|---|---:|---|
| 0.2.2 发布提交 | `3e01b40` | 21 | mooncakes 0.2.2 发布时间 2026-12-12T14:31:45Z |
| 0.2.2 代码基线（验收文档 PR #3 合并） | `6a3817b` | 22 | `src/`、`cmd/`、`tests/` 的最终代码状态 |
| 文档基线 | `926bc4f` | 26 | 2026-12-13 文档提交（`e5f316b`、`784c863`、`ee2d24f`、`926bc4f`） |
| PR #4 合并 HEAD | `266f7d5` | 30 | 2026-12-17；验收证据与新样例合并 |
| PR #6 合并 HEAD | `bc181b5` | 33 | 2026-12-17；官网“参赛必读”截图、PowerShell 验证输出合并 |
| 后续文档提交 | `7538e0a` | 34 | 2026-12-17；CI run 截图与 bc181b5 验证证据同步 |
| 当前验证 HEAD | `a26abc4` | 35 | 2026-12-17；记录 7538e0a 的 CI run；`git diff --name-only 6a3817b..a26abc4` 无 `src/`、`cmd/` 代码与 `tests/fixtures/` 变更 |

`git log --date=short --pretty=format:%ad` 实测本地（+0800）分布：12-06 14 条、12-07 3 条、12-08 3 条、12-12 2 条、12-13 4 条、12-14 3 条、12-17 6 条，合计 35 条。按 UTC 日期换算：首两条 `2026-12-06T00:23:26+08:00`、`2026-12-06T00:27:41+08:00` 落在 `2026-12-05T16:xxZ`，UTC 分布为 12-05 2 条、12-06 12 条、12-07 3 条、12-08 3 条、12-12 2 条、12-13 4 条、12-14 3 条、12-17 6 条。仓库 API `created_at=2026-12-05T16:22:38Z`。

## 当前验证 HEAD（a26abc4）CI run

- run id：`50066548376`
- head_sha：`a26abc48422e2b2cdf8f87a46fef9e752e76b530`（与 2026-12-17 `git rev-parse HEAD` 一致）
- event / name：`push` / `ci`
- status / conclusion：`completed` / `success`
- created_at：`2026-12-17T13:41:40Z`
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/50066548376>
- 页面截图：`docs/demo-ci-run.jpg`（2026-12-17，Summary 显示 Success，两个 job 均 completed successfully）

### Job：`check / build / test (wasm-gc)` — completed/success

job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/50066548376/job/154350677471>

| # | step | conclusion |
|---|---|---|
| 1 | Set up job | completed/success |
| 2 | Run actions/checkout@v4 | completed/success |
| 3 | Install MoonBit | completed/success |
| 4 | moon version | completed/success |
| 5 | moon update | completed/success |
| 6 | moon fmt --check | completed/success |
| 7 | moon check --deny-warn | completed/success |
| 8 | moon build | completed/success |
| 9 | moon test | completed/success |
| 10 | no local absolute paths | completed/success |
| 20 | Post Run actions/checkout@v4 | completed/success |
| 21 | Complete job | completed/success |

### Job：`build / test (native)` — completed/success

job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/50066548376/job/154350676856>

| # | step | conclusion |
|---|---|---|
| 1 | Set up job | completed/success |
| 2 | Run actions/checkout@v4 | completed/success |
| 3 | Install MoonBit | completed/success |
| 4 | moon update | completed/success |
| 5 | moon build (native) | completed/success |
| 6 | moon test (native) | completed/success |
| 12 | Post Run actions/checkout@v4 | completed/success |
| 13 | Complete job | completed/success |

## 运行列表（2026-12-17 `actions/runs` API 摘要）

| run id | head_sha | branch / event | conclusion | created_at | html_url |
|---|---|---|---|---|---|
| `50066548376` | `a26abc4` | master / push | completed/success | `2026-12-17T13:41:40Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50066548376> |
| `50065456897` | `7538e0a` | master / push | completed/success | `2026-12-17T13:36:01Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50065456897> |
| `50060658296` | `bc181b5` | master / push | completed/success | `2026-12-17T13:10:51Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50060658296> |
| `50060652606` | `b7b362b` | docs/acceptance-evidence-3 / pull_request | completed/success | `2026-12-17T13:10:50Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50060652606> |
| `50060634399` | `b7b362b` | docs/acceptance-evidence-3 / push | completed/success | `2026-12-17T13:10:43Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50060634399> |
| `50056164266` | `3ea9dc5` | master / push | completed/success | `2026-12-17T12:46:30Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50056164266> |
| `50055974084` | `79a0960` | master / push | completed/success | `2026-12-17T12:45:27Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50055974084> |
| `50054704985` | `266f7d5` | master / push | completed/success | `2026-12-17T12:38:27Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50054704985> |
| `50054548507` | `918d0e8` | docs/acceptance-evidence-2 / pull_request | completed/success | `2026-12-17T12:37:35Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50054548507> |
| `50054518419` | `918d0e8` | docs/acceptance-evidence-2 / push | completed/success | `2026-12-17T12:37:25Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50054518419> |
| `49323571214` | `43b0749` | master / push | completed/success | `2026-12-14T15:35:13Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/49323571214> |
| `49323480537` | `7aea8d3` | master / push | completed/success | `2026-12-14T15:34:49Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/49323480537> |
| `49323282744` | `0e8f7dc` | master / push | completed/success | `2026-12-14T15:33:55Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/49323282744> |
| `49074216434` | `926bc4f` | master / push | completed/success | `2026-12-13T05:57:54Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/49074216434> |
| `49074113800` | `ee2d24f` | master / push | completed/success | `2026-12-13T05:56:35Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/49074113800> |
| `49074003779` | `784c863` | master / push | completed/failure | `2026-12-13T05:55:13Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/49074003779> |
| `48989562632` | `6a3817b` | master / push | completed/success | `2026-12-12T15:08:23Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/48989562632> |
| `48989504977` | `06e1234` | master / push | completed/success | `2026-12-12T15:07:48Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/48989504977> |
| `48989454213` | `06e1234` | master / push | completed/success | `2026-12-12T15:07:18Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/48989454213> |
| `48985902696` | `3e01b40` | master / push | completed/success | `2026-12-12T14:31:19Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/48985902696> |

## 代码基线 run `48989562632` 记录（保留）

- head_sha：`6a3817b0816c421efd48a3864d251c818d313338`
- status / conclusion：`completed` / `success`
- created_at：`2026-12-12T15:08:23Z`
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/48989562632>
- job `check / build / test (wasm-gc)`：<https://github.com/Xcsa-ee/moonrst/actions/runs/48989562632/job/150680729297>，steps 1–10 全部 success（`moon fmt --check`、`moon check --deny-warn`、`moon build`、`moon test`、`no local absolute paths`）。
- job `build / test (native)`：<https://github.com/Xcsa-ee/moonrst/actions/runs/48989562632/job/150680729543>，steps 1–6 全部 success（`moon build (native)`、`moon test (native)`）。

## 文档提交 run 记录与失败说明

2026-12-13 的 4 条文档提交（`e5f316b`、`784c863`、`ee2d24f`、`926bc4f`）仅改文档，不改代码。`784c863` 的 run `49074003779` 失败原因：前一提交 `e5f316b` 在 `docs/publish-evidence.md`、`docs/verify-output.txt` 写入了本机用户目录与仓库盘符的绝对路径，被 CI 的 `no local absolute paths` 步骤拦截；`ee2d24f` 将两处替换为 `%TEMP%` 与 `<repo>` 后，run `49074113800` 通过。该失败是文档内容合规问题，`moon check`/`build`/`test` 在失败 run 中仍为 success。

2026-12-14 的 3 条文档提交（`0e8f7dc`、`7aea8d3`、`43b0749`）均只改文档，对应 run `49323282744`、`49323480537`、`49323571214` 均为 completed/success。

2026-12-17：PR #4 合并提交 `266f7d5`（30 条）run `50054704985` 两个 job 均 success；其后的文档提交 `79a0960`、`3ea9dc5` 对应 run `50055974084`、`50056164266` 均 completed/success。PR #6 将官网“参赛必读”上下两段截图与 PowerShell 重跑的 `docs/verify-output.txt` 合并为 `bc181b5`（33 条），push run `50060658296` 两个 job 均 success；PR #6 自身的 pull_request run `50060652606` 与分支 push run `50060634399` 也均 success，Issue #5 已关闭。

后续文档提交 `7538e0a`（“补齐 CI run 截图并同步 bc181b5 验证证据”，34 条）仅改 `README.md`、`docs/ci-evidence.md`、`docs/demo-script.md`、`docs/demo-ci-run.jpg`、`docs/verify-output.txt`，对应 push run `50065456897` completed/success（`2026-12-17T13:36:01Z`）：<https://github.com/Xcsa-ee/moonrst/actions/runs/50065456897>。当前验证 HEAD `a26abc4`（35 条，文档提交“记录 7538e0a 的 CI run 50065456897”）对应 push run `50066548376` completed/success（`2026-12-17T13:41:40Z`，两个 job 均 success）：<https://github.com/Xcsa-ee/moonrst/actions/runs/50066548376>。以上所有 run 均由 GitHub API 实测取得，未手工修改结论。

## 仓库公开性

`GET https://api.github.com/repos/Xcsa-ee/moonrst`（2026-12-15、2026-12-17）返回 `"private": false`、`"default_branch": "master"`、`"license": {"spdx_id": "Apache-2.0"}`。未登录浏览器可直接打开仓库与上述 run 页面。
