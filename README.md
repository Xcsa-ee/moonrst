# moonrst — 纯 MoonBit 的 reStructuredText 解析器 + HTML5 渲染器

[![ci](https://github.com/Xcsa-ee/moonrst/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/Xcsa-ee/moonrst/actions/workflows/ci.yml)

moonrst 将 reStructuredText（RST）文本解析为文档树，并渲染为 HTML5（完整文档或 body 片段）。解析、变换与渲染逻辑全部用 MoonBit 编写，运行时不依赖 Python/docutils，也不启动外部进程。

- 仓库：<https://github.com/Xcsa-ee/moonrst>
- mooncakes：<https://mooncakes.io/docs/Xcsa-ee/moonrst>（最新发布 `0.3.3`）
- 许可证：Apache-2.0（见 [LICENSE](LICENSE)）
- 更新日志：[CHANGELOG.md](CHANGELOG.md)

## 目标

以 docutils 0.23.1 的 html5 writer 为行为基准，覆盖 reStructuredText 的块级结构、显式标记/指令与行内标记，输出与 docutils 结构一致的 HTML5。数据流固定为四层：

```text
输入 String
  → [L1] 行预处理（换行统一 / 制表符展开 / 尾随空白 / 公共缩进）
  → [L2] 块级解析（Body / Explicit / Text 状态机）+ 行内解析
  → [L3] 变换（替换展开、引用解析、脚注编号、目录、节编号、docinfo）
  → [L4] HTML 渲染（文档树 → HTML 字符串）
```

正确性通过 docutils 0.23.1 实测输出做差分对拍（`tests/diff.py`）；允许的输出差异与当前验证覆盖边界登记在 [tests/allowed-differences.md](tests/allowed-differences.md)。

## 功能范围

| 层 | 内容 |
|---|---|
| L1 | 行切分、尾随空白、制表符 8 列展开、`\r\n`/`\r` 归一、BOM、公共缩进剥离、空行归一 |
| L2 块级 | 节与标题（含上下装饰线、层级冲突检测）、段落、项目符号/枚举/定义/字段/选项列表、块引用、行块、字面块、doctest、过渡线、网格表、简单表 |
| L2 显式与指令 | 注释、超链接目标、脚注与引文、替换定义（含 `unicode` 码位转义、`date` 宿主时钟）、指令分派；提示块、`admonition`、`image`、`figure`、`code`/`code-block`、`parsed-literal`、`math`、`rubric`、`topic`、`sidebar`、`epigraph`/`pull-quote`/`highlights`、`container`、`compound`、`contents`（含 `:backlinks:`/`:local:`）、`sectnum`、`table`、`csv-table`、`list-table`、`replace`、`target-notes`、`raw`（html 格式；`:file:` 受控读取、`:url:` 由宿主注入 fetcher）、`include`（受控只读）、`class`、`header`、`footer`、`title`、`line-block`、`default-role`、`role`、`date`（宿主注入时钟）、`meta` |
| L2 行内 | 强调/加粗、行内字面、解释文本与角色词序、命名/匿名/内联引用、脚注与引文引用、替换引用、上下标、缩写、行内数学/代码/原文、转义、未闭合恢复；行内标记不可嵌套 |
| L3 | 替换展开（深度上限 8）、引用解析（命名 / 匿名 FIFO / 内联）、脚注编号与符号序列、目录与回链、节编号、`target-notes`、docinfo 提升 |
| L4 | 元素→标签映射、转义、standalone/fragment、class/id、表格 `thead/tbody`/`colspan`/`rowspan`、诊断渲染、`meta` 写入 `<head>` |

仓库当前包含 49 个对拍 fixture 与 185 条 MoonBit 单元测试；`tests/diff.py` 结果为 `47 passed, 0 failed, 2 skipped, 49 total`（2 个 skip 为错误路径约定，4 个 error-path 与 2 个 project-only 用例走专用断言，原因见 `tests/allowed-differences.md`）。未纳入 fixture 的 RST 构造尚未逐一验证，不做逐项兼容承诺。

## 安装

要求 MoonBit 工具链，最低 `moonc 1.0.0-rc3`。CI 通过仓库根目录的 [`.moonbit-version`](.moonbit-version) 固定工具链为 `1.0.0-rc3+59b6157b9`，并在 `wasm-gc` job 里显式断言 `moon version --all` 报出的 `moonc` 版本满足 `>= 1.0.0-rc3`（主版本/次版本/补丁语义比较，`1.0.0` 正式版与更高的 `rcN` 同样通过），同时把 `moon version --all` 的输出存成 `moon-version.txt` 作为构建 artifact（`actions/upload-artifact@v4`）供复核。

作为依赖使用（mooncakes）：

```bash
moon add Xcsa-ee/moonrst@0.3.3
```

从源码构建与测试：

```bash
git clone https://github.com/Xcsa-ee/moonrst.git
cd moonrst
moon update
moon build --target wasm-gc
moon test --target wasm-gc
```

`moon.mod` 的 `preferred_target = "wasm-gc"`。`moon build --target native` 需要 C 工具链（Linux 使用 gcc；Windows 需要 MSVC Build Tools 与 Windows SDK），由 CI 的 native job 在 Ubuntu 上验证。

如需手动安装与 CI 相同的固定工具链：

```bash
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash -s -- "$(cat .moonbit-version)"
```

## 用法

### 库 API

```moonbit
let html = @rst.to_html(source, standalone=true)   // 完整 HTML 文档
let body = @rst.to_html(source, standalone=false)  // 仅 body 片段
let doc  = @rst.parse(source)                      // 文档树 + messages

let doc2 = @rst.parse_with(
  source,
  base_dir="docs",                 // include / raw :file: 的根目录限制
  clock=Some(() -> @rst.DateTime::new(2026, 12, 19)),
  url_fetcher=Some(url => None),   // raw :url: 由宿主提供；未提供时受控拒绝
)
```

- `Document.messages` 保存解析/变换阶段的诊断文本，渲染时同一批诊断会落到 `system-message` 节点。
- `@rst.render_document(doc, standalone=false)` 可将已解析的文档树渲染为 HTML。
- 公开 API 集中在 `src/rst/api.mbt` 与 `src/rst/load.mbt`：`parse`、`parse_with`、`render_document`、`to_html`、`to_html_with`、`parse_iso_date`、`DateTime` 及文档树类型（`Document`、`RstBlock`、`Inline` 等）。
- `include` / `raw :file:` 受 `base_dir` 路径守卫约束；`raw :url:` 与 `date` 替换分别通过 `url_fetcher` / `clock` 由宿主显式注入，默认不联网、不读取系统时钟。

### 命令行

```text
moon run cmd/rst2html --target wasm-gc -- <in.rst> [-o out.html] [--fragment]
```

```bash
moon run cmd/rst2html --target wasm-gc -- doc.rst            # 输出到 stdout
moon run cmd/rst2html --target wasm-gc -- doc.rst -o out.html
moon run cmd/rst2html --target wasm-gc -- doc.rst --fragment  # 只输出 body 片段
```

- 读取失败或写入失败时打印错误并以非零码退出；无参数或未知选项按用法错误退出（码 2）。
- CLI 以输入文件所在目录作为 `base_dir` 传给 `include` / `raw :file:`；默认不提供网络 fetcher（`raw :url:` 输出受控诊断）。
- 设置环境变量 `MOONRST_TODAY=YYYY-MM-DD` 可固定 `date` 替换所用日期，便于可复现输出。

## 示例

`examples/` 下提供可直接运行的示例（Windows PowerShell 与 Unix sh 各一套）：

| 示例 | 命令 |
|---|---|
| 单文件转换 | `sh examples/single.sh` 或 `pwsh examples/single.ps1` |
| 目录批量转换（完整 HTML） | `sh examples/batch.sh` 或 `pwsh examples/batch.ps1` |
| HTML5 片段批量转换 | `sh examples/batch_fragment.sh` 或 `pwsh examples/batch_fragment.ps1` |
| 诊断样例（`Document.messages` 与 `system-message`） | `moon run examples/diagnostics` |
| 库 API 最小样例 | `moon run examples/fragment_api --target wasm-gc` |
| 场景 1：静态文档站生成 | `sh examples/scenario_1/run.sh` |
| 场景 2：流水线批量转换 | `sh examples/scenario_2/run.sh` |
| 场景 3：应用内即时渲染 | `sh examples/scenario_3/run.sh` |

库 API 最小样例输出（`moon run examples/fragment_api --target wasm-gc`）：

```text
standalone=false output:
<p><em>emphasis</em> and <strong>strong</strong>.</p>

fragment is body-only: true
standalone starts with <!DOCTYPE html>: true
```

最小输入样例 `examples/samples/hello.rst` 的片段输出：

```bash
moon run cmd/rst2html --target wasm-gc -- examples/samples/hello.rst --fragment
```

```html
<p>A minimal sample used by <span class="docutils literal">examples/single.ps1</span> and <span class="docutils literal">examples/batch.ps1</span>.</p>
<section id="inline-markup">
<h2>Inline markup</h2>
<p><em>emphasis</em>, <strong>strong</strong>, <span class="docutils literal">literal</span>，以及外部链接 <a class="reference external" href="https://www.moonbitlang.com">MoonBit</a>。</p>
</section>
<section id="lists-and-code">
<h2>Lists and code</h2>
<ul class="simple">
<li><p>first item</p>
</li>
<li><p>second item</p>
</li>
</ul>
<pre class="code text literal-block"><code>rst2html in.rst -o out.html</code></pre>
</section>
```

## 测试

```bash
moon fmt --check
moon check --target wasm-gc --deny-warn
moon build --target wasm-gc
moon test --target wasm-gc

python --version                    # 需要 Python 3；CI 使用 Python 3.12，本机实测 3.14.6
python -m pip install docutils==0.23.1
python tests/cli_test.py            # CLI 端到端
python tests/engineering_check.py   # 示例实跑 + CI/README/许可证/对拍登记自检
python tests/diff.py                # 与 docutils 0.23.1 逐 token 对拍
```

- Python 对拍与验证脚本需要 Python 3 及 `docutils==0.23.1`。CI 的 `docutils` job 使用 Python 3.12 并执行 `python -m pip install "docutils==0.23.1"`；2026-12-31 本机验收使用 Python 3.14.6 实测。
- MoonBit 单元测试位于 `src/rst/*_wbtest.mbt` 与 `cmd/rst2html/cli_wbtest.mbt`，覆盖 F1–F6 与 B1–B9 核心路径，共 185 条。
- `tests/fixtures/*.rst` 共 49 个对拍用例；`tests/diff.py` 需要 `docutils==0.23.1`，当前结果为 `47 passed, 0 failed, 2 skipped, 49 total`。2 个 SKIP（`15-date`、`19-roles-unknown`）为错误路径差异约定，`43`–`46` 为 error-path 用例（比对诊断文本与恢复内容），`38`/`39` 为 project-only 用例，`47`–`49` 覆盖 unicode 替换定义、未闭合行内恢复、pull-quote/highlights，详见 [tests/allowed-differences.md](tests/allowed-differences.md)。
- `tests/engineering_check.py` 不再只做文本存在性检查：它在系统临时目录里实跑 `single.sh`、`batch.sh`、`batch_fragment.sh`、`scenario_1/run.sh`、`scenario_2/run.sh`、`scenario_3/run.sh`、`moon run examples/diagnostics` 与 `moon run examples/fragment_api`，逐条断言退出码、生成文件、关键 HTML 片段、诊断计数与脚本报告行。
- CI 配置见 [.github/workflows/ci.yml](.github/workflows/ci.yml)：`wasm-gc`（版本记录/断言 + fmt/check/build/test/路径守卫/覆盖率汇总）、`native`（build/test）与 `docutils`（cli_test/engineering_check/diff）三个 job，均固定使用 `.moonbit-version` 指定的工具链。
- 覆盖率统计（非门槛）：`moon test --target wasm-gc --enable-coverage` 后执行 `moon coverage report -f summary`（CI 同步执行）。当前汇总为 `4079/4855`（约 84.0%；`src/rst` 库代码 3610/4302 约 83.9%，含未纳入 `wbtest` 的 CLI / 示例入口）。行覆盖率不等同于规范覆盖：49 个对拍 fixture 之外的 RST 构造仍按本文“已知不支持项与边界”处理，不做逐项兼容承诺。

## 项目结构

```text
moon.mod                    模块元数据（Xcsa-ee/moonrst，Apache-2.0）
.moonbit-version            CI 固定的 MoonBit 工具链版本
cmd/rst2html/               CLI 入口
src/rst/                    库实现（L1–L4、文档树与公开 API）
  preprocess.mbt            L1 行预处理
  parser.mbt / block*.mbt / markup*.mbt / explicit.mbt / directives*.mbt / table*.mbt
  inline*.mbt / roles_state.mbt
  transform*.mbt / toc.mbt / docinfo.mbt
  html*.mbt / node.mbt / api.mbt / load.mbt / include.mbt / util.mbt / id.mbt
examples/                   可运行示例与场景脚本
tests/                      对拍 fixture 与 Python 验证脚本
docs/                       设计与验证文档
```

更多文档：

- [docs/status-2026-12-31.md](docs/status-2026-12-31.md)：2026-12-31 验收快照前的**唯一当前口径**（HEAD、185 单测、49 fixture、3 job CI、最新 run、mooncakes manifest、覆盖率与日期）。
- [docs/DESIGN.md](docs/DESIGN.md)：关键选型、模块职责、技术难点与扩展点。
- [docs/feature-audit.md](docs/feature-audit.md)：申报书“拟实现的核心功能”逐条映射到源码符号 / 测试名 / README 小节（含 §4 → 源码 → 测试/fixture/CI → 状态矩阵、§5.1 声明边界与快照数字差异）。
- [docs/verify-2026-12-31.txt](docs/verify-2026-12-31.txt)、[docs/verify-output.txt](docs/verify-output.txt)、[docs/ci-evidence.md](docs/ci-evidence.md)、[docs/publish-evidence.md](docs/publish-evidence.md)：2026-12-31 本地实跑输出、历史验证输出、CI 与发布记录。
- [docs/acceptance-snapshot-2026-12-31.md](docs/acceptance-snapshot-2026-12-31.md)：验收快照审计（git 状态/远端、匿名 API、无个人路径、数字一致性与最终 CI run 记录）。
- [tests/allowed-differences.md](tests/allowed-differences.md)：允许差异与验证覆盖边界。
- [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)：第三方来源与许可证说明。

> `docs/` 中另有按日期归档的验收过程材料（`acceptance-*`、`demo-*`、`reverify-*`、`publish-evidence.md` 等）；其中的版本号、CI run、测试数和演示基线均为当时快照，**最新状态统一以 [docs/status-2026-12-31.md](docs/status-2026-12-31.md) 为唯一当前口径**，并与本 README、`CHANGELOG.md`、GitHub Actions 页面保持一致；历史提交与 tag 不作改写。已加注“历史快照”横幅的文档不再代表当前数字（如 `docs/DESIGN.md` 已同步当前数字，`docs/ci-evidence.md`、`docs/verify-output.txt`、`docs/verification-capability.md`、`docs/proposal-*`、`tests/allowed-differences.md` 等已按此处理）。

## 已知不支持项与边界

- 不做 Sphinx 扩展：`:ref:`、`:doc:`、toctree、domain 等均不在范围（不属于 reStructuredText 规范）。
- 不做本地化：仅支持英文指令名与角色名。
- 不做非 HTML writer（LaTeX / ODT / man 等）。
- 默认不联网：`raw :url:` 仅在宿主注入 `url_fetcher` 时可用（仅 http/https，大小上限 200000 字符）；CLI 默认受控拒绝。
- `raw` 指令只支持 `html` 格式；其它格式在 HTML 输出中丢弃。
- MathML 不输出，数学内容保留 TeX 原文。
- 角色表（`.. role::` / `.. default-role::`）为解析器级状态，每次 `parse()` 入口重置。
- 当前在 49 个对拍 fixture 覆盖范围内验证；未覆盖的 RST 构造可能存在输出差异或尚未实现，已登记的差异与行为边界见 [tests/allowed-differences.md](tests/allowed-differences.md)。
- **与申报书 §5.1 的口径差异**：工作区《moonrst-项目申报书.md》（未纳入 Git、本轮未修改，内容仍是 0.2.1 旧快照：129 单测 / 31 fixture / 20 提交 / 2 个 CI job）§5.1 写有“完整兼容、规范不兼容项 0 条”；本仓库 README 只承诺**现有 49 个对拍 fixture 覆盖范围**内与 docutils 0.23.1 的差异结果（47 pass / 0 fail / 2 skip，另有 4 个 error-path 与 2 个 project-only 专用断言），对未覆盖构造不做逐项兼容承诺。二者不是同一口径，详细边界见 [docs/feature-audit.md](docs/feature-audit.md) 第 9–10 节与 [docs/status-2026-12-31.md](docs/status-2026-12-31.md)。

## 参考实现与许可证

- **行为基准**：Docutils 0.23.1（Python，主体公有领域，例外文件许可见 `THIRD_PARTY_NOTICES.md`）。仅以其官方文档与实测输出为对拍基准，未复制源码、CSS、DTD 或测试数据。
- **分层参考**：flying-sheep/rust-rst（MIT OR Apache-2.0 双许可）。仅参考 `parser → document_tree → renderer` 的分层与文档树组织思路，未复制代码或资源。
- **唯一第三方依赖**：`moonbitlang/x@0.5.7`（Apache-2.0），仅使用 `moonbitlang/x/fs` 子包做受控文件读写，未修改其源码。
- 本项目以 **Apache-2.0** 发布，全文见 [LICENSE](LICENSE)；第三方声明见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 发布与状态

- mooncakes 最新发布：`0.3.3`（发布 `2026-12-31T18:14:30+08:00`，manifest `build_status=success`，包 `checksum=0b913dfc2af6edf008383f84fe7fc812a63556690640e713656e16e5b4a9e812`），包页 <https://mooncakes.io/docs/Xcsa-ee/moonrst>；本仓库当前版本同为 `0.3.3`。
- 发布包 `_build/publish/Xcsa-ee-moonrst-0.3.3.zip` 为 940,560 字节，其 SHA-256 与 manifest `checksum` 逐字节一致；解包后与发布时 `git archive HEAD` 逐文件比对为 155/155 一致（换行归一化后 0 差异），zip 按打包规则省略 `.github/`、`.gitignore`、`.moonbit-version`。tag `v0.3.3`（annotated）指向 `389bd60`；2026-12-31 验收收尾及补充回归后，当前 HEAD 相对 tag 只差文档（`README.md`、`CHANGELOG.md`、`docs/`）、验证脚本 `tests/engineering_check.py`、新增用户侧回归 fixture `tests/fixtures/47`–`49` 与单测文件 `src/rst/f3_f4_wbtest.mbt` 新增 1 条用例，`cmd/`、`moon.mod`、`tests/diff.py`、`tests/cli_test.py` 与非测试源码未变，**生产代码与发布包一致**；版本保持 `0.3.3`，不发布 `0.3.4`，也不移动 `v0.3.3`。
- 干净消费方实测：仓库外 `moon new consumer` → `moon add Xcsa-ee/moonrst@0.3.3`（日志含 `Downloading Xcsa-ee/moonrst@0.3.3`）→ `cmd/main/moon.pkg` 导入 `Xcsa-ee/moonrst/src/rst` → `moon build --target wasm-gc` 与 `moon run cmd/main --target wasm-gc` 退出码均为 0，`@rst.parse` 得到 `title_promoted=true`、0 条诊断，`@rst.to_html(..., standalone=false/true)` 分别给出 body-only 片段与带 `<!DOCTYPE html>` 的完整文档，`<em>`/`<ul class="simple">` 等结构正确。
- GitHub 仓库默认分支 `master`，CI 状态见 <https://github.com/Xcsa-ee/moonrst/actions>；0.3.3 的 `master` 与 tag 运行均三个 job（`wasm-gc` / `native` / `docutils`）success，`moon-version-wasm-gc` artifact 可在对应 run 页面下载。最新 run id、head SHA 与 artifact 记录见 [docs/status-2026-12-31.md](docs/status-2026-12-31.md)。
- 演示与录屏：脚本与命令清单见 [docs/demo-script.md](docs/demo-script.md)。0.3.3 起 `docs/` 只保留三个场景的小体积补充录屏（`demo-recording-3b1b238-scenario-1..3.mp4`，合计约 200 KB）；四个历史大录屏（`demo-recording-0.3.0.mp4`、`demo-recording-311db21-full.mp4`、`demo-recording.mp4`、`demo-synthetic-not-recording.mp4`，合计约 4.1 MiB）已从工作树移除，以减小仓库与发布包体积（发布包由 4,930,617 字节降到 937,148 字节），仍可在 git 历史中取回（见 `docs/demo-script.md` 的取回命令）。
- 验收过程中的历史记录与设计文档归档在 `docs/` 目录。
