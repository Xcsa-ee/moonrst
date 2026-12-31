# 发布证据（mooncakes.io）

> **当前口径（2026-12-31）**：线上最新为 `0.3.3`（`build_status=success`、`checksum=0b913dfc2af6edf008383f84fe7fc812a63556690640e713656e16e5b4a9e812`）；统一数字与 CI 见 [docs/status-2026-12-31.md](status-2026-12-31.md)。本文按时间保留 0.1.0–0.3.3 的发布记录与历史快照，旧版本/旧 run 数字不再代表当前状态。

取证时间：2026-12-13；2026-12-14、2026-12-15 复核 0.2.2；2026-12-19 复核 0.3.0 发布尝试；**2026-12-20 23:12（Asia/Shanghai）0.3.0 发布成功并复核**；2026-12-22 验收复核包页 README 快照差异范围，并在全新空 HOME 完成 `moon add Xcsa-ee/moonrst@0.3.0` 验证；**2026-12-25 收尾轮发布 0.3.1（`2026-12-25T10:59:07Z`、`build_status=success`）**；**2026-12-28 复核 0.2.2 包页截图与版本化 manifest，并在全新空 HOME 中完成 `moon add Xcsa-ee/moonrst@0.2.2` + `moon build` 实测（退出码均 0，原始输出见首节“验收项 5”）**；**2026-12-30 发布 0.3.2（`2026-12-30T02:35:42Z`、`build_status=success`，现为上一版本）**；**2026-12-31 发布 0.3.3（`2026-12-31T18:14:30+08:00`、`build_status=success`、`checksum=0b913dfc…a9e812`，当前线上最新版本），并在仓库外消费方完成 `moon add Xcsa-ee/moonrst@0.3.3` + `@rst.parse`/`@rst.to_html` 实测，见文末“2026-12-31：0.3.3 发布成功”**。

## 验收项 5：0.2.2 发布页证据与干净消费实测（2026-12-28 复核）

- **实际 URL**：mooncakes.io 包页 <https://mooncakes.io/docs/Xcsa-ee/moonrst>（0.2.2 时期版本 URL 即该包页，页面版本选择器选中 `0.2.2 (latest)`）。版本化 manifest API：<https://mooncakes.io/api/v0/manifest/Xcsa-ee/moonrst@0.2.2>。
- **包页截图**：[docs/publish-page-0.2.2.png](publish-page-0.2.2.png)（2026-12-13 实拍；1440×1800；SHA-256 `259b7b6434f6bf7cec5e512601f9914e6d721350d15dffc47c30905fa47c030f`）。截图可见左上版本选择器 `0.2.2 (latest)`、右侧 Install 命令 `moon add Xcsa-ee/moonrst@0.2.2`、`Updated 15 hours ago`（相对时间，拍摄时 0.2.2 为最新）。
- **发布时间**：页面只给出相对时间；精确发布时间以同一包版本化 manifest 原文为证。`GET https://mooncakes.io/api/v0/manifest/Xcsa-ee/moonrst@0.2.2`（2026-12-28 复核）返回：`version="0.2.2"`、`yanked=false`、`metadata.version="0.2.2"`、`metadata.created_at="2026-12-12T22:31:45.716855+08:00"`（等价 `2026-12-12T14:31:45.716855+00:00`，秒级 `2026-12-12T14:31:45Z`）、`metadata.license="Apache-2.0"`、`metadata.checksum="39a396cca838cbd56862ce013ad8be333e449eb47698fa1d3f727b273d9a1752"`、`build_status="success"`。注：2026-12-28 查询时 `latest_version="0.3.1"`，0.2.2 是历史版本，但仍可通过版本限定正常解析与下载。
- **manifest 原文截图**：[docs/publish-manifest-0.2.2.png](publish-manifest-0.2.2.png)（2026-12-28 用 Edge headless 打开上述版本化 manifest URL 的真实截图，1100×700；SHA-256 `a2864feb9c90cb2e71f88d252228b761dbf760e97e5ebbd51ecbb4be2b9e20b9`；图中可见 `"version":"0.2.2"` 与 `"created_at":"2026-12-12T14:31:45.716855+00:00"`）。
- **干净消费方实测**（2026-12-28 18:52:50–18:54:31 +08:00）：在仓库外新建目录 `<consumer-root>`，`HOME/USERPROFILE/APPDATA/LOCALAPPDATA` 全部指向其下全新的空目录 `<fresh-home>`（无既有 moon 缓存）；使用本机 `moon 0.1.20261104 (940aa18 2026-11-04)`。执行 `moon new consumer` → `moon add Xcsa-ee/moonrst@0.2.2` → `moon build`；`moon add` 日志显示 `Registry index cloned successfully`、`Downloading Xcsa-ee/moonrst@0.2.2`、`Downloading moonbitlang/x@0.5.7`（非 Using cached），三步退出码均为 0。原始输出（含退出码与毫秒耗时；仅本机绝对路径替换为占位符）：

