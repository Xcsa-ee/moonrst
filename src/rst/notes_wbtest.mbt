///|
/// F5.6 target-notes：被引用的外部目标转成文末脚注。
test "F5.6 target-notes 引用目标生成脚注" {
  let html = frag(
    "T\n==\n\nSee Ext_.\n\n.. _Ext: https://example.com/b\n\n.. target-notes::\n",
  )
  assert_true(html.contains("class=\"footnote-list brackets\""))
  assert_true(html.contains("id=\"footnote-1\""))
  assert_true(html.contains(">https://example.com/b</a>"))
  assert_true(html.contains("doc-noteref"))
}

///|
/// F5.6 target-notes：未被引用的目标不生成脚注（对齐 docutils）。
test "F5.6 target-notes 未引用目标不生成" {
  let html = frag(
    "T\n==\n\nText.\n\n.. _Ext: https://example.com/a\n\n.. target-notes::\n",
  )
  assert_false(html.contains("footnote-list"))
  assert_false(html.contains("footnote-1"))
}

///|
/// F5.6 target-notes：内部目标（无 URI）不转脚注。
test "F5.6 target-notes 内部目标不转脚注" {
  let html = frag(
    "T\n==\n\nSee Inner_.\n\n.. _Inner:\n\nPara.\n\n.. target-notes::\n",
  )
  assert_false(html.contains("footnote-list"))
  assert_true(html.contains("#inner"))
}

///|
/// F3.7 raw：html 格式原样直出，不转义。
test "F3.7 raw html 原样输出" {
  let html = frag("T\n==\n\n.. raw:: html\n\n   <b>BOLD</b>\n")
  assert_true(html.contains("<b>BOLD</b>"))
  assert_false(html.contains("&lt;b&gt;"))
}

///|
/// F3.7 raw：非 html 格式在 HTML 输出中丢弃（对齐 docutils）。
test "F3.7 raw 非 html 格式丢弃" {
  let html = frag("T\n==\n\n.. raw:: latex\n\n   \\alpha\n")
  assert_false(html.contains("alpha"))
  assert_false(html.contains("raw"))
}

///|
/// F3.7 raw：缺少格式参数时产出 system_message。
test "F3.7 raw 缺格式参数报错" {
  let html = frag("T\n==\n\n.. raw::\n\n   text\n")
  assert_true(html.contains("system-message"))
}

///|
/// F3.7 raw：:file: 选项超出边界，明确报错而非静默读文件。
test "F3.7 raw file 选项报错" {
  let html = frag("T\n==\n\n.. raw:: html\n   :file: secret.html\n\n")
  assert_true(html.contains("system-message"))
}
