# 发布证据（mooncakes.io）

取证时间：2026-12-13（Asia/Shanghai）；2026-12-14（Asia/Shanghai）通过浏览器上下文匿名请求 `GET https://mooncakes.io/api/v0/manifest/Xcsa-ee/moonrst` 复核；2026-12-15（Asia/Shanghai）再次匿名请求复核：`module=Xcsa-ee/moonrst`、`version=0.2.2`、`latest_version=0.2.2`、`build_status=success`、`license=Apache-2.0`、`created_at=2026-12-12T14:31:45.716855+00:00`、`yanked=false`、`downloads=37`，与下文一致。

## 包页面

- 页面：<https://mooncakes.io/docs/Xcsa-ee/moonrst>
- 页面截图：[docs/publish-page-0.2.2.png](publish-page-0.2.2.png)
- 截图可见：版本选择器 `0.2.2 (latest)`、`moon add Xcsa-ee/moonrst@0.2.2`、License `Apache-2.0`、仓库链接、`Updated 15 hours ago`、34 downloads（2026-12-13 截图时）。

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

## 干净工程安装与构建（2026-12-13 记录）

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

## 仓库外消费方运行日志（2026-12-15，0.2.2）

工程位置：`<scratch>/consumer-moonrst-022`（仓库外临时目录，`moon new` 生成，未复制仓库源码；本机绝对路径以 `<scratch>` 代替）。只添加 `Xcsa-ee/moonrst@0.2.2`，`cmd/main/main.mbt` 直接调用 `@rst.to_html`，断言三项行为：meta 块逆序、行内标记不嵌套、`standalone=false` 丢弃 meta。完整命令、原始输出与退出码如下：

```text
$ moon new <scratch>/consumer-moonrst-022 --user demo --name consumer
Initialized empty Git repository in <scratch>/consumer-moonrst-022/.git/
Created demo/consumer at <scratch>/consumer-moonrst-022
# stderr: Warning: failed to create file symlink: <scratch>/consumer-moonrst-022\README.md -> README.mbt.md. ... (os error 1314)
[exit=0]

$ moon add Xcsa-ee/moonrst@0.2.2
# stderr:
# Registry index updated successfully
# Symbols updated successfully
# Using cached moonbitlang/x@0.5.7
# Using cached Xcsa-ee/moonrst@0.2.2
[exit=0]

$ moon.mod（追加后节选）
import {
  "Xcsa-ee/moonrst@0.2.2",
}

$ moon build --target wasm-gc
Artifacts:
  demo/consumer/cmd/main  wasm-gc  <scratch>/consumer-moonrst-022/_build/wasm-gc/debug/build/cmd/main/main.wasm
# stderr: Finished. moon: ran 3 tasks, now up to date
[exit=0]

$ moon run cmd/main --target wasm-gc
PASS meta block order reversed (second before first): true
PASS inline markup not nested: true
PASS fragment drops meta: true
--- standalone output (head excerpt up to </head>) ---
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8" />
<meta content="two" name="second" />
<meta content="one" name="first" />
<title>Title</title>
</head>
--- fragment output ---
<p><strong>bold *emph* bold</strong></p>

CONSUMER_RESULT: PASS
[exit=0]
```

消费方测试源码（`cmd/main/main.mbt`），仅使用发布包 API：

```moonbit
let src =
  #|.. meta::
  #|   :first: one
  #|
  #|.. meta::
  #|   :second: two
  #|
  #|Title
  #|=====
  #|
  #|**bold *emph* bold**
let html = @rst.to_html(src, standalone=true)
let body = @rst.to_html(src, standalone=false)
```

三项断言全部 PASS，退出码 0。

## 包页 README 快照说明

mooncakes 0.2.2 页面展示的是 2026-12-12 发布时的 README 快照，其中仍含 `rst-功能清单-实现方式-依据.md` 的旧引用；该引用已在本仓库 HEAD 删除并改为直接描述 F1–F7。**本次未发布新版本**，因此包页 README 与仓库 HEAD 仍不一致，仅 README 快照滞后；0.2.2 包内源码与发布源码一致，不受影响。若需包页文本与仓库一致，需发布新版本（如 0.2.3）。