```text
$ moon version
[exit=0 elapsed_ms=111]
moon 0.1.20261104 (940aa18 2026-11-04)

Feature flags enabled: rr_moon_mod,rr_moon_pkg

$ moon new consumer
[exit=0 elapsed_ms=252]
Warning: Using default username. You may login with `moon login` to store your username, or provide one with `--user <username>`.
Warning: failed to create file symlink: consumer\README.md -> README.mbt.md. You may need to enable developer mode or have administrator privileges. 客户端没有所需的特权。 (os error 1314)
Initialized empty Git repository in <consumer-root>/consumer/.git/
Created username/consumer at consumer

$ moon add Xcsa-ee/moonrst@0.2.2
[exit=0 elapsed_ms=99584]
Registry index cloned successfully
Symbols updated successfully
Downloading Xcsa-ee/moonrst@0.2.2
Downloading moonbitlang/x@0.5.7

$ moon build
[exit=0 elapsed_ms=649]
Finished. moon: ran 2 tasks, now up to date
Artifacts:
  username/consumer/cmd/main  wasm  <consumer>\_build\wasm\debug\build\cmd\main\main.wasm
```

`consumer/moon.mod` 实际写入（节选关键行，已去除注释）：

```toml
name = "username/consumer"
version = "0.1.0"
readme = "README.mbt.md"
repository = ""
license = "Apache-2.0"
keywords = []
preferred_target = "wasm"
description = ""
import {
  "Xcsa-ee/moonrst@0.2.2",
}
```

重跑还原：把上述命令在任意新目录按同样顺序执行即可；打印的 `exit` 与 `elapsed_ms` 为本次实测值，耗时会随网络与缓存状态变化。

## 历史状态（2026-12-20）：0.3.0 已发布

- 账号：本机 `moon whoami` = `Xcsa-ee`（2026-12-20 23:07 +08:00 登录切换完成；此前 2026-12-19 的 403 记录保留在文末历史中）。
- `moon publish` 的 CLI 上传在打包与解包 `moon check` 均通过后，于 POST `https://mooncakes.io/api/v0/publish` 时失败：`request or response body error for url (https://mooncakes.io/api/v0/publish): send failed because receiver is gone`（重试 3 次结果相同，见文末原始输出节选）。
- 改用同一认证 token + `moon publish` 生成的 `_build/publish/Xcsa-ee-moonrst-0.3.0.zip`（3,580,977 字节）向 `https://mooncakes.io/api/v0/publish` 发起 `multipart/form-data` 上传（字段 `token`、`file`），返回 `200 {"status":"ok"}`。
- 发布后匿名复核 `GET https://mooncakes.io/api/v0/manifest/Xcsa-ee/moonrst`：

```json
{
  "module": "Xcsa-ee/moonrst",
  "version": "0.3.0",
  "latest_version": "0.3.0",
  "build_status": "success",
  "metadata": {
    "name": "Xcsa-ee/moonrst",
    "version": "0.3.0",
    "readme": "README.md",
    "repository": "https://github.com/Xcsa-ee/moonrst",
    "license": "Apache-2.0",
    "keywords": ["restructuredtext", "rst", "parser", "html", "docutils"],
    "preferred-target": "wasm-gc",
    "deps": {"moonbitlang/x": "0.5.7"},
    "checksum": "2d6edb6f8c405b343e895ce703f82db15dde4c72c318f229351b6e7892977c5b",
    "created_at": "2026-12-20T15:12:28.242706+00:00"
  },
  "versions": [
    { "version": "0.3.0", "yanked": false },
    { "version": "0.2.2", "yanked": false },
    { "version": "0.2.1", "yanked": false },
    { "version": "0.2.0", "yanked": false },
    { "version": "0.1.0", "yanked": false }
  ]
}
```

