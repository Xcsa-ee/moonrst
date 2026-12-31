# moonrst 验收快照审计（2026-12-31）

> 本文件记录 2026-12-31 验收快照前的最终审计（仓库状态、远端、匿名 API、无个人信息/本机路径、README/CHANGELOG/status/mooncakes 数字一致性、最终 CI 三 job success）。任何把最新 run id 写入仓库的提交都会产生新的 HEAD/run，因此最终提交的 run 记录采用“已验证内容提交 + 文档提交说明”的方式，并在最终验收报告复核 push 后的最新 run。

- 审计日期：2026-12-31（Asia/Shanghai）
- 仓库：<https://github.com/Xcsa-ee/moonrst>
- 当前版本：`0.3.3`（本轮不发布 0.3.4、不移动 tag）
- 统一当前口径：[docs/status-2026-12-31.md](status-2026-12-31.md)

## 1. 最终回填项（收尾推送完成后更新）

- [ ] `git status` 干净、本地 HEAD = origin/master
- [ ] 匿名 API 确认 `private=false`
- [ ] 无个人信息/本机绝对路径
- [ ] README / CHANGELOG / status / feature-audit / mooncakes 数字一致
- [ ] 最终 CI 三 job success（run id / head SHA / URL / artifact）
- [ ] 保存 `git rev-parse`、`git ls-remote`、run URL、manifest JSON 与命令输出

## 2. 收尾前已核对基线（提交前）

| 项 | 值 |
|---|---|
| 基线 HEAD | `b2e805d9e981d9a3f5939611b23ca52b0771e64f`（第 92 条提交） |
| 生产代码 | `src/`、`cmd/`、`moon.mod`、fixtures 与 tag `v0.3.3` 相同；仅文档与 `tests/engineering_check.py` 变更 |
| 单测 | 184/184（本地实跑 exit 0） |
| fixture / diff | 46；`44 passed, 0 failed, 2 skipped, 46 total`（本地实跑 exit 0） |
| 覆盖率 | `4079/4855`（本地实跑 exit 0） |
| 本地验证输出 | `docs/verify-2026-12-31.txt`（HEAD `b2e805d` + 收尾工作树；2026-12-31 19:28:15–19:28:44 +08:00；12 条步骤全部 exit 0） |
| CI（收尾前已确认） | master run `52946809992`（head `b2e805d`）三 job success；tag run `52925806662`（head `389bd60`）三 job success |
| mooncakes manifest | `latest_version=0.3.3`、`build_status=success`、`checksum=0b913dfc2af6edf008383f84fe7fc812a63556690640e713656e16e5b4a9e812`、`created_at=2026-12-31T10:14:30.722119+00:00` |

## 3. 已执行的本地审计命令（待最终提交/远端结果回填）

- `python -X utf8 tests/cli_test.py`：CLI 检查全部通过（exit 0，见 verify 文件）
- `python -X utf8 tests/engineering_check.py`：工程项自检全部通过（exit 0，见 verify 文件；本机 PATH 无 sh，按 Git for Windows sh 设置 `SH_BIN`，CI Ubuntu 自带 sh）
- `python -X utf8 tests/diff.py`：`44 passed, 0 failed, 2 skipped, 46 total`（exit 0）
- 3 个临时 docutils 高价值对拍（unicode 替换定义、未闭合行内标记、`pull-quote`）均 PASS token-equal（见 `docs/feature-audit.md` §11，未新增 fixture）
