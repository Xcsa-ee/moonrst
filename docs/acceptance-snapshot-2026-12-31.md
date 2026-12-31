# moonrst 验收快照审计（2026-12-31）

> 审计日期：2026-12-31（Asia/Shanghai）。当前版本保持 `0.3.3`（不发布 0.3.4、不移动 tag、不重写历史）。唯一当前口径见 [docs/status-2026-12-31.md](status-2026-12-31.md)。
>
> 自指说明：任何把 run id 写入仓库的提交都会产生新的 HEAD 与新的 run。本文记录最终快照审计基线 `d46f32a` 及其 CI run `52958647073`（三 job success）；本文所在最终回填提交仅改文档（`README.md` / `CHANGELOG.md` / `docs/` / `tests/engineering_check.py` 的生产代码零改动），其触发的最终 docs-only run 由匿名 API 在最终验收报告中复核为三 job success。

## 1. 最终仓库状态审计（最终快照审计基线 `d46f32a`）

审计命令与输出（2026-12-31，仓库根目录）：

```text
$ git status --short
(无输出，工作树干净)

$ git rev-parse HEAD
d46f32a946ff5d5cdc86b5f55d61739b5d2147fe

$ git rev-parse origin/master
d46f32a946ff5d5cdc86b5f55d61739b5d2147fe

$ git ls-remote origin refs/heads/master refs/tags/v0.3.3
d46f32a946ff5d5cdc86b5f55d61739b5d2147fe	refs/heads/master
6f77d94250ec7a264edbb8ecb92cae91f18c62bd	refs/tags/v0.3.3

$ git log -1 --format=%H%n%ci%n%s
d46f32a946ff5d5cdc86b5f55d61739b5d2147fe
2026-12-31 19:41:50 +0800
docs: record final 2026-12-31 acceptance snapshot and CI run 52957374854

$ git rev-list --count HEAD
94

$ git diff --name-only v0.3.3..HEAD -- src cmd moon.mod tests/fixtures tests/diff.py tests/cli_test.py
(无输出：生产代码、moon.mod、fixtures 与 tag v0.3.3 相同；tag v0.3.3 指向 389bd60，未移动)

$ git status --porcelain=v1
(无输出)
```

- 本地 `HEAD = origin/master = d46f32a946ff5d5cdc86b5f55d61739b5d2147fe`，工作树干净。
- 匿名 GitHub REST API（未携带 token）`GET https://api.github.com/repos/Xcsa-ee/moonrst` 返回：`private=false`、`default_branch=master`、`visibility=public`、`html_url=https://github.com/Xcsa-ee/moonrst`。
- 生产代码一致性：`git diff --name-only v0.3.3..HEAD -- src cmd moon.mod tests/fixtures tests/diff.py tests/cli_test.py` 为空；相对 tag 仅 `README.md`、`CHANGELOG.md`、`docs/` 与 `tests/engineering_check.py`。
- 收尾内容提交 `af6128672117747278728017b79ba364d10552ad`（第 93 条，19:30:44 +08:00）的 CI run 为 `52957374854`（run_number 73，三 job success）；最终快照审计基线 `d46f32a`（第 94 条）在其上仅更新 `docs/status-2026-12-31.md`、`docs/ci-evidence.md`、`docs/acceptance-snapshot-2026-12-31.md` 三份文档。

## 2. 无个人信息 / 本机绝对路径审计

- 扫描仓库（`README.md`、`CHANGELOG.md`、`docs/`、`tests/`、`src/`、`cmd/`、`examples/`）未命中个人姓名/联系方式、已脱敏的非项目账号名、Windows 用户目录路径、带用户名的 Unix 家目录路径或盘符绝对路径。
- `tests/engineering_check.py` 的 `F7.4 仓库内无本机绝对路径` 通过；CI `wasm-gc` job 的 `no local absolute paths` 步骤通过（run `52958647073` 三 job success）。
- `docs/verify-2026-12-31.txt` 中的本机绝对路径已替换为 `<repo>` / `<user-home>`，其余为命令原文。
- 工作区 `moonrst-项目申报书.md`（含个人信息）位于仓库外，未纳入 Git，本轮只读未修改；仓库内不保存个人信息。

