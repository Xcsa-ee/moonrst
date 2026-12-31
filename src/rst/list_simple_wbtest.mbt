///|
/// F2.4/F2.5 simple 列表判定：`list_simple` / `item_is_simple` 的纯函数行为。
/// 依据 docutils SimpleListChecker：列表项只能是「单段」或「单段 + 一个 simple 子列表」。
test "F2.5 list_simple 接受段落加嵌套 simple 枚举列表" {
  let inner = EnumList([[Paragraph([Text("a")], None)]], "loweralpha", true)
  let outer = [[Paragraph([Text("outer")], None), inner]]
  assert_true(list_simple(outer))
  assert_true(item_is_simple(outer[0]))
}

///|
/// F2.5 内层枚举列表非 simple 时，外层也不能判为 simple。
test "F2.5 list_simple 拒绝嵌套非 simple 枚举列表" {
  let inner_bad = EnumList(
    [[Paragraph([Text("a")], None), Paragraph([Text("b")], None)]],
    "loweralpha",
    false,
  )
  let band = [[Paragraph([Text("outer")], None), inner_bad]]
  assert_false(list_simple(band))
  assert_false(item_is_simple(band[0]))
}

///|
/// F2.5 `item_is_simple` 要求段落在前、子列表在后且独占末尾。
test "F2.5 item_is_simple 拒绝非法排列" {
  let sub = EnumList([[Paragraph([Text("x")], None)]], "arabic", true)
  // 子列表出现在段落之前
  assert_false(item_is_simple([sub, Paragraph([Text("p")], None)]))
  // 段落 + 两个子列表
  assert_false(item_is_simple([Paragraph([Text("p")], None), sub, sub]))
  // 空项
  assert_false(item_is_simple([]))
}

///|
/// F2.5 渲染回归（fixture 41-nested-lists）：嵌套枚举列表的 simple 类。
/// docutils 的 `visit_enumerated_list` 只要自身 compactable 就恒输出 simple，
/// 不看父级状态，因此内层 loweralpha 必须带 simple。
test "F2.5 嵌套枚举列表渲染 simple" {
  let html = frag("1. outer\n\n   a. inner\n   b. beta\n")
  assert_true(html.contains("<ol class=\"arabic simple\">"))
  assert_true(html.contains("<ol class=\"loweralpha simple\">"))
}

///|
/// F2.4 渲染：`<ul>` 在 simple 父级下压制 simple 类（docutils compact_simple），
/// 但 `<ol>` 即使父级 simple 也照常输出 simple。
test "F2.4 ul 压制 simple 且 ol 不压制" {
  let bullet = frag("- a\n\n  - x1\n  - x2\n\n    - deep1\n")
  assert_true(bullet.contains("<ul class=\"simple\">"))
  // 内层与更深一层的 ul 都不带 simple
  assert_true(bullet.contains("<ul>\n<li><p>x1</p>"))
  assert_true(bullet.contains("<ul>\n<li><p>deep1</p>"))
  let ordered = frag("- a\n\n  1. x\n  2. y\n")
  assert_true(ordered.contains("<ul class=\"simple\">"))
  assert_true(ordered.contains("<ol class=\"arabic simple\">"))
}
