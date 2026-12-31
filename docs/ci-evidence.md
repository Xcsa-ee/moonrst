# CI 证据

> **历史快照提示**：本文件正文保留 2026-12-13 至 2026-12-28 的旧记录（其中 0.3.1、双 job、run `52280506863` / `52278861908` 等为当时口径）；当前唯一口径以 README、CHANGELOG 与 [docs/status-2026-12-31.md](status-2026-12-31.md) 为准。2026-12-31 的 0.3.3 记录见下方小节。

## 2026-12-31：0.3.3 三 job CI（当前版本 0.3.3）

- **2026-12-31 最终快照审计基线 run（最新已验证）**：`52958647073`（run_number 74），head_sha `d46f32a946ff5d5cdc86b5f55d61739b5d2147fe`（`docs: record final 2026-12-31 acceptance snapshot and CI run 52957374854`），分支 `master`，`completed / success`（created_at `2026-12-31T11:44:47Z`，updated_at `2026-12-31T11:45:21Z`），<https://github.com/Xcsa-ee/moonrst/actions/runs/52958647073>；三个 job（`check / build / test (wasm-gc)`、`build / test (native)`、`docutils diff / cli / engineering`）全部 success，artifact `moon-version-wasm-gc`（243B）。
- **2026-12-31 收尾内容提交 run**：`52957374854`（run_number 73），head_sha `af6128672117747278728017b79ba364d10552ad`（`docs: add 2026-12-31 status snapshot, sync audit docs and verification checks`），分支 `master`，`completed / success`（created_at `2026-12-31T11:35:19Z`，updated_at `2026-12-31T11:35:51Z`），<https://github.com/Xcsa-ee/moonrst/actions/runs/52957374854>；三个 job 全部 success，artifact `moon-version-wasm-gc`（243B）。
- **master 收尾前基线 run**：`52946809992`（run_number 72），head_sha `b2e805d9e981d9a3f5939611b23ca52b0771e64f`，分支 `master`，`completed / success`（created_at `2026-12-31T10:18:56Z`，updated_at `2026-12-31T10:19:42Z`），<https://github.com/Xcsa-ee/moonrst/actions/runs/52946809992>。
  - Job `check / build / test (wasm-gc)`：completed/success（含 fmt/check/build/test/覆盖率/无本机绝对路径步骤）。
  - Job `build / test (native)`：completed/success。
  - Job `docutils diff / cli / engineering`：completed/success（`tests/cli_test.py`、`tests/engineering_check.py`、`tests/diff.py`）。
  - Artifact：`moon-version-wasm-gc`（`moon-version.txt`，243B）。
- **v0.3.3 tag run**：`52925806662`（run_number 67），head_sha `389bd60f3ab19b28b9ad78c8423035f7400cccc4`，分支 `v0.3.3`，`completed / success`（created_at `2026-12-31T07:45:18Z`，updated_at `2026-12-31T07:45:55Z`），<https://github.com/Xcsa-ee/moonrst/actions/runs/52925806662>；三个 job 全部 success。
- 说明：2026-12-31 收尾轮仅改文档与 `tests/engineering_check.py`，不改变 `src/`、`cmd/`、`moon.mod` 与 fixture；run `52958647073` 覆盖最终快照审计基线 `d46f32a`（run `52957374854` 覆盖内容提交 `af612867`）。其后的 status/快照最终回填提交仅改文档，触发的 docs-only run 同样三 job success 并由匿名 API 在最终验收报告中记录（自指限制：任何写入 run id 的提交都会产生新 run）。

---

## 历史记录（2026-12-28 及更早，原文保留；以 README/CHANGELOG 为准）

# CI 证据（2026-12-28 快照：最新通过 run 52280506863，HEAD ede7d7e，双 job success；代码/测试基线 run 52278861908（HEAD 311db21）逐 job/step 原文见文首；2026-12-25、2026-12-28 其它文档/录屏提交触发的 run 见文末追记，历史 run 51062734975/50643402465 等保留）

取证时间：2026-12-13（Asia/Shanghai）；2026-12-14、2026-12-15、2026-12-17、2026-12-18 复核；2026-12-19 通过 GitHub REST API（`gh api`）复核 0.3.0 验证基线；**2026-12-22 通过 GitHub REST API 复核验收基线 a14741b 的 run 50643402465、演示基线 a4913d5 的 run 50638421509、6ed879b 的 run 50639634797，以及最新 run 51062734975（HEAD 0601210，run_number 45，双 job success）**。数据源为 GitHub REST API，仓库 `private: false`、默认分支 `master`：

- 仓库：<https://api.github.com/repos/Xcsa-ee/moonrst>
- 提交列表：<https://api.github.com/repos/Xcsa-ee/moonrst/commits?per_page=100>
- 运行列表：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs?per_page=10>
- 当前验证基线 run：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/50504372173>
- 当前验证基线 run 的 job/step：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/50504372173/jobs>
- 验收基线 run：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/50643402465>
- 验收基线 run 的 job/step：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/50643402465/jobs>
- 最新 run：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/51062734975>
- 最新 run 的 job/step：<https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/51062734975/jobs>

说明：50fcccc 是 0.3.0 的代码/测试验证基线（第 43 条提交；run 50504372173 双 job success）；dc7efbc 是 0.3.0 的文档/版本发布准备提交（第 44 条提交；run 50618297818 双 job success），只改 `README.md`、`CHANGELOG.md`、`docs/`、`tests/allowed-differences.md`、`moon.mod` 版本号与 `docs/verify-output.txt`，不改 `src/`、`cmd/`、`tests/` 用例。其后的证据文档提交只改 `docs/`；最新 run 可在运行列表查看。

## 代码/测试基线 run 52278861908 / head_sha 311db21（2026-12-28 匿名 REST API 复核；主线记录）

- 取证时间：2026-12-28 18:48:54 +08:00（Asia/Shanghai）；数据源为匿名 GitHub REST API（未携带 token）：
  - `GET https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/52278861908`
  - `GET https://api.github.com/repos/Xcsa-ee/moonrst/actions/runs/52278861908/jobs`
- 此 run 是代码/测试基线 `311db21`（录制主演示时的 HEAD）的 run；最新 HEAD `ede7d7e` 的通过 run 为 `52280506863`（见文末追记）。**代码/测试口径：run `52278861908`、`head_sha = 311db21700e838c19217887ece87d03b2be39e5e`**。
- run 原文：`id = 52278861908`，`run_number = 55`，`head_sha = "311db21700e838c19217887ece87d03b2be39e5e"`，`head_branch = "master"`，`event = "push"`，`name = "ci"`，`status = "completed"`，`conclusion = "success"`，`created_at = "2026-12-28T10:46:53Z"`，`updated_at = "2026-12-28T10:47:19Z"`，`display_title = "docs: sync CI run 52278534956 and v0.3.1 tag baseline wording"`，`html_url = https://github.com/Xcsa-ee/moonrst/actions/runs/52278861908`。
- 自指限制说明：任何把 run id 写进仓库的提交都会产生新的 HEAD 和新的 run；因此把统一口径固定为代码基线 `311db21` 的 run（该 run 的 `head_sha` 等于其推送时的 master HEAD）。本文件是后续文档提交的一部分，其后仅文档/录屏提交触发的 run 不改变代码/测试，可在 Actions 页面按 commit SHA 追查。2026-12-28 18:57 +08:00（10:57Z）最终 HEAD `ede7d7e` 的通过 run 为 `52280506863`（见文末新增小节）。

### job `check / build / test (wasm-gc)`（id `161673823660`）逐 step conclusion 原文

- job：`status = "completed"`，`conclusion = "success"`，`started_at = "2026-12-28T10:47:00Z"`，`completed_at = "2026-12-28T10:47:18Z"`，`html_url = https://github.com/Xcsa-ee/moonrst/actions/runs/52278861908/job/161673823660`

```text
number | name                        | status    | conclusion
1      | Set up job                  | completed | success
2      | Run actions/checkout@v4     | completed | success
3      | Install MoonBit             | completed | success
4      | moon version                | completed | success
5      | moon update                 | completed | success
6      | moon fmt --check            | completed | success
7      | moon check --deny-warn      | completed | success
8      | moon build                  | completed | success
9      | moon test                   | completed | success
10     | no local absolute paths     | completed | success
20     | Post Run actions/checkout@v4| completed | success
21     | Complete job                | completed | success
```

### job `build / test (native)`（id `161673823280`）逐 step conclusion 原文

- job：`status = "completed"`，`conclusion = "success"`，`started_at = "2026-12-28T10:46:59Z"`，`completed_at = "2026-12-28T10:47:17Z"`，`html_url = https://github.com/Xcsa-ee/moonrst/actions/runs/52278861908/job/161673823280`

```text
number | name                        | status    | conclusion
1      | Set up job                  | completed | success
2      | Run actions/checkout@v4     | completed | success
3      | Install MoonBit             | completed | success
4      | moon update                 | completed | success
5      | moon build (native)         | completed | success
6      | moon test (native)          | completed | success
12     | Post Run actions/checkout@v4| completed | success
13     | Complete job                | completed | success
```

（上表 `conclusion` 全部为 API 原文小写 `success`；两 job 均 `completed / success`。）

## 基线与提交数（2026-12-19 复核）

| 基线 | SHA | 提交数（`git rev-list --count`） | 说明 |
|---|---|---:|---|
| 0.2.2 发布提交 | `3e01b40` | 21 | mooncakes 0.2.2 发布时间 2026-12-12T14:31:45Z |
| 0.2.2 代码基线（验收文档 PR #3 合并） | `6a3817b` | 22 | 历史 0.2.2 代码与验收证据状态 |
| 文档基线 | `926bc4f` | 26 | 2026-12-13 文档提交 |
| PR #4 合并 HEAD | `266f7d5` | 30 | 2026-12-17；验收证据与新样例合并 |
| PR #6 合并 HEAD | `bc181b5` | 33 | 2026-12-17；官网“参赛必读”截图、PowerShell 验证输出合并 |
| 后续文档提交 | `7538e0a` | 34 | 2026-12-17；CI run 截图与 bc181b5 验证证据同步 |
| 后续文档提交 | `a26abc4` | 35 | 2026-12-17；记录 7538e0a 的 CI run |
| 后续文档提交 | `2c4b41b` | 36 | 2026-12-17；同步 a26abc4 验证证据与截图引用 |
| 0.2.2 收尾（一） | `f81b2f4` | 37 | 2026-12-18；清理本机路径并明确 0.2.2 README 快照滞后 |
| 0.2.2 收尾（二） | `d7e838d` | 38 | 2026-12-18；演示证据口径与 run 50069461530 截图 |
| 0.2.2 收尾（三） | `f77630c` | 39 | 2026-12-18；B1–B9 当时未完成清单与无缓存复跑基线 |
| 0.2.2 收尾（四） | `b31eeeb` | 40 | 2026-12-18；verify-output 更新（历史 0.2.2 基线） |
| 0.2.2 收尾（五） | `06dd16d` | 41 | 2026-12-18；统一 0.2.2 文档口径（历史） |
| 0.3.0 功能提交 | `ac367b9` | 42 | 2026-12-19；实现 B1–B9（受控 loading、date 时钟、docinfo、回链、class 挂载） |
| **0.3.0 验证基线（代码+测试+fixture）** | **`50fcccc`** | **43** | 2026-12-19；新增 B1–B9 fixture 与单测，`moon test` 150 条、`diff.py` 39 fixture |
| **0.3.0 发布准备（文档/版本）** | **`dc7efbc`** | **44** | 2026-12-20；README/CHANGELOG/allowed-differences/证据同步，`moon.mod` 升 0.3.0；run 50618297818 |
| 0.3.0 证据收尾（文档） | `628cab9` | 45 | 2026-12-20；记录 dc7efbc run 并最终化证据状态；run 50618649211（docs 提交，只改 docs/README） |
| 0.3.0 演示/录屏基线（docs） | `a4913d5` | 47 | 2026-12-20 22:38 +08:00；记录 4dfa599 run 与 README，不改 src/cmd/tests；run 50638421509（run_number 42） |
| 0.3.0 演示证据更新（docs） | `6ed879b` | 48 | 2026-12-20 22:49 +08:00；录屏/浏览器/CI 截图与 README/demo-script，不改 src/cmd/tests；run 50639634797（run_number 43） |
| 0.3.0 发布记录（docs） | `e4880f7` | 49 | 2026-12-20 23:24 +08:00；更新 CHANGELOG/README/docs/publish-evidence.md（临时 trace.json 随后删除），不改 src/cmd/tests |
| **验收基线 HEAD（0.3.0）** | **`a14741b`** | **50** | 2026-12-20 23:24 +08:00；最终发布与演示证据（删除临时 trace.json），不改 src/cmd/tests；run 50643402465（run_number 44，双 job success） |