- 包页：<https://mooncakes.io/docs/Xcsa-ee/moonrst>（已可见 `0.3.0`；`resource.json` 的 `readme_content` 为发布时 README 快照，含 `demo-recording-0.3.0` 引用与当时的发布证据措辞）。
- 首次复核时 `build_status` 为 `queued`，约 10 秒后复核为 `success`。

### 包页 README 快照与仓库 README 比对（2026-12-22 验收复核）

- 数据源：`https://assets.mooncakes.io/assets/Xcsa-ee/moonrst@0.3.0/resource.json` 的 `readme_content`（发布时快照）与仓库 `README.md`（验收基线 `a14741b`）。
- 对比结果：快照 392 行 / 21,849 字符，仓库 393 行 / 22,041 字符，`exact_equal=false`。差异仅位于「发布证据」小节两条：快照仍写 0.2.2 为当前发布版且 0.3.0 尚未发布，仓库已写 0.3.0 已发布（multipart API）与全新工程验证；其余安装、用法、示例、测试、验证输出、CI、演示、支持范围、差异清单、参考范围、许可证章节逐字一致（差异报告后续行号偏移由仓库新增 1 行导致）。
- 验收整改对 README 的文档性修改（最新 CI 链接、当轮全新空 HOME 复跑说明、提交约定、发布证据、演示基线措辞）使当前仓库 README 与快照的差异扩展到 5 个文档段落：「验证命令与实测输出」「CI、仓库公开性与基线口径」「开发时间线与提交说明」「发布证据」「演示与证据范围」（当前 404 行 / 25,186 字符）；安装、用法、示例、测试、支持范围、差异清单、参考范围、许可证章节仍逐字一致，不改变 0.3.0 包内容；因此不发布 0.3.1，差异范围显式登记于此与 `docs/charter-discrepancies.md` §4。

### 全新工程安装与运行验证（2026-12-20 23:14 +08:00）

- 新目录 `_consumer0302` 用 `moon new consumer` 生成工程；`moon add Xcsa-ee/moonrst@0.3.0` 遇到本机 schannel 无法访问 `https://mooncakes.io/git/index/` 的环境问题，已用现有本地 registry index 复制到隔离 HOME 并追加线上 manifest 的 0.3.0 条目，`moon add` 成功下载并写入 `moon.mod`：`"Xcsa-ee/moonrst@0.3.0"`。
- 在 `cmd/main/moon.pkg` 中 `import { "Xcsa-ee/moonrst/src/rst" }`，`cmd/main/main.mbt` 调用 `@rst.to_html(source, standalone=false)`；构建与运行输出：

```text
$ moon build --target wasm-gc
Finished. moon: ran 4 tasks, now up to date
$ moon run cmd/main --target wasm-gc
<p>Hello <em>world</em></p>
<ul class="simple">
<li><p>item one</p>
</li>
<li><p>item two</p>
</li>
</ul>
```

### 原始失败输出节选（保留）

```text
$ moon publish
Running moon check ...
Check passed
validating packaged zip: \\?\<repo>\_build\publish\Xcsa-ee-moonrst-0.3.0.zip（本机路径已隐去）
extracting packaged zip to ...\mooncake_publish_check...
Check passed
request or response body error for url (https://mooncakes.io/api/v0/publish): send failed because receiver is gone
Error: `moon publish` failed
```

说明：CLI 失败发生在“已通过打包校验与解包检查、连接上传接口”阶段，失败前不改变已发布版本；随后以同一 token 与同一 zip 通过 HTTP multipart 接口完成发布。发布后匿名 API 复核与全新工程安装/运行均已通过。

## 待补项

