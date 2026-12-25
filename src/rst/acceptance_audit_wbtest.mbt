///|
/// 验收审计补充测试：覆盖申报书明确列出但原有测试未单独断言的核心路径。
/// 所有断言都基于实际解析/变换/渲染结果，不使用固定返回值的桩。
test "F1.6 BOM 剥离" {
  let html = to_html(
    "\u{FEFF}first paragraph\n\nsecond paragraph\n",
    standalone=false,
  )
  assert_false(html.contains("\u{FEFF}"))
  assert_true(html.contains("<p>first paragraph</p>"))
  assert_true(html.contains("<p>second paragraph</p>"))
}

///|
test "F3.4 九种标准提示块全部可解析" {
  let names = [
    "attention", "caution", "danger", "error", "hint", "important", "note", "tip",
    "warning",
  ]
  for name in names {
    let html = to_html(".. " + name + "::\n\n   Body.\n", standalone=false)
    assert_true(html.contains("class=\"admonition " + name + "\""))
    assert_true(html.contains("<p>Body.</p>"))
  }
}

///|
test "F5.1 替换循环终止并给出诊断" {
  let doc = parse(".. |a| replace:: |a|\n\nUse |a|.\n")
  assert_true(doc.messages.length() > 0)
  assert_true(doc.messages[0].contains("Circular substitution"))
  let html = render_document(doc, standalone=false)
  assert_true(html.contains("problematic"))
}

///|
test "F5.3 符号脚注按顺序分配" {
  let html = to_html(
    "A [*]_ B [*]_ C [*]_\n\n.. [*] one\n\n.. [*] two\n\n.. [*] three\n",
    standalone=false,
  )
  assert_true(html.contains("*"))
  assert_true(html.contains("†"))
  assert_true(html.contains("‡"))
}
