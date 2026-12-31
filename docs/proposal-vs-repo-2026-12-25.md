# 申报书陈述 vs 实际仓库逐条比对（2026-12-25，历史快照）

> **历史快照与更正（2026-12-31）**：当前唯一口径以 README / CHANGELOG / [status-2026-12-31.md](status-2026-12-31.md) 为准；本文保留 2026-12-25 的比对记录。
>
> **重要更正**：本文“处理结果”列中出现的“已同步申报书为 154 单测 / 39 fixture / 0.3.1 / 双 job”等说法，指的是当时仓库外的一份修订草稿/对齐存档（`docs/proposal-acceptance-baseline.md` 为其脱敏存档），**与当前工作区实际的 `moonrst-项目申报书.md` 不符**：工作区实际文件仍是 0.2.1 旧版（20 个有效提交、129 单测、31 fixture、双 job、§5.1 写“完整兼容、规范不兼容项 0 条”），本轮未修改该文件，也不把修订草稿当作提交版申报书。当前仓库实际为 0.3.3 / 184 单测 / 46 fixture / 三 job CI，且只承诺 46 个 fixture 覆盖范围（见 `docs/feature-audit.md` 第 10 节）。

比对对象（2026-12-25 当时）：工作区中的申报书文本（含个人信息，未纳入 Git 仓库，不复制到仓库；仓库内不保存个人联系方式）与当时仓库 `moonrst/`。

处理原则（2026-12-25 当时）：能补齐实现的先补实现+测试；只是陈述数字/命令/状态滞后的，如实更新草稿描述并保留修订记录，不删除申报书承诺，不把未做事项写成已完成。