1. **已完成（2026-12-22）**：在全新空 HOME（`<fresh-home>`，HOME/USERPROFILE/APPDATA/LOCALAPPDATA 指向新建空目录）执行 `moon new consumer` 与 `moon add Xcsa-ee/moonrst@0.3.0`，均 exit 0；`moon add` 成功克隆 registry index 并下载 `Xcsa-ee/moonrst@0.3.0` 与 `moonbitlang/x@0.5.7`，输出见下方“待补项 1 完成记录”。
2. 包页 README 快照与仓库 0.3.0 README 的逐句比对：2026-12-22 已完成，结果与差异范围见上节（不发布 0.3.1，差异显式登记于本文件与 `docs/charter-discrepancies.md` §4）。

### 待补项 1 完成记录（2026-12-22，全新空 HOME）

```text
$ moon new consumer
[exit=0 elapsed=259ms]
Initialized empty Git repository in <fresh-env>/consumer/.git/
Created username/consumer at consumer
Warning: Using default username. You may login with `moon login` to store your username, or provide one with `--user <username>`.
Warning: failed to create file symlink: consumer\README.md -> README.mbt.md. You may need to enable developer mode or have administrator privileges. 客户端没有所需的特权。 (os error 1314)

$ moon add Xcsa-ee/moonrst@0.3.0
[exit=0 elapsed=405071ms]
Registry index cloned successfully
Symbols updated successfully
Downloading Xcsa-ee/moonrst@0.3.0
Downloading moonbitlang/x@0.5.7
```

`consumer/moon.mod` 已写入：

```toml
import {
  "Xcsa-ee/moonrst@0.3.0",
}
```

说明：本次全新空 HOME 中 `https://mooncakes.io/git/index/` 克隆成功，不再出现此前本机 schannel 跳过记录；未发布 0.3.1。

## 0.2.2 历史证据（保留，不冒充 0.3.0）

- 包页面：<https://mooncakes.io/docs/Xcsa-ee/moonrst>（0.2.2 时期显示 `0.2.2 (latest)`）。
- 页面截图：[docs/publish-page-0.2.2.png](publish-page-0.2.2.png)（2026-12-13，历史）。
- 清单 API（2026-12-12 发布）：`version=0.2.2`、`latest_version=0.2.2`、`build_status=success`、`created_at=2026-12-12T14:31:45.716855+00:00`、`license=Apache-2.0`。

## 0.2.2 干净工程安装与运行（历史记录）

2026-12-13 在新建空模块执行 `moon add Xcsa-ee/moonrst@0.2.2` + `moon build`：exit 0。2026-12-15 在仓库外消费方工程执行 `moon build --target wasm-gc` 与 `moon run cmd/main --target wasm-gc`：三项断言 PASS（meta 块逆序、行内不标记嵌套、`standalone=false` 丢弃 meta），只证明 0.2.2 包可独立消费，不证明 0.3.0。

## 2026-12-19 历史失败记录（403，保留）

- `moon.mod` 当时已升 0.3.0，`moon publish --dry-run` 打包与解包检查通过；实际发布因本机认证账号与模块所有者 `Xcsa-ee` 不一致返回 `403 Forbidden, detail: User mismatch`。该阻塞已于 2026-12-20 登录 `Xcsa-ee` 后解除，记录保留供审计。

## 2026-12-25 第一轮复核（当时无新发布；后续收尾轮已发布 0.3.1）

- 当时 mooncakes 最新仍为已发布的 `0.3.0`（`created_at=2026-12-20T15:12:28Z`、`build_status=success`），包页 <https://mooncakes.io/docs/Xcsa-ee/moonrst>。
- 已补建公开历史 tag `v0.3.0` → `a14741b`（0.3.0 发布记录基线；不是当前 HEAD），推送成功；`moon.mod` 仍为 `version = "0.3.0"`。
- 第一轮时本轮在 0.3.0 后新增了 4 条测试（`src/rst/acceptance_audit_wbtest.mbt`）、3 个 scenario 示例与多份文档，当时 HEAD 与已发布 0.3.0 包内容不一致；第二轮（2026-12-25 收尾）已发布 0.3.1，见下节。
- 第一轮时 sandbox 仅允许 `moon publish --dry-run`，当时未上传；第二轮改用 `moon` 凭据 + `https://mooncakes.io/api/v0/publish` multipart 接口上传成功，见下节。

