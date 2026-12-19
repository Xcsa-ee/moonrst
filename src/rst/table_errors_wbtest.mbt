///|
/// 阻断项 3：结构不完整的表格必须产出可见 system_message，不能静默渲染成表。
/// 每个用例同时断言：诊断文案精确、HTML 中存在 system-message 节点、没有 <table>。

///|
/// 网格表缺底边框：docutils 文案为 `Bottom border missing or corrupt.`
test "网格表缺底边框产出诊断且不出表" {
  let src = "+---+---+\n| a | b\n"
  let doc = parse(src)
  assert_eq(doc.messages.length(), 1)
  assert_eq(
    doc.messages[0],
    "Malformed table. Bottom border missing or corrupt.",
  )
  let html = frag(src)
  assert_true(html.contains("<div class=\"system-message\">"))
  assert_true(html.contains("Bottom border missing or corrupt."))
  assert_true(html.contains("<pre class=\"literal-block\">+---+---+"))
  assert_false(html.contains("<table"))
}

///|
/// 网格表右边框错位：短一截的底边框和内容行都必须报同一类诊断。
test "网格表右边框错位产出诊断" {
  let short_bottom = "+---+---+\n| a | b |\n+---+\n"
  let d1 = parse(short_bottom)
  assert_eq(d1.messages.length(), 1)
  assert_eq(
    d1.messages[0],
    "Malformed table. Right border not aligned or missing.",
  )
  assert_false(frag(short_bottom).contains("<table"))
  let short_row = "+---+---+\n| a | b\n+---+---+\n"
  let d2 = parse(short_row)
  assert_eq(d2.messages.length(), 1)
  assert_eq(
    d2.messages[0],
    "Malformed table. Right border not aligned or missing.",
  )
  assert_false(frag(short_row).contains("<table"))
}

///|
/// 简单表缺底边框：docutils 文案为 `No bottom table border found.`
test "简单表缺底边框产出诊断且不出表" {
  let src = "=== ===\na   b\n"
  let doc = parse(src)
  assert_eq(doc.messages.length(), 1)
  assert_eq(doc.messages[0], "Malformed table. No bottom table border found.")
  let html = frag(src)
  assert_true(html.contains("<div class=\"system-message\">"))
  assert_true(html.contains("No bottom table border found."))
  assert_false(html.contains("<table"))
}

///|
/// 合法网格表不应被结构校验误伤（回归对照）。
test "合法网格表不产生诊断" {
  let src = "+---+---+\n| a | b |\n+===+===+\n| 1 | 2 |\n+---+---+\n"
  let doc = parse(src)
  assert_eq(doc.messages.length(), 0)
  assert_true(frag(src).contains("<table>"))
}

///|
/// 合法简单表不产生诊断（回归对照）。
test "合法简单表不产生诊断" {
  let src = "=== ===\na   b\n=== ===\n"
  assert_eq(parse(src).messages.length(), 0)
  assert_true(frag(src).contains("<table>"))
}

///|
/// B1：include 已实现受控读取；缺失文件给出可读诊断而不是旧缺口说明。
test "include 指令缺失文件诊断" {
  let src = ".. include:: nope.rst\n"
  let doc = parse(src)
  assert_eq(doc.messages.length(), 1)
  assert_true(doc.messages[0].contains("cannot read \"nope.rst\""))
  let html = frag(src)
  assert_true(html.contains("<div class=\"system-message\">"))
  assert_true(html.contains("cannot read"))
  assert_true(
    html.contains("<pre class=\"literal-block\">.. include:: nope.rst"),
  )
  assert_false(html.contains("Unknown directive type"))
}