## 当前验证基线（50fcccc）CI run

- run id：`50504372173`（run_number 38）
- head_sha：`50fcccca42bcca62aa3dfab691258021bdd2bc4d`（与本地 `git rev-parse HEAD` 在 2026-12-19 推送后一致）
- event / name：`push` / `ci`
- status / conclusion：`completed` / `success`（created_at `2026-12-19T15:22:13Z`，updated_at `2026-12-19T15:22:51Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/50504372173>

### Job：`build / test (native)` — completed/success

job id：`155834486118`；job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/50504372173/job/155834486118>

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

### Job：`check / build / test (wasm-gc)` — completed/success

job id：`155834486386`；job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/50504372173/job/155834486386>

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

## 0.3.0 发布准备提交（dc7efbc）CI run

- run id：`50618297818`（run_number 39）
- head_sha：`dc7efbc65042ca402d3e956f5969e25f88e6ee59`
- event / name：`push` / `ci`
- status / conclusion：`completed` / `success`（created_at `2026-12-20T11:18:46Z`，updated_at `2026-12-20T11:19:17Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/50618297818>

### Job：`build / test (native)` — completed/success

job id：`156189970488`；job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/50618297818/job/156189970488>

steps：1 Set up job / 2 checkout / 3 Install MoonBit / 4 moon update / 5 moon build (native) / 6 moon test (native) / 12 Post Run checkout / 13 Complete job，全部 completed/success。

### Job：`check / build / test (wasm-gc)` — completed/success

job id：`156189970852`；job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/50618297818/job/156189970852>

steps：1 Set up job / 2 checkout / 3 Install MoonBit / 4 moon version / 5 moon update / 6 moon fmt --check / 7 moon check --deny-warn / 8 moon build / 9 moon test / 10 no local absolute paths / 20 Post Run checkout / 21 Complete job，全部 completed/success。

## 0.3.0 证据收尾提交（628cab9）CI run

- run id：`50618649211`（run_number 40），head_sha `628cab9d70e80942baa599de05ed4a6909cd1956`，event push，status/conclusion `completed`/`success`（created_at `2026-12-20T11:22:25Z`）：<https://github.com/Xcsa-ee/moonrst/actions/runs/50618649211>
- job `build / test (native)` id `156191029377`（8 个 step，全部 success）；job `check / build / test (wasm-gc)` id `156191029637`（12 个 step，全部 success）。


## 0.3.0 最终 HEAD（4dfa599，第 46 条）CI run