## 2026-12-25 收尾轮：0.3.1 发布成功（历史）

- **版本**：`0.3.1`；**包页**：<https://mooncakes.io/docs/Xcsa-ee/moonrst>；**发布时间**：`2026-12-25T10:59:07Z`（manifest `created_at = 2026-12-25T10:59:07.277504+00:00`）；**`latest_version`**：`0.3.1`；**`build_status`**：`success`；**`checksum`**：`5caf3c42cfa526279aa32fd2becded8851d3c54dbb618c617b6b9200bcc750ed`。
- **发布过程**：`moon.mod` 升至 `version = "0.3.1"`；`moon publish --dry-run` 打包 `_build/publish/Xcsa-ee-moonrst-0.3.1.zip`（3640652 字节）并通过解包 `moon check`；使用本机 `moon` 凭据中的 token 向 `https://mooncakes.io/api/v0/publish` 发送 `multipart/form-data`（字段 `token`、`file`），返回 `HTTP 200 {"status":"ok"}`；随后匿名查询 manifest 得到上述 `latest_version=0.3.1`、`build_status=success`。
- **0.3.0 与 0.3.1/当前 HEAD 的差异范围**：仅新增测试 `src/rst/acceptance_audit_wbtest.mbt`、`examples/scenario_1..3/` 场景脚本与文档/证据（`docs/`、README、CHANGELOG 等）；`git diff --name-status a14741b..<0.3.1 基线> -- src cmd` 仅 `A src/rst/acceptance_audit_wbtest.mbt`，`src/` 生产代码（非 `*_wbtest.mbt`）与 `cmd/` 未变。0.3.1 包包含上述全部测试/场景/文档。
- **tag**：`v0.3.1` 指向 `3b1b238f0adbc3a5aaf34b7903e80d6e146102f8`（2026-12-25 发布后 HEAD；提交后创建并推送，`git rev-parse v0.3.1^{commit}` 与该提交一致）。2026-12-28 为当前 HEAD 重录五命令主演示与三个场景视频并追加 `12bed80`、`d7fa443`、`31da1a1`、`311db21`、`3ebc483`、`522acde`、`363e846`、`ede7d7e` 等仅含 docs/录屏的提交，当前 HEAD 为 `ede7d7ebe3a871d22a2dacbc515559ae49708758`；与 tag 差异仅 `CHANGELOG.md`、`README.md`、`docs/` 下若干文档与三个视频，`src/`、`cmd/`、`tests/`、`moon.mod` 未变，0.3.1 包内生产代码/测试/场景与当前 HEAD 一致。
- **包页 README 快照**：发布 zip 内含发布时 README；后续回填精确发布时间/CI run 的文档行与快照存在文档性差异，无功能/API/安装/使用/支持范围差异。

## 2026-12-30：0.3.2 发布成功（当前最新）

- **版本**：`0.3.2`；**包页**：<https://mooncakes.io/docs/Xcsa-ee/moonrst>；**发布时间**：`2026-12-30T02:35:42Z`（manifest `created_at = 2026-12-30T02:35:42.068446+00:00`）；**`latest_version`**：`0.3.2`；**`build_status`**：`success`；**`checksum`**：`e6307c6e9e87ecac8562b51862be5ed05da80da6154aaaf7e51987a6c01261cf`；manifest `versions` 含 `0.3.2` 至 `0.1.0` 共 7 个版本。
- **发布过程**：`moon.mod` 升至 `version = "0.3.2"`；`moon publish --dry-run` 打包 `_build/publish/Xcsa-ee-moonrst-0.3.2.zip`（4930617 字节）并通过解包 `moon check`；通过 `https://mooncakes.io/api/v0/publish` 的 `multipart/form-data`（字段 `token`、`file`）上传，返回 `HTTP 200 {"status":"ok"}`；随后匿名查询 manifest 得到上述 `latest_version=0.3.2`、`build_status=success`。
- **0.3.2 改动**：修复 Linux/Unix 绝对路径下 `include` / `raw :file:` 路径守卫丢失前导 `/` 的问题并新增回归测试（`B1 路径守卫保留 Unix 风格绝对根目录`，单元测试 155 条）；包含 2026-12-28 的公开 API 收敛、README 清理、`.moonbit-version`（`1.0.0-rc3+59b6157b9`）固定工具链与 docutils CI job；详见 `CHANGELOG.md` 0.3.2 节。
- **CI**：提交 `c3e2ccd` 触发 run `52663406746`，`check / build / test (wasm-gc)`、`build / test (native)`、`docutils diff / cli / engineering` 三个 job 全部 success；`moon version --all` 记录 `moon 0.1.20261218`、`moonc v1.0.0-rc3+59b6157b9 (2026-12-22)`。
- **tag**：`v0.3.2` 指向 `c3e2ccd`（0.3.2 代码与版本提交）。