## 3. 数字一致性审计

| 来源 | 版本 | 单测 | fixture / diff | CI | 覆盖率 |
|---|---|---|---|---|---|
| `README.md` | 0.3.3 | 184 条 | 46 个；44 passed / 0 failed / 2 skipped | 三个 job（wasm-gc/native/docutils） | 4079/4855（约 84.0%） |
| `CHANGELOG.md` | 0.3.3 | 184（0.3.3 节） | 46（0.3.3 节） | 0.3.3 发布记录 + 2026-12-31 收尾节 | 4079/4855 |
| `docs/status-2026-12-31.md` | 0.3.3 | 184/184 | 46；44/0/2/46 | 三个 job；run 52958647073 三 job success | 4079/4855 |
| `docs/feature-audit.md` | 0.3.3 | 184 条 | 46 个 | 三 job 矩阵证据 | 4079/4855 |
| `tests/allowed-differences.md` | 0.3.3 | 184 条 | 46 个；44/0/2/46 | — | 4079/4855 |
| `moon.mod` / tag `v0.3.3` | 0.3.3 | — | — | — | — |
| mooncakes manifest | `latest_version=0.3.3` | — | — | `build_status=success` | — |

`tests/engineering_check.py` 新增的一致性检查（静态数 `test "..."` = 184、fixture = 46、README/status/feature-audit/allowed-differences 版本号、当前文档无 154/150/39/“双 job”过期数字）在本地与 CI `docutils` job（run `52958647073`）均通过。

## 4. 最终 CI（GitHub Actions 三 job）

- **最终快照审计基线 run**：`52958647073`（run_number 74），head_sha `d46f32a946ff5d5cdc86b5f55d61739b5d2147fe`，分支 `master`，`completed / success`（created_at `2026-12-31T11:44:47Z`，updated_at `2026-12-31T11:45:21Z`），<https://github.com/Xcsa-ee/moonrst/actions/runs/52958647073>。
  - `check / build / test (wasm-gc)`：completed/success，<https://github.com/Xcsa-ee/moonrst/actions/runs/52958647073/job/163965775014>
  - `build / test (native)`：completed/success，<https://github.com/Xcsa-ee/moonrst/actions/runs/52958647073/job/163965774907>
  - `docutils diff / cli / engineering`：completed/success，<https://github.com/Xcsa-ee/moonrst/actions/runs/52958647073/job/163965774539>
  - Artifact：`moon-version-wasm-gc`（id `18325559782`，`size_in_bytes=243`，`expired=false`，digest `sha256:c975d1eb9e25581fd6388322ce47ab8502cc7ab058a39800cc910134031e1b6a`，created `2026-12-31T11:45:11Z`）。
- **收尾内容提交 run**：`52957374854`（run_number 73），head_sha `af6128672117747278728017b79ba364d10552ad`，completed/success，三 job success，artifact `moon-version-wasm-gc`（id `18327420030`，243B）。
- **tag `v0.3.3` run**：`52925806662`（run_number 67），head_sha `389bd60f3ab19b28b9ad78c8423035f7400cccc4`，分支 `v0.3.3`，completed/success，三 job success。
- **收尾前基线 master run**：`52946809992`（run_number 72），head_sha `b2e805d9e981d9a3f5939611b23ca52b0771e64f`，completed/success，三 job success。
- **最终回填提交（docs-only）触发的最终 run**：在最终验收报告中以匿名 API 复核三 job success（自指限制见文首）。

## 5. mooncakes manifest 原文（匿名 API，2026-12-31 复核）

来源：`GET https://mooncakes.io/api/v0/manifest/Xcsa-ee/moonrst`