| 申报书条目 | 申报书原陈述 | 实际仓库（2026-12-25 核对） | 处理结果 |
|---|---|---|---|
| 头部 · 提交数 | "20 个有效提交" | 原申报后仓库已继续提交；本轮新增提交见 `git log` / `CHANGELOG.md` | 已同步申报书为"原申报时 20 个有效提交，后续真实提交记录见 CHANGELOG 与 Git 历史"；未改写历史 |
| 头部 · 包版本 | "包地址 https://mooncakes.io/docs/Xcsa-ee/moonrst （0.2.1）" | mooncakes 最新已发布 `0.3.1`（2026-12-25T10:59:07Z，`latest_version=0.3.1`、`build_status=success`、`checksum=5caf3c42cfa526279aa32fd2becded8851d3c54dbb618c617b6b9200bcc750ed`）；`moon.mod` 版本 `0.3.1`；历史 0.3.0（2026-12-20T15:12:28Z）与当前 HEAD 差异仅新增测试/场景/文档，`src/` 生产代码与 `cmd/` 未变 | 申报书与 README 同步为 0.3.1 已发布；脱敏验收基准见 `docs/proposal-acceptance-baseline.md`，修订 diff 见 `docs/proposal-revision-diff.md` |
| §二 · 对拍 fixture 数 | "31 个 fixture" | 当前 `tests/fixtures/` 39 个 fixture（37 passed / 2 skipped / 39 total） | 申报书更新为 39，并保留原申报口径说明 |
| §四 · 工程测试数 | "129 单测、31 fixture" | 当前 `moon test --target wasm-gc` 为 154/154（本轮新增 4 条验收审计测试）；39 fixture | 申报书更新为 154 单测、39 fixture，实际输出见 README/docs |
| §三 · 场景 1 命令 | "调用 `rst2html doc.rst --fragment`" | CLI 实际入口为 `moon run cmd/rst2html --target wasm-gc -- doc.rst --fragment`（或打包后的可执行名 `rst2html`）；`examples/scenario_1/run.sh` 逐文件执行该命令 | 申报书场景 1 更新为实际入口命令并指向 `examples/scenario_1/`；场景 1 输出与预期一致，无功能缺口 |
| §三 · 场景 2 | "`rst2html <in.rst> [-o out.html]` 配合 `examples/batch.sh` 递归转换目录，读写失败均非零退出" | `examples/scenario_2/run.sh` 实测 batch 成功、单文件 `-o` 成功、读失败 exit=1、写失败 exit=1 | 一致，无需改实现；输出见 `docs/scenario-run-output.txt` |
| §三 · 场景 3 | "`@rst.to_html(source, standalone=false)`；`parse()` 另返回文档树与诊断" | `examples/scenario_3` 实测 fragment 模式、`parse()` messages 与 `system-message` | 一致，无需改实现 |
| §四 · 核心功能 L1 | 行切分、CRLF/CR 归一、BOM 剥离、制表符 8 列展开、公共缩进剥离 | `src/rst/preprocess.mbt` 全部实现；原有 F1.1–F1.5 测试，本轮新增 `F1.6 BOM 剥离` | 已补齐 BOM 显式断言；全部有对应测试 |
| §四 · L2 块级与显式 | 节/标题、段落、各类列表、块引用、行块、字面块、doctest、表格；注释、链接目标、脚注引文、替换定义、指令分派 | `src/rst/block*.mbt`、`explicit.mbt`、`markup*.mbt`、`table*.mbt`、`parser.mbt` 实现；F2.1–F2.21、F3.*、F4.* 覆盖 | 一致，无缺口 |
| §四 · L2 指令 | 9 种提示块及 `admonition`/`image`/`figure`/`code`/`table`/`csv-table`/`list-table`/`contents`/`sectnum`/`class`/`header`/`footer`/`title`/`line-block`/`default-role`/`role`/`raw`/`target-notes`/`unicode`/`meta` | `src/rst/directives*.mbt`、`meta.mbt`、`include.mbt`、`explicit.mbt` 全部实现；本轮新增 `F3.4 九种标准提示块全部可解析` 断言全部 9 种 | 一致；`unicode` 为替换定义中的码位转义（`.. |u| unicode:: 0xA9`），由 `defects_wbtest.mbt` 与新版测试覆盖 |
| §四 · L2 行内 | 强调加粗、行内字面、解释文本与角色、命名/匿名/内联引用、脚注引文引用、替换引用、上下标、转义、未闭合恢复、不嵌套 | `src/rst/inline*.mbt`、`markup.mbt`、`roles_state.mbt` 实现；F4.1–F4.13 与 fixture 31 | 一致，无缺口 |
| §四 · L3 | 替换展开（深度 8）、引用解析、脚注编号与符号序列、目录、节编号、target-notes 反向脚注 | `src/rst/transform*.mbt`、`toc.mbt`、`docinfo.mbt` 实现；本轮新增循环替换诊断与符号脚注序列断言；F5.*、B* 覆盖 | 一致，无缺口 |
| §四 · L4 | 标签与类名映射、`& < >` 转义、standalone/fragment、class/id、colspan/rowspan、诊断渲染、meta 写 head | `src/rst/html*.mbt` 实现；F6.1–F6.6、meta 测试、fixture 30 | 一致，无缺口 |
| §四 · 工程 | "129 单测、31 fixture、CLI 端到端、工程自检、双 job CI、示例、Apache-2.0" | 154 单测、39 fixture、`tests/cli_test.py`、`tests/engineering_check.py`、`.github/workflows/ci.yml` 双 job、`examples/`（含 3 个 scenario）、`LICENSE` Apache-2.0 | 数字更新为 154/39；其余一致 |
| §五 · 5.1 最终范围 | 0.3.0 完成 RST 规范完整兼容，规范不兼容项 0 条，允许差异仅 A 类 15 条 | `tests/allowed-differences.md` 当前 A 类登记、B 类 0 条、C 类 0 条；`tests/diff.py` 37 passed / 2 skipped / 39 total | 一致；2 个 SKIP 为错误路径约定，原因已登记 |
| §五 · 5.2 B1–B9 | 分阶段 0.3.0/0.4.0/0.5.0 实现 B1–B9 | 仓库实际已在 0.3.0 全部实现 B1–B9（见 README 完成清单、`b_features_wbtest.mbt` 15 条、fixture 32–39） | 申报书更新为"0.3.0 已全部实现"；不删减承诺，阶段号说明保留为历史计划 |
| §六 · 实现路径 | L1 预处理 → L2 三态机文档树 → L3 变换 → L4 渲染；46 种节点标签、逐 token 对拍与工具脚本 | `src/rst/` 文件与 `docs/DESIGN.md` 记录一致；对拍与工程脚本存在 | 一致 |
| §七 · 参考说明 | flying-sheep/rust-rst 标注 "Apache-2.0" | 其 crate 与 `THIRD_PARTY_NOTICES.md` 核对为 "MIT OR Apache-2.0" 双许可 | 申报书与 `THIRD_PARTY_NOTICES.md` 统一为双许可；未复制源码 |
| §八 · 验收状态 | "20 个有效提交…CI 双 job 均 success…test 129/129…diff.py 29 PASS + 2 SKIP / 31…消费方仅依赖 mooncakes 0.2.1" | 当前 154/154、39 fixture 37 PASS/2 SKIP；最新 CI 记录见 README；消费方验证历史 0.3.0 已有记录 | 申报书同步为当前可核对数字与 CI 链接；历史 0.2.1 数据保留为"原申报时状态"并注明已过期 |

## 修订记录

- 2026-12-25（历史记录，见顶部更正）：当时记录称按上表更新了本地申报书文本中的提交数、包版本、fixture 数、单测数、场景命令、B1–B9 阶段状态、rust-rst 许可证写法与验收状态；实际对应当前仓库外修订草稿/对齐存档，**工作区 `moonrst-项目申报书.md` 现仍是 0.2.1 旧版且本轮未修改**。申报书含个人信息版本仍在仓库外，不提交到公开仓库；**脱敏后的对齐存档为 `docs/proposal-acceptance-baseline.md`（不是提交版申报书），历史对齐 diff 见 `docs/proposal-revision-diff.md`**。
- 2026-12-25 收尾轮补充：0.3.1 已发布（2026-12-25T10:59:07Z，`build_status=success`）；`moon.mod` version 已为 `0.3.1`；tag `v0.3.1` 指向发布后 HEAD；申报书包版本同步更新为 0.3.1 已发布。
- 未发现申报书承诺“拟实现的核心功能”中缺实现且既没有移入未完成清单的条目；本轮对原测试未显式断言的 BOM、9 种提示块、循环替换、符号脚注序列补了 4 条真实计算测试（`src/rst/acceptance_audit_wbtest.mbt`）。