- run id：`50618849541`，head_sha `4dfa59997c5244e6bcbc24f8e6cd9f2f6ef09e56`，event push，status/conclusion `completed`/`success`（created_at `2026-12-20T11:24:37Z`），run_number 41：<https://github.com/Xcsa-ee/moonrst/actions/runs/50618849541>
- 复核方式：2026-12-20 通过 GitHub REST API（`gh api`）读取本 run 的 `job/step` 列表，与本地 `git rev-parse HEAD` 一致。
- job `check / build / test (wasm-gc)` id `156191653195`，completed/success：Set up job、checkout、Install MoonBit、moon version、moon update、moon fmt --check、moon check --deny-warn、moon build、moon test、no local absolute paths、Post checkout、Complete job 全部 success。
- job `build / test (native)` id `156191653507`，completed/success：Set up job、checkout、Install MoonBit、moon update、moon build (native)、moon test (native)、Post checkout、Complete job 全部 success。
- 结构说明：本文件记录的 `4dfa599` run 只能由后续文档提交写入（提交无法记录自身 run）；本文件由本地提交 `docs: record 4dfa599 final CI run and current-HEAD demo evidence` 后推送触发的新 run 复核，最新 run 可在运行列表查看。

## 最新 HEAD（0601210，第 62 条）CI run

- run id：`51062734975`（run_number 45）
- head_sha：`0601210d1562afaef47f916d4c88cc52694a2b38`（与 2026-12-22 复核时本地与远端 `master` 一致）
- event / name：`push` / `ci`
- status / conclusion：`completed` / `success`（created_at `2026-12-22T12:54:58Z`，updated_at `2026-12-22T12:55:37Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/51062734975>
- job `check / build / test (wasm-gc)` id `157662962301`，completed/success：steps 1–10（Set up job、Run actions/checkout@v4、Install MoonBit、`moon version`、`moon update`、**独立 step 6 `moon fmt --check`**、`moon check --deny-warn`、`moon build`、`moon test`、no local absolute paths）与收尾 steps 20/21 全部 success；其中 step 6 时间 `2026-12-22T12:55:14Z`–`12:55:14Z`；job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/51062734975/job/157662962301>
- job `build / test (native)` id `157662961543`，completed/success：steps 1–6（Set up job、checkout、Install MoonBit、`moon update`、`moon build (native)`、**`moon test (native)`**）与收尾 steps 12/13 全部 success；其中 step 6 `moon test (native)` 时间 `2026-12-22T12:55:31Z`–`12:55:33Z`，确认 native 测试在 CI 实际执行而非仅配置声明；job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/51062734975/job/157662961543>

## 验收基线 HEAD（a14741b，第 50 条）CI run

- run id：`50643402465`（run_number 44）
- head_sha：`a14741ba9523880dfdf8811c6ba0d93db6e9fa25`（与 2026-12-22 验收复核时本地 HEAD 一致；其后验收整改提交仅改 docs/证据，不改 `src/`、`cmd/`、`tests/`）
- event / name：`push` / `ci`（由推送 a14741b 触发）
- status / conclusion：`completed` / `success`（created_at `2026-12-20T15:23:31Z`，updated_at `2026-12-20T15:24:06Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/50643402465>
- job `check / build / test (wasm-gc)` id `156268477850`，completed/success：steps 1–10（含 `moon version`、`moon update`、`moon fmt --check`、`moon check --deny-warn`、`moon build`、`moon test`、`no local absolute paths`）与收尾 steps 20/21 全部 success；job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/50643402465/job/156268477850>
- job `build / test (native)` id `156268477547`，completed/success：steps 1–6（`moon update`、`moon build (native)`、`moon test (native)`）与收尾 steps 12/13 全部 success；job 页面：<https://github.com/Xcsa-ee/moonrst/actions/runs/50643402465/job/156268477547>

## 演示基线（a4913d5，第 47 条）CI run