```json
{"module":"Xcsa-ee/moonrst","version":"0.3.3","yanked":false,"yanked_reason":null,"metadata":{"name":"Xcsa-ee/moonrst","version":"0.3.3","readme":"README.md","repository":"https://github.com/Xcsa-ee/moonrst","license":"Apache-2.0","keywords":["restructuredtext","rst","parser","html","docutils"],"preferred-target":"wasm-gc","description":"纯 MoonBit 实现的 reStructuredText 解析与 HTML5 渲染库（对齐 docutils 0.23.1 行为）","deps":{"moonbitlang/x":"0.5.7"},"checksum":"0b913dfc2af6edf008383f84fe7fc812a63556690640e713656e16e5b4a9e812","created_at":"2026-12-31T10:14:30.722119+00:00"},"dependents":[],"latest_version":"0.3.3","build_status":"success","versions":[{"version":"0.3.3","yanked":false,"yanked_reason":null},{"version":"0.3.2","yanked":false,"yanked_reason":null},{"version":"0.3.1","yanked":false,"yanked_reason":null},{"version":"0.3.0","yanked":false,"yanked_reason":null},{"version":"0.2.2","yanked":false,"yanked_reason":null},{"version":"0.2.1","yanked":false,"yanked_reason":null},{"version":"0.2.0","yanked":false,"yanked_reason":null},{"version":"0.1.0","yanked":false,"yanked_reason":null}],"name":"Xcsa-ee/moonrst","downloads":84,"has_package":false}
```

## 6. 本地验证命令输出摘要（详见 `docs/verify-2026-12-31.txt`）

执行时间：2026-12-31 19:28:15–19:28:44 +08:00（HEAD `b2e805d` + 收尾工作树改动；本机 Windows、Python 3.14.6、docutils 0.23.1；PATH 无 sh 时按 Git for Windows sh 设置 `SH_BIN`，CI Ubuntu 自带 sh）。

| 命令 | exit | 关键结果 |
|---|---:|---|
| `moon version --all` | 0 | `moon 0.1.20261218`、`moonc v1.0.0-rc3+59b6157b9`、`moonrun 0.1.20261218` |
| `moon fmt --check` | 0 | `Finished. moon: no work to do` |
| `moon check --target wasm-gc --deny-warn` | 0 | `Finished. moon: no work to do` |
| `moon build --target wasm-gc` | 0 | 4 个 wasm-gc artifact |
| `moon test --target wasm-gc` | 0 | `Total tests: 184, passed: 184, failed: 0.` |
| `moon test --target wasm-gc --enable-coverage` + `moon coverage report -f summary` | 0 / 0 | `Total: 4079/4855` |
| `moon run examples/fragment_api --target wasm-gc` | 0 | fragment/standalone 断言通过 |
| `moon run examples/diagnostics --target wasm-gc` | 0 | `Document.messages: 3`、`system-message nodes in body: 3`、`body contains <table>: false` |
| `moon run cmd/rst2html --target wasm-gc -- examples/samples/hello.rst --fragment` | 0 | 输出 body 片段 |
| `python -X utf8 tests/cli_test.py` | 0 | `CLI 检查全部通过` |
| `python -X utf8 tests/engineering_check.py` | 0 | `工程项自检全部通过` |
| `python -X utf8 tests/diff.py` | 0 | `44 passed, 0 failed, 2 skipped, 46 total` |

补充：3 个临时 docutils 高价值对拍（unicode 替换定义、未闭合行内标记、`pull-quote` 指令）均 PASS token-equal，记录在 `docs/feature-audit.md` §11，未新增 fixture（保持 46）。

## 7. 结论与仍存风险

- 仓库干净、`HEAD=origin/master=d46f32a`（最终快照审计基线，第 94 条提交）、匿名 API 确认公开、无个人信息/本机路径、README/CHANGELOG/status/feature-audit/mooncakes 数字一致、CI 三 job success；版本保持 `0.3.3`，tag `v0.3.3` 未移动，生产代码与 tag 一致。
- 仍存风险：申报书 §5.1 的“完整兼容、规范不兼容项 0 条”与工作区旧版申报书（0.2.1 快照）未修改；仓库只承诺 46 个 fixture 覆盖范围，未覆盖构造（`unicode`、未闭合行内恢复、`pull-quote`/`highlights` 等）在矩阵中标为存疑/待验证；本轮仅做 3 个临时对拍，未固化新 fixture；`docs/proposal-acceptance-baseline.md` 是脱敏对齐存档、不是提交版申报书。
