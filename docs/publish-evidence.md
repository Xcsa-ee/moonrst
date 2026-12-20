# 发布证据（mooncakes.io）

取证时间：2026-12-13；2026-12-14、2026-12-15 复核 0.2.2；2026-12-19 复核 0.3.0 发布尝试；**2026-12-20 23:12（Asia/Shanghai）0.3.0 发布成功并复核**。

## 当前状态（2026-12-20）：0.3.0 已发布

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

- 包页：<https://mooncakes.io/docs/Xcsa-ee/moonrst>（已可见 `0.3.0`，并出现当前 README 的 `demo-recording-0.3.0` 引用）。
- 首次复核时 `build_status` 为 `queued`，约 10 秒后复核为 `success`。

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
validating packaged zip: \\?\E:\光的项目\moonrst\_build\publish\Xcsa-ee-moonrst-0.3.0.zip
extracting packaged zip to ...\mooncake_publish_check...
Check passed
request or response body error for url (https://mooncakes.io/api/v0/publish): send failed because receiver is gone
Error: `moon publish` failed
```

说明：CLI 失败发生在“已通过打包校验与解包检查、连接上传接口”阶段，失败前不改变已发布版本；随后以同一 token 与同一 zip 通过 HTTP multipart 接口完成发布。发布后匿名 API 复核与全新工程安装/运行均已通过。

## 待补项

1. 在全新空 HOME 且能正常访问 `https://mooncakes.io/git/index/` 的环境执行一次 `moon add Xcsa-ee/moonrst@0.3.0`，把输出追加到本节（本次隔离 HOME 的首次 `moon add` 已下载 0.3.0 成功，但 registry index 克隆因本机 schannel 被跳过）。
2. 包页 README 快照与仓库 0.3.0 README 的逐句比对（本次已确认 0.3.0 与 `demo-recording-0.3.0` 引用出现，未逐句 diff）。

## 0.2.2 历史证据（保留，不冒充 0.3.0）

- 包页面：<https://mooncakes.io/docs/Xcsa-ee/moonrst>（0.2.2 时期显示 `0.2.2 (latest)`）。
- 页面截图：[docs/publish-page-0.2.2.png](publish-page-0.2.2.png)（2026-12-13，历史）。
- 清单 API（2026-12-12 发布）：`version=0.2.2`、`latest_version=0.2.2`、`build_status=success`、`created_at=2026-12-12T14:31:45.716855+00:00`、`license=Apache-2.0`。

## 0.2.2 干净工程安装与运行（历史记录）

2026-12-13 在新建空模块执行 `moon add Xcsa-ee/moonrst@0.2.2` + `moon build`：exit 0。2026-12-15 在仓库外消费方工程执行 `moon build --target wasm-gc` 与 `moon run cmd/main --target wasm-gc`：三项断言 PASS（meta 块逆序、行内不标记嵌套、`standalone=false` 丢弃 meta），只证明 0.2.2 包可独立消费，不证明 0.3.0。

## 2026-12-19 历史失败记录（403，保留）

- `moon.mod` 当时已升 0.3.0，`moon publish --dry-run` 打包与解包检查通过；实际发布因本机认证账号与模块所有者 `Xcsa-ee` 不一致返回 `403 Forbidden, detail: User mismatch`。该阻塞已于 2026-12-20 登录 `Xcsa-ee` 后解除，记录保留供审计。
