///|
/// F2.7 字段列表：正文续行缩进小于字段标记宽度时按 0 相对缩进并入同一段
/// （`parse_field_body` 的 `rel` 兜底分支）。
test "F2.7 字段列表浅缩进续行并入正文" {
  let html = frag("P\n\n:a: v\n w\n")
  assert_true(html.contains("<dl class=\"field-list simple\">"))
  assert_true(html.contains("<p>v\nw</p>"))
}

///|
/// F2.8 选项列表：描述续行缩进回退（小于首行缩进）时按 0 相对缩进保留，
/// 不把正文拆成新段落（`option_body` 的 `rel` 兜底分支）。
test "F2.8 选项列表浅缩进续行保留在同段" {
  let html = frag("-a  desc\n   line1\n  line2\n")
  assert_true(html.contains("<dl class=\"option-list\">"))
  assert_true(html.contains("<p>desc\nline1\nline2</p>"))
}
