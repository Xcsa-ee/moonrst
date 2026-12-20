# 发布证据（mooncakes.io）

取证时间：2026-12-13；2026-12-14、2026-12-15 复核 0.2.2；2026-12-19 复核 0.3.0 发布尝试。

## 当前状态（2026-12-19）：0.3.0 已升版但**未能重新发布**

- `moon.mod` 已升至 `0.3.0`，`CHANGELOG.md` 与 `README.md` 已按 0.3.0 更新。
- 本地执行 `moon publish --dry-run`：打包校验与解包后的 `moon check` 均通过（`Finished. moon: no work to do` / `Check passed`），但发布服务器返回 **403 Forbidden：模块配置中的用户名 `Xcsa-ee` 与当前认证用户不一致（User mismatch）**；为避免使用错误账号或泄露他人凭证，未继续发布，也未改动本机凭证文件。原始输出关键段（认证用户名脱敏）：

```text
Running moon check ...
Finished. moon: no work to do
Check passed
validating packaged zip: \\?\<repo>\_build\publish\Xcsa-ee-moonrst-0.3.0.zip
extracting packaged zip to \\?\<repo>\_build\publish\verify\mooncake_publish_check...
running moon check on extracted package
Running moon check ...
Using cached moonbitlang/x@0.5.7
Finished. moon: ran 10 tasks, now up to date
Check passed
Server status: 403 Forbidden, detail: User mismatch: The username in the module config file (Xcsa-ee) does not match the authenticated user's username (<redacted>).
Error: `moon publish` failed
```
- 因此 **0.3.0 尚未发布到 mooncakes**；`GET https://mooncakes.io/api/v0/manifest/Xcsa-ee/moonrst` 仍返回 `latest_version=0.2.2`（见下节历史记录），包页仍展示 0.2.2 的旧 README 快照。**本项为未完成**，需要参赛者本人在已登录 `Xcsa-ee` 的 mooncakes 环境执行 `moon publish` 后，按“待补验证”步骤补齐证据；在此之前不得声称包页 README 与仓库一致，也不得声称 0.3.0 已通过干净工程安装验证。

### 待参赛者用 Xcsa-ee 账号补做的发布与验证

1. 在 mooncakes 以 `Xcsa-ee` 登录后，在仓库根目录执行 `moon publish`，确认 0.3.0 发布成功。
2. 在全新空模块中执行 `moon new <scratch>/consumer-030`、`moon add Xcsa-ee/moonrst@0.3.0`、`moon build --target wasm-gc`，并写一个调用 `@rst.to_html` / `@rst.to_html_with` 的最小 `cmd/main/main.mbt` 运行 `moon run cmd/main --target wasm-gc`。
3. 匿名请求 `GET https://mooncakes.io/api/v0/manifest/Xcsa-ee/moonrst`，记录 `version/latest_version/build_status/created_at`；打开 <https://mooncakes.io/docs/Xcsa-ee/moonrst> 核对 README 文本与仓库 0.3.0 README 一致并截图。
4. 将以上原始输出、退出码、截图与时间写入本文件，并把本节“未完成”改为实际结果；保留 0.2.2 历史记录不删除。

## 0.2.2 历史证据（保留，不冒充 0.3.0）

- 包页面：<https://mooncakes.io/docs/Xcsa-ee/moonrst>（当时显示 `0.2.2 (latest)`）。
- 页面截图：[docs/publish-page-0.2.2.png](publish-page-0.2.2.png)（2026-12-13，历史）。
- 清单 API（2026-12-12 发布）：`version=0.2.2`、`latest_version=0.2.2`、`build_status=success`、`created_at=2026-12-12T14:31:45.716855+00:00`、`license=Apache-2.0`。

```json
{
  "module": "Xcsa-ee/moonrst",
  "version": "0.2.2",
  "latest_version": "0.2.2",
  "build_status": "success",
  "metadata": {
    "version": "0.2.2",
    "license": "Apache-2.0",
    "created_at": "2026-12-12T14:31:45.716855+00:00"
  },
  "versions": [
    { "version": "0.2.2", "yanked": false },
    { "version": "0.2.1", "yanked": false },
    { "version": "0.2.0", "yanked": false },
    { "version": "0.1.0", "yanked": false }
  ]
}
```

### 0.2.2 干净工程安装与运行（历史记录）

2026-12-13 在新建空模块执行 `moon add Xcsa-ee/moonrst@0.2.2` + `moon build`：exit 0。2026-12-15 在仓库外消费方工程（`<scratch>/consumer-moonrst-022`，`moon new` 生成，未复制仓库源码）执行 `moon build --target wasm-gc` 与 `moon run cmd/main --target wasm-gc`：三项断言 PASS（meta 块逆序、行内标记不嵌套、`standalone=false` 丢弃 meta），原始输出记录于历史版本；这些只证明 0.2.2 包可独立消费，**不证明 0.3.0**。

## README 快照说明

- 0.2.2 页面展示 2026-12-12 发布时的 README 快照（仍含已删除的 `rst-功能清单-实现方式-依据.md` 旧引用），与仓库 0.2.2 之后的 README 不一致；该问题由提交 `f81b2f4` 登记，本轮通过升版 0.3.0 解决发布内容的基础已准备，但发布步骤因认证用户不匹配尚未完成。
- 在 0.3.0 实际发布前，不得把 0.2.2 包页 README 当作仓库当前 README。
