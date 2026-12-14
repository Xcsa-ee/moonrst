# 发布证据（mooncakes.io）

取证时间：2026-12-13（Asia/Shanghai）；2026-12-14（Asia/Shanghai）通过浏览器上下文匿名请求 `GET https://mooncakes.io/api/v0/manifest/Xcsa-ee/moonrst` 复核：`module=Xcsa-ee/moonrst`、`version=0.2.2`、`latest_version=0.2.2`、`build_status=success`、`license=Apache-2.0`、`created_at=2026-12-12T14:31:45.716855+00:00`、`yanked=false`，与下文一致。

## 包页面

- 页面：<https://mooncakes.io/docs/Xcsa-ee/moonrst>
- 页面截图：[docs/publish-page-0.2.2.png](publish-page-0.2.2.png)
- 截图可见：版本选择器 `0.2.2 (latest)`、`moon add Xcsa-ee/moonrst@0.2.2`、License `Apache-2.0`、仓库链接、`Updated 15 hours ago`、34 downloads。

## 清单 API 原文

`GET https://mooncakes.io/api/v0/manifest/Xcsa-ee/moonrst` 返回（节选，未改写）：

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

即发布时间为 `2026-12-12T14:31:45Z`（UTC），对应北京时间 `2026-12-12 22:31:45`。

## 干净工程安装与构建

在一个新建的空模块中执行（目录 `%TEMP%\moonrst-consumer-022`，`moon new` 生成，未复制仓库源码）：

```text
$ moon new %TEMP%\moonrst-consumer-022 --user demo --name consumer
Created demo/consumer at %TEMP%\moonrst-consumer-022

$ moon add Xcsa-ee/moonrst@0.2.2
Registry index updated successfully
Symbols updated successfully
Using cached Xcsa-ee/moonrst@0.2.2
Using cached moonbitlang/x@0.5.7

$ moon.mod（追加后）
import {
  "Xcsa-ee/moonrst@0.2.2",
}

$ moon build
Artifacts:
Finished. moon: ran 2 tasks, now up to date
  demo/consumer/cmd/main  wasm  %TEMP%\moonrst-consumer-022\_build\wasm\debug\build\cmd\main\main.wasm
exit=0 elapsed=0.5s
```

该工程只声明 `Xcsa-ee/moonrst@0.2.2`，构建成功，说明 0.2.2 可从 mooncakes 独立消费，不依赖仓库工作区。