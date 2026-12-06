///|
/// 缺陷1：`:delim:` 多字符时不能静默退回逗号压成一列，必须给诊断。
test "缺陷1 csv-table delim 非单字符给诊断" {
  let doc = parse(".. csv-table::\n   :delim: ab\n\n   a,b\n")
  assert_true(doc.messages.length() > 0)
  assert_true(doc.messages[0].contains("must be a single character"))
}

///|
/// 缺陷3：README 曾把 `unicode` 记成「未实现」，实测已实现（替换定义 + 码位转义）。
test "缺陷3 unicode 替换定义可用" {
  let html = frag(".. |u| unicode:: 0xA9\n\nUse |u|.\n")
  assert_true(html.contains("Use ©."))
}

///|
/// 缺陷2：`code :number-lines:` 必须逐行输出行号（docutils 的 `<small class="ln">` + `data-lineno`）。
test "缺陷2 code number-lines 输出行号" {
  let html = frag(".. code:: python\n   :number-lines:\n\n   a = 1\n   b = 2\n")
  assert_true(html.contains("<small class=\"ln\">1 </small>"))
  assert_true(html.contains("<code data-lineno=\"1 \">a = 1\n"))
  assert_true(html.contains("<small class=\"ln\">2 </small>"))
  assert_true(html.contains("<code data-lineno=\"2 \">b = 2</code>"))
}

///|
/// 缺陷2：`code :number-lines: 3` 从指定行号起算。
test "缺陷2 code number-lines 起始行号" {
  let html = frag(".. code:: python\n   :number-lines: 3\n\n   a = 1\n")
  assert_true(html.contains("<small class=\"ln\">3 </small>"))
  assert_true(html.contains("<code data-lineno=\"3 \">"))
}

///|
/// 缺陷2：`list-table :widths:` 必须输出 colgroup，按比例换算百分比。
test "缺陷2 list-table widths 输出 colgroup" {
  let html = frag(".. list-table::\n   :widths: 1 2\n\n   * - a\n     - b\n")
  assert_true(html.contains("<colgroup>"))
  assert_true(html.contains("<col style=\"width: 33.3%\" />"))
  assert_true(html.contains("<col style=\"width: 66.7%\" />"))
}

///|
/// 缺陷2：`table :widths:` 同样输出 colgroup。
test "缺陷2 table widths 输出 colgroup" {
  let html = frag(
    ".. table:: T\n   :widths: 1 2\n\n   +---+---+\n   | a | b |\n   +===+===+\n   | 1 | 2 |\n   +---+---+\n",
  )
  assert_true(html.contains("<colgroup>"))
  assert_true(html.contains("<col style=\"width: 33.3%\" />"))
}

///|
/// 缺陷2：`figure :figwidth:` 必须落到 `<figure style="width: 50%">`。
test "缺陷2 figure figwidth 生效" {
  let html = frag(".. figure:: pic.png\n   :figwidth: 50%\n\n   Caption.\n")
  assert_true(html.contains("<figure style=\"width: 50%\">"))
}

///|
test "缺陷1 csv-table delim 切分" {
  let html = frag(".. csv-table::\n   :delim: ;\n\n   a;b\n   1;2\n")
  assert_true(html.contains("<td><p>a</p>"))
  assert_true(html.contains("<td><p>b</p>"))
  assert_false(html.contains("a;b"))
}

///|
/// 缺陷1：`:delim:` 下引号内的分隔符不能切分。
test "缺陷1 csv-table delim 遇引号不切" {
  let html = frag(".. csv-table::\n   :delim: ;\n\n   \"a;b\";c\n")
  assert_true(html.contains("<td><p>a;b</p>"))
  assert_true(html.contains("<td><p>c</p>"))
}

///|
/// 缺陷1：`:quote:` 指定自定义引号字符。
test "缺陷1 csv-table quote 自定义" {
  let html = frag(".. csv-table::\n   :delim: ;\n   :quote: '\n\n   'a;b';c\n")
  assert_true(html.contains("<td><p>a;b</p>"))
  assert_true(html.contains("<td><p>c</p>"))
}

///|
/// 缺陷1：`:escape:` 转义分隔符，且转义字符本身不出现在结果里。
test "缺陷1 csv-table escape 生效" {
  let html = frag(".. csv-table::\n   :delim: ;\n   :escape: ~\n\n   a~;b;c\n")
  assert_true(html.contains("<td><p>a;b</p>"))
  assert_true(html.contains("<td><p>c</p>"))
}

///|
/// 缺陷1：`:header:` 也必须按同一 dialect 切分。
test "缺陷1 csv-table header 用同一 delim" {
  let html = frag(".. csv-table::\n   :delim: ;\n   :header: H1;H2\n\n   a;b\n")
  assert_true(html.contains("<th class=\"head\"><p>H1</p>"))
  assert_true(html.contains("<th class=\"head\"><p>H2</p>"))
  assert_false(html.contains("H1;H2"))
}