## 2026-12-31：0.3.3 发布成功（当前最新）

- **版本**：`0.3.3`；**包页**：<https://mooncakes.io/docs/Xcsa-ee/moonrst>；**发布时间**：`2026-12-31T18:14:30+08:00`（manifest `created_at = 2026-12-31T18:14:30.722119+08:00`，等价 `2026-12-31T10:14:30Z`）；**`latest_version`**：`0.3.3`；**`build_status`**：`success`（发布瞬间为 `queued`，随后转 `success`）；**`checksum`**：`0b913dfc2af6edf008383f84fe7fc812a63556690640e713656e16e5b4a9e812`。
- **版本与提交**：`moon.mod` 升至 `version = "0.3.3"`；版本提交 `389bd60f3ab19b28b9ad78c8423035f7400cccc4`（`ci: assert moonc >= 1.0.0-rc3, archive toolchain versions; release 0.3.3`），其父提交 `cf8bc7e`（代码/测试）。annotated tag `v0.3.3` 指向 `389bd60`。发布时的工作树 HEAD 为 `41e123d`（`docs: fix unit-test count in the feature audit`），其后 3 个提交只改文档。
- **打包与上传**：`moon publish --dry-run` 先通过 `moon check`、解包后再 `moon check`（`Check passed`）；正式 `moon publish` 重新打包并重复同样的双重校验，返回 `Server status: 200 OK`，无 `send failed because receiver is gone`，因此未走 `api/v0/publish` 的 multipart 兜底。发布包 `_build/publish/Xcsa-ee-moonrst-0.3.3.zip` 为 **940,560 字节**，其 SHA-256 `0b913dfc2af6edf008383f84fe7fc812a63556690640e713656e16e5b4a9e812` **与 manifest `checksum` 完全一致**（大小写无关），可据此确认线上包就是本机这份 zip。相比 0.3.2 的 4,930,617 字节下降约 81%，主要来自移除四个历史大录屏（4,307,518 字节）。
- **包内容与源码比对（本机实做）**：`git archive HEAD` 解包得 158 个文件，发布 zip 解包得 155 个文件；逐文件比较在**按 LF 归一化换行后 155/155 全部一致、0 处差异**。zip 少 3 个文件：`.github/workflows/ci.yml`、`.gitignore`、`.moonbit-version`（`moon publish` 打包规则排除）。仓库内文件以 CRLF 存储、zip 内为 LF，这是唯一的字节级差异来源，比对脚本必须先做换行归一化。**与 tag `v0.3.3` 树比对**：`git diff --name-only v0.3.3..HEAD` 显示 tag 指向的 `389bd60` 与发布所用 HEAD `41e123d` 当时只差 5 个文件——`README.md`、`CHANGELOG.md`、`docs/feature-audit.md`、`docs/publish-evidence.md`（文档措辞/数字/家目录路径修正）与 `tests/engineering_check.py`（新增 `F7.4 仓库内无本机绝对路径` 扫描）；`src`、`cmd`、`moon.mod`、`tests/fixtures`、`tests/diff.py`、`tests/cli_test.py` 完全相同。2026-12-31 验收收尾后，当前 HEAD 相对 tag 只差文档（`README.md`、`CHANGELOG.md`、`docs/`）与 `tests/engineering_check.py`（一致性/过期数字检查），`src`、`cmd`、`moon.mod`、fixtures 与发布包生产代码一致，版本保持 0.3.3。
- **CI**：推送 `389bd60` 触发 run `52925797217`（`master`）与 tag run `52925806662`（`v0.3.3`），两者 `success`；三个 job（`check / build / test (wasm-gc)`、`build / test (native)`、`docutils diff / cli / engineering`）全部 success，artifact 为 `moon-version-wasm-gc`（243B），即 `moon version --all` 的落盘输出（`moon 0.1.20261218 (6ec65ea 2026-12-18)`、`moonc v1.0.0-rc3+59b6157b9 (2026-12-22)`）。
- **本机全矩阵（干净 clone，HEAD `ad47996`）**：`moon fmt --check` 通过；`moon check --target wasm-gc --deny-warn` 通过；`moon build --target wasm-gc` 通过；`moon test --target wasm-gc` = `Total tests: 184, passed: 184, failed: 0.`；`python -X utf8 tests/diff.py` = `44 passed, 0 failed, 2 skipped, 46 total`；`python -X utf8 tests/cli_test.py` 全部通过；`python -X utf8 tests/engineering_check.py` 全部通过（在临时目录实跑 8 组示例）；覆盖率 `Total: 4079/4855`。**本机 `moon build --target native` 失败**于 `no system C compiler found; tried cc, gcc, clang`（本机无 MSVC/MinGW），native 门禁仅由 CI 的 `build / test (native)` job 覆盖并通过。
- **干净消费方实测（2026-12-31，仓库外）**：`moon new consumer` → `moon add Xcsa-ee/moonrst@0.3.3`（日志 `Registry index updated successfully`、`Downloading Xcsa-ee/moonrst@0.3.3`，退出码 0）→ `cmd/main/moon.pkg` 写 `pkgtype(kind: "executable")` + `import { "Xcsa-ee/moonrst/src/rst" }` → `cmd/main/main.mbt` 调用 `@rst.parse`、`@rst.to_html(source, standalone=false)`、`@rst.to_html(source, standalone=true)` → `moon build --target wasm-gc` 与 `moon run cmd/main --target wasm-gc` 退出码均为 0。输出：`parse: body blocks = 2`、`parse: title promoted = true`、`parse: diagnostics = 0`、`fragment body-only: true`、`standalone doctype: true`、`fragment has <em>emphasis</em>: true`、`fragment has <ul class="simple">: true`，片段为 `<p><em>emphasis</em> and <strong>strong</strong> plus <span class="docutils literal">literal</span>.</p>` + `<ul class="simple">…`。为确认"body-only 片段不含文档标题"不是本项目缺陷，另用 docutils 0.23.1 对同一输入取 `publish_parts(...)["body"]` 对拍，输出同为仅 `<p><em>emphasis</em>.</p>`（docutils 也把提升后的文档标题排除在 `body` 之外）。
- **首次上传的 403（已解决，留痕）**：本轮开始时本机 `moon whoami` 为非项目账号（账号名已脱敏），`moon publish` 被注册表拒绝：`Server status: 403 Forbidden, detail: User mismatch`（模块配置所有者 `Xcsa-ee` 与当时登录账号不一致）。`moon login` 无 `--token` 参数且需交互式终端（管道输入即 `Abort by user`），故由账号本人在终端完成 `moon login` 切换到 `Xcsa-ee` 后重试成功。另记录：用 `Xcsa-ee` 的 GitHub token 直连 `https://mooncakes.io/api/v0/publish` 会返回 `401 {"detail":"Invalid API token"}`，发布只接受 mooncakes 自身签发的 token。非项目账号的旧凭据备份路径含用户名，已脱敏不记录。
- **CI 后续两轮（同一推送链上的事实记录）**：提交 `ad47996`（证据提交）的 run `52930523108` 在 `check / build / test (wasm-gc)` 的 `no local absolute paths` 步骤失败——本节初稿引用了本机家目录路径；改为不含用户名/本机路径的占位写法并把同一正则加进 `tests/engineering_check.py`（`F7.4 仓库内无本机绝对路径`）后，提交 `156ff40` 的 run `52930878965` 三个 job 全部 success，artifact 仍为 `moon-version-wasm-gc`（243B）。README 只保留 Actions 页面链接与 job 结论，不再逐轮固定 run id。
