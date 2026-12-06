///|
/// F5.1 替换展开
test "F5.1 替换展开" {
  let html = frag(".. |v| replace:: **bold**\n\nA |v| B.\n")
  assert_true(html.contains("A <strong>bold</strong> B."))
}

///|
/// F5.2 引用解析：命名 / 匿名 FIFO / 内联 URL
test "F5.2 引用解析" {
  let named = frag("N_\n\n.. _N: https://a.example\n")
  assert_true(named.contains("href=\"https://a.example\""))
  let fifo = frag(
    "one_ two_\n\n.. _one: https://1.example\n.. _two: https://2.example\n",
  )
  assert_true(fifo.contains("href=\"https://1.example\""))
  assert_true(fifo.contains("href=\"https://2.example\""))
  let anon = frag("A__ B__\n\n__ https://x.example\n__ https://y.example\n")
  assert_true(anon.contains("href=\"https://x.example\""))
  assert_true(anon.contains("href=\"https://y.example\""))
}

///|
/// F5.3 脚注编号：`[#]` 顺序编号、`[*]` 符号
test "F5.3 脚注编号" {
  let html = frag("A [#]_ B [#]_\n\n.. [#] first\n\n.. [#] second\n")
  assert_true(html.contains("first"))
  assert_true(html.contains("second"))
  let sym = frag("S [*]_\n\n.. [*] symbol body\n")
  assert_true(sym.contains("fn-bracket"))
}

///|
/// F5.4 目录生成
test "F5.4 目录生成" {
  // P2-6：纯目录（无 sectnum）时 docutils 只给外层加 simple，不加 auto-toc
  let html = frag(".. contents::\n\nOne\n===\n\nbody\n")
  assert_true(html.contains("<ul class=\"simple\">"))
  assert_true(html.contains("href=\"#one\""))
  // 有 sectnum 时才是 auto-toc simple
  let numbered = frag(".. contents::\n\n.. sectnum::\n\nOne\n===\n\nbody\n")
  assert_true(numbered.contains("<ul class=\"auto-toc simple\">"))
}

///|
/// F5.5 节编号
test "F5.5 节编号" {
  let html = frag(".. sectnum::\n\nOne\n===\n\nTwo\n===\n")
  assert_true(html.contains("<span class=\"sectnum\">1 </span>One"))
  assert_true(html.contains("<span class=\"sectnum\">2 </span>Two"))
}

///|
/// F5.6 反向链接：文档中没有"被引用的外部目标"时，`target-notes` 不产出脚注
test "F5.6 target-notes 无目标时不产出" {
  let html = frag(".. target-notes::\n\nBody.\n")
  assert_true(html.contains("<p>Body.</p>"))
  assert_false(html.contains("target-notes"))
  assert_false(html.contains("footnote-list"))
}

///|
/// F5.7 变换可组合：目录 + 节编号同时生效
test "F5.7 变换可组合" {
  let html = frag(".. contents::\n.. sectnum::\n\nOne\n===\n\nbody\n")
  assert_true(html.contains("<nav class=\"contents\""))
  assert_true(html.contains("<span class=\"sectnum\">1 </span>"))
}

///|
/// F6.1 元素 → 标签映射
test "F6.1 元素标签映射" {
  let html = frag("One\n===\n\npara *em*\n\n- item\n\nTwo\n===\n")
  assert_true(html.contains("<section id=\"one\">"))
  assert_true(html.contains("<h2>One</h2>"))
  assert_true(html.contains("<p>para <em>em</em></p>"))
  assert_true(html.contains("<ul"))
  assert_true(html.contains("<li><p>item</p>"))
}

///|
/// F6.2 文本转义：文本只转义 & < >，属性额外转义引号
test "F6.2 文本转义" {
  let html = frag("A & B < C > D\n")
  assert_true(html.contains("A &amp; B &lt; C &gt; D"))
  let attr = frag(".. |i| image:: a.png\n   :alt: q\"x\n\n|i|\n")
  assert_true(attr.contains("alt=\"q&quot;x\""))
}

///|
/// F6.3 standalone 与片段两种输出
test "F6.3 standalone 与片段" {
  let src = "Title\n=====\n\nbody\n"
  let full = to_html(src, standalone=true)
  assert_true(full.contains("<!DOCTYPE html>"))
  assert_true(full.contains("<meta charset=\"utf-8\" />"))
  let part = to_html(src, standalone=false)
  assert_false(part.contains("<!DOCTYPE html>"))
  assert_true(part.contains("<p>body</p>"))
}

///|
/// F6.4 类名与 id
test "F6.4 类名与 id" {
  let html = frag(".. container:: myclass\n\n   body\n")
  assert_true(html.contains("<div class=\"myclass docutils container\">"))
  let sec = frag("One\n===\n\nbody\n\nTwo\n===\n")
  assert_true(sec.contains("<section id=\"one\">"))
}

///|
/// F6.5 表格渲染：thead / tbody / colspan
test "F6.5 表格渲染" {
  let html = frag("+---+---+\n| a | b |\n+===+===+\n| 1 | 2 |\n+---+---+\n")
  assert_true(html.contains("<thead>"))
  assert_true(html.contains("<tbody>"))
  let span = frag("+---+---+\n| x     |\n+---+---+\n")
  assert_true(span.contains("colspan=\"2\""))
}

///|
/// F6.6 诊断渲染：problematic / system_message 可见
test "F6.6 诊断渲染" {
  let html = frag(".. nosuch::\n")
  assert_true(html.contains("system-message"))
  let bad = frag(":nosuchrole:`x`\n")
  assert_true(bad.contains("problematic"))
}