- run id：`50638421509`（run_number 42）
- head_sha：`a4913d5bcdbe7d0719515853a659816e38b76f53`
- event / name：`push` / `ci`
- status / conclusion：`completed` / `success`（created_at `2026-12-20T14:36:57Z`，updated_at `2026-12-20T14:37:34Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/50638421509>
- job `check / build / test (wasm-gc)` id `156252822335`，completed/success（steps 1–10 与 20/21 全部 success）；job `build / test (native)` id `156252822645`，completed/success（steps 1–6 与 12/13 全部 success）。该 run 为 docs/demo-script.md 中 `docs/demo-ci-run-0.3.0.png` 所示页面，也是首帧录屏基线 `a4913d5` 的推送 CI。

## 运行列表（2026-12-22 `actions/runs` API 摘要；含 0.3.0 验收基线 HEAD 与演示基线）

| run id | head_sha | branch / event | conclusion | created_at | html_url |
|---|---|---|---|---|---|
| `51062734975` | `0601210` | master / push | completed/success | `2026-12-22T12:54:58Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/51062734975> |
| `50643402465` | `a14741b` | master / push | completed/success | `2026-12-20T15:23:31Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50643402465> |
| `50639634797` | `6ed879b` | master / push | completed/success | `2026-12-20T14:48:39Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50639634797> |
| `50638421509` | `a4913d5` | master / push | completed/success | `2026-12-20T14:36:57Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50638421509> |
| `50618849541` | `4dfa599` | master / push | completed/success | `2026-12-20T11:24:37Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50618849541> |
| `50618649211` | `628cab9` | master / push | completed/success | `2026-12-20T11:22:25Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50618649211> |
| `50618297818` | `dc7efbc` | master / push | completed/success | `2026-12-20T11:18:46Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50618297818> |
| `50504372173` | `50fcccc` | master / push | completed/success | `2026-12-19T15:22:13Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50504372173> |
| `50324828852` | `06dd16d` | master / push | completed/success | `2026-12-18T15:17:58Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50324828852> |
| `50322811881` | `b31eeeb` | master / push | completed/success | `2026-12-18T15:07:24Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50322811881> |
| `50069461530` | `2c4b41b` | master / push | completed/success | `2026-12-17T13:56:44Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/50069461530> |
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
| `49074216434` | `926bc4f` | master / push | completed/success | `2026-12-13T05:57:54Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/49074216434> |
| `49074113800` | `ee2d24f` | master / push | completed/success | `2026-12-13T05:56:35Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/49074113800> |
| `49074003779` | `784c863` | master / push | completed/failure | `2026-12-13T05:55:13Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/49074003779> |
| `48989562632` | `6a3817b` | master / push | completed/success | `2026-12-12T15:08:23Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/48989562632> |
| `48985902696` | `3e01b40` | master / push | completed/success | `2026-12-12T14:31:19Z` | <https://github.com/Xcsa-ee/moonrst/actions/runs/48985902696> |

## 历史 run 与失败说明（保留）

- 0.2.2 代码基线 `6a3817b`：run `48989562632` success（`check / build / test (wasm-gc)` job `150680729297`；`build / test (native)` job `150680729543`，steps 1–10 / 1–6 全部 success）。
- 文档提交 `e5f316b`、`784c863`、`ee2d24f`、`926bc4f`：`784c863` 的 run `49074003779` 在 `no local absolute paths` 步骤失败（由 `e5f316b` 引入的本机绝对路径引起，`moon check/build/test` 仍 success），`ee2d24f` 修复后 run `49074113800` success。
- 2026-12-17 PR #4/#6 合并及后续文档提交（`266f7d5`、`79a0960`、`3ea9dc5`、`bc181b5`、`7538e0a`、`a26abc4`、`2c4b41b`）对应 run 均 completed/success（见上表）。
- 2026-12-18 文档提交 `f81b2f4`、`d7e838d`、`f77630c`、`b31eeeb`、`06dd16d`：只改 README/CHANGELOG/docs 与截图；推送 06dd16d 触发 run `50324828852` success。
- 2026-12-19 0.3.0 功能与测试提交 `ac367b9`、`50fcccc`：本文件顶部给出 50fcccc 的 run `50504372173` 双 job 逐 step 结果。
- 2026-12-20 文档/发布证据提交 `a4913d5`、`6ed879b`、`e4880f7`、`a14741b`：只改 README/CHANGELOG/docs（`a14741b` 另删除临时 `trace.json`），不改 `src/`、`cmd/`、`tests/`；对应 run：`a4913d5`→`50638421509`、`6ed879b`→`50639634797`、`a14741b`→`50643402465`，均 completed/success；`e4880f7` 未单独产生 run（随后 `a14741b` 触发的 run `50643402465` 的 `head_sha` 为 `a14741b`，运行列表 API 已核对）。
- 2026-12-22 验收整改文档提交（`6959cca` 至 `0601210`，12 条均为 docs/证据提交，不改 `src/`、`cmd/`、`tests/`、`moon.mod`）：最新推送 HEAD `0601210` 对应 run `51062734975`（run_number 45，双 job success，含 wasm-gc 的独立 `moon fmt --check` step 6 与 native 的 `moon test (native)` step 6）。

