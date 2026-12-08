///|
/// meta 顺序：正文之前的多个 meta 块在 head 中块间逆序、块内正序（对齐 docutils）。
test "meta 块顺序：块间逆序、块内正序" {
  let src = ".. meta::\n   :aa: one\n   :bb: two\n\n.. meta::\n   :cc: three\n\nT\n=\n\nbody\n"
  let html = to_html(src, standalone=true)
  let ia = html.find("<meta content=\"three\" name=\"cc\"")
  let ib = html.find("<meta content=\"one\" name=\"aa\"")
  let ic = html.find("<meta content=\"two\" name=\"bb\"")
  assert_true(ia is Some(_))
  assert_true(ib is Some(_))
  assert_true(ic is Some(_))
  match (ia, ib, ic) {
    (Some(a), Some(b), Some(c)) => {
      // 块间逆序：cc 在前；块内正序：aa 在 bb 之前
      assert_true(a < b)
      assert_true(b < c)
    }
    _ => fail("meta 标签缺失")
  }
}

///|
/// meta 顺序：正文之后的 meta 保持源码顺序。
test "meta 块顺序：正文之后保持源码序" {
  let src = "T\n=\n\nbody\n\n.. meta::\n   :aa: one\n\n.. meta::\n   :cc: three\n"
  let html = to_html(src, standalone=true)
  match
    (
      html.find("<meta content=\"one\" name=\"aa\""),
      html.find("<meta content=\"three\" name=\"cc\""),
    ) {
    (Some(a), Some(c)) => assert_true(a < c)
    _ => fail("meta 标签缺失")
  }
}