## 仓库公开性

`GET https://api.github.com/repos/Xcsa-ee/moonrst`（2026-12-19 复核）返回 `"private": false`、`"default_branch": "master"`、`"license": {"spdx_id": "Apache-2.0"}`。未登录浏览器可直接打开仓库与上述 run 页面。

## 2026-12-25 验收提交 CI run（最新通过）

- run id：`51726681512`
- head_sha：`2bb387308bf627c64022d34c20155b8109ae6b40`
- 标题：`docs: add acceptance mapping, DESIGN, scenario evidence, compliance audit and pending list`
- status / conclusion：`completed` / `success`（created_at `2026-12-25T04:45:18Z`，updated_at `2026-12-25T04:45:42Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/51726681512>
- Job `check / build / test (wasm-gc)`（id `159905863090`）：step 1–10 与 20/21 全部 success（含 `moon fmt --check`、`moon check --deny-warn`、`moon build`、`moon test`、`no local absolute paths`）。
- Job `build / test (native)`（id `159905862754`）：step 1–6 与 12/13 全部 success（含 `moon build (native)`、`moon test (native)`）。
- tag `v0.3.0` 推送触发 run `51726687479`（head_sha `a14741ba9523880dfdf8811c6ba0d93db6e9fa25`，completed/success）：<https://github.com/Xcsa-ee/moonrst/actions/runs/51726687479>
- 说明：本轮新增测试 154/154、场景脚本与文档；该 run 覆盖本轮全部代码/测试/场景/文档提交。回填本节的 docs 提交会触发新的 run，可在同一 Actions 页面查看。

## 2026-12-25 收尾轮 CI run（改动后重跑，最新通过）

- run id：`51775683511`
- head_sha：`83605e1afca8ff343ee23dead93603228caf09ad`
- 标题：`release: 0.3.1 publish evidence, charter tiers verbatim, sanitized proposal baseline and closing updates`
- status / conclusion：`completed` / `success`（created_at `2026-12-25T11:10:22Z`，updated_at `2026-12-25T11:10:53Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/51775683511>
- Job `check / build / test (wasm-gc)`（id `160063148534`）：steps 1–10 与 20/21 全部 success。
- Job `build / test (native)`（id `160063148248`）：steps 1–6 与 12/13 全部 success。
- 说明：该 run 覆盖 `moon.mod` 版本升至 0.3.1、章程原文补录、0.3.1 发布证据、脱敏申报书入仓与口径统一提交；随后回填本 CI 链接的 docs 提交会触发新的 run。

## 2026-12-28 录屏提交后 CI run（最新通过）

- run id：`52278042467`
- head_sha：`d7fa44320fce1e71287b5b7fe968a64ffb95b807`
- 标题：`docs: clarify historical demo evidence wording`
- status / conclusion：`completed` / `success`（created_at `2026-12-28T10:41:40Z`，updated_at `2026-12-28T10:42:19Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/52278042467>
- Job `check / build / test (wasm-gc)`（id `161671095184`）：success。
- Job `build / test (native)`（id `161671095442`）：success。
- 前一轮录屏提交 `12bed80e6045c007baa1a675f5cef9bf9939a2ef` 的 run `52277753337`（<https://github.com/Xcsa-ee/moonrst/actions/runs/52277753337>）同样 completed/success，双 job success。
- 说明：该 run 覆盖 2026-12-28 的三个场景录屏与文档更新；`git diff --name-status 3b1b238..HEAD -- src cmd tests moon.mod` 为空，tag `v0.3.1` 仍指向 `3b1b238`。

## 2026-12-28 收尾改动后 CI run（最新通过）

- run id：`52278534956`
- head_sha：`31da1a146a9be0dab182031ddea68815dd9cbe77`
- 标题：`docs: align latest CI run and v0.3.1 tag baseline after demo re-record`
- status / conclusion：`completed` / `success`（created_at `2026-12-28T10:44:51Z`，updated_at `2026-12-28T10:45:29Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/52278534956>
- Job `check / build / test (wasm-gc)`（id `161672750441`）：success。
- Job `build / test (native)`（id `161672750040`）：success。
- 说明：该 run 覆盖 2026-12-28 的 CI 指针与 tag 基线文档同步；`git diff --name-status 3b1b238..HEAD -- src cmd tests moon.mod` 为空，tag `v0.3.1` 仍指向 `3b1b238`。

## 2026-12-28 最终口径同步 CI run（最新通过）

- run id：`52278861908`
- head_sha：`311db21700e838c19217887ece87d03b2be39e5e`
- 标题：`docs: sync CI run 52278534956 and v0.3.1 tag baseline wording`
- status / conclusion：`completed` / `success`（created_at `2026-12-28T10:46:53Z`，updated_at `2026-12-28T10:47:19Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/52278861908>
- Job `check / build / test (wasm-gc)`（id `161673823660`）：success。
- Job `build / test (native)`（id `161673823280`）：success。
- 说明：该 run 覆盖 2026-12-28 的最终文档口径同步；`git diff --name-status 3b1b238..HEAD -- src cmd tests moon.mod` 为空，tag `v0.3.1` 仍指向 `3b1b238`。

## 2026-12-28 录屏与 CI 证据提交后 CI run（最新通过）

- run id：`52279424993`
- head_sha：`3ebc483f7b5d8e4347ed7f69a9262ce14c0125b3`
- 标题：`docs: record CI run 52278861908 and tag baseline after demo re-record`
- status / conclusion：`completed` / `success`（created_at `2026-12-28T10:50:33Z`，updated_at `2026-12-28T10:51:19Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/52279424993>
- Job `check / build / test (wasm-gc)`（id `161675722663`）：success。
- Job `build / test (native)`（id `161675722289`）：success。
- 说明：该 run 覆盖 2026-12-28 的 CI 证据与 tag 基线文档提交；`git diff --name-status 3b1b238..3ebc483 -- src cmd tests moon.mod` 为空，tag `v0.3.1` 仍指向 `3b1b238`。

## 2026-12-28 最新通过 CI run（HEAD ede7d7e）

- run id：`52280506863`
- head_sha：`ede7d7ebe3a871d22a2dacbc515559ae49708758`
- 标题：`docs: align sanitized proposal baseline with unified CI run; note enrollment still missing`
- status / conclusion：`completed` / `success`（created_at `2026-12-28T10:57:37Z`，updated_at `2026-12-28T10:58:08Z`）
- html_url：<https://github.com/Xcsa-ee/moonrst/actions/runs/52280506863>
- run_number：58；event：push；head_branch：master。
- Job `check / build / test (wasm-gc)`（id `161679366147`）：success；steps Set up job / Run actions/checkout@v4 / Install MoonBit / moon version / moon update / moon fmt --check / moon check --deny-warn / moon build / moon test / no local absolute paths / Post Run actions/checkout@v4 / Complete job 全部 success。
- Job `build / test (native)`（id `161679365964`）：success；steps Set up job / Run actions/checkout@v4 / Install MoonBit / moon update / moon build (native) / moon test (native) / Post Run actions/checkout@v4 / Complete job 全部 success。
- 说明：该 run 覆盖 HEAD `ede7d7e`；`git diff --name-status 311db21..ede7d7e -- src cmd tests moon.mod` 为空，代码/测试基线仍为 `311db21`；tag `v0.3.1` 仍指向 `3b1b238`。
