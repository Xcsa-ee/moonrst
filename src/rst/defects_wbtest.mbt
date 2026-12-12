///|
/// 缺陷1：`:delim:` 多字符时不能静默退回逗号压成一列。
/// 断言强度：诊断文案逐字匹配 + 渲染出 system-message 节点 + 不产出表格。
test "缺陷1 csv-table delim 非单字符给诊断且不出表" {
  let src = ".. csv-table::\n   :delim: ab\n\n   a,b\n"
  let doc = parse(src)
  assert_eq(doc.messages.length(), 1)
  assert_eq(
    doc.messages[0],
    "Error in \"csv-table\" directive:\ninvalid option value: (option: \"delim\"; value: 'ab')\n'ab' invalid; must be a single character or a Unicode code.",
  )
  let html = frag(src)
  assert_true(html.contains("<div class=\"system-message\">"))
  assert_true(html.contains("must be a single character or a Unicode code"))
  assert_false(html.contains("<table"))
  // 合法单字符分隔符仍产出表格（防止过度拒绝）
  let ok = parse(".. csv-table::\n   :delim: ;\n\n   a;b\n")
  assert_eq(ok.messages.length(), 0)
  let ok_html = frag(".. csv-table::\n   :delim: ;\n\n   a;b\n")
  assert_true(ok_html.contains("<table>"))
  assert_true(ok_html.contains("<td><p>a</p>"))
  assert_true(ok_html.contains("<td><p>b</p>"))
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

///|
/// P1：`table :align:` → class="align-center"。
test "P1 table align 输出 class" {
  let html = frag(
    ".. table:: T\n   :align: center\n\n   +---+\n   | a |\n   +---+\n",
  )
  assert_true(html.contains("<table class=\"align-center\">"))
}

///|
/// P1：`table :width:` 输出 style，无单位按 px、百分比去空格。
test "P1 table width 输出 style" {
  let half = frag(
    ".. table:: T\n   :width: 50%\n\n   +---+\n   | a |\n   +---+\n",
  )
  assert_true(half.contains("<table style=\"width: 50%;\">"))
  let px = frag(
    ".. table:: T\n   :width: 300\n\n   +---+\n   | a |\n   +---+\n",
  )
  assert_true(px.contains("<table style=\"width: 300px;\">"))
}

///|
/// P1：`csv-table :header-rows: 1` 把首行升级为 thead。
test "P1 csv-table header-rows 生效" {
  let html = frag(".. csv-table:: C\n   :header-rows: 1\n\n   h,v\n   1,2\n")
  assert_true(html.contains("<thead>"))
  assert_true(html.contains("<th class=\"head\"><p>h</p>"))
  assert_true(html.contains("<td><p>1</p>"))
}

///|
/// P1：`csv-table :stub-columns: 1` 把每行首格标成 th.stub。
test "P1 csv-table stub-columns 生效" {
  let html = frag(
    ".. csv-table:: C\n   :header-rows: 1\n   :stub-columns: 1\n\n   h1,h2\n   a,b\n",
  )
  assert_true(html.contains("<th class=\"head stub\"><p>h1</p>"))
  assert_true(html.contains("<th class=\"stub\"><p>a</p>"))
  assert_true(html.contains("<td><p>b</p>"))
}

///|
/// P1：`list-table :stub-columns:` 与 `:align:` 生效。
test "P1 list-table stub 与 align 生效" {
  let html = frag(
    ".. list-table:: L\n   :stub-columns: 1\n   :align: right\n\n   * - a\n     - b\n",
  )
  assert_true(html.contains("<table class=\"align-right\">"))
  assert_true(html.contains("<th class=\"stub\"><p>a</p>"))
  assert_true(html.contains("<td><p>b</p>"))
}

///|
/// P2：`sectnum :start: 5` 从 5 起编号（docutils 同）。
test "P2 sectnum start 从指定值编号" {
  let html = frag(
    ".. sectnum::\n   :start: 5\n\nOne\n---\n\nx\n\nTwo\n---\n\ny\n",
  )
  assert_true(html.contains("<span class=\"sectnum\">5 </span>One"))
  assert_true(html.contains("<span class=\"sectnum\">6 </span>Two"))
}

///|
/// P2：`:local:` 目录只列当前节的子节，且不输出 topic-title。
test "P2 contents local 只列子节" {
  let html = frag(
    "Top\n---\n\n.. contents::\n   :local:\n\nA\n^^\n\nx\n\nB\n^^\n\ny\n",
  )
  assert_true(html.contains("<nav class=\"contents local\" id=\"contents\""))
  assert_false(html.contains("topic-title"))
  assert_true(html.contains("href=\"#a\""))
  assert_true(html.contains("href=\"#b\""))
}

///|
/// P2：局部目录没有子节时整块丢弃（docutils 移除整个 topic）。
test "P2 contents local 空目录不输出" {
  let html = frag("Top\n---\n\n.. contents::\n   :local:\n\ntext\n")
  assert_false(html.contains("<nav"))
}

///|
/// P2：`:backlinks:` 非法取值给诊断，合法值静默接受。
test "P2 contents backlinks 取值校验" {
  let bad = parse(".. contents::\n   :backlinks: section\n\nName\n----\n\nx\n")
  assert_true(bad.messages.length() > 0)
  let ok = parse(".. contents::\n   :backlinks: none\n\nName\n----\n\nx\n")
  assert_true(ok.messages.length() == 0)
}

///|
/// P2：`.. sectnum::` 出现在文档标题之前时不阻断标题提升（docutils 同）。
test "P2 sectnum 不阻断标题提升" {
  let html = frag(".. sectnum::\n\nDoc\n===\n\nA\n-\n\nx\n\nB\n-\n\ny\n")
  assert_false(html.contains("<section id=\"doc\">"))
  assert_true(html.contains("<section id=\"a\">"))
}

///|
/// P2：`contents :class:` 追加到 class 列表，顺序为 contents + class。
test "P2 contents class 生效" {
  let html = frag(".. contents::\n   :class: custom wide\n\nOne\n---\n\ntext\n")
  assert_true(html.contains("<nav class=\"contents custom wide\""))
}

///|
/// P3：`:name:` 给元素前置锚点，且 `name_` 引用能解析到该 id。
test "P3 name 生成 id 并可被引用" {
  let html = frag(
    ".. table:: T\n   :name: tbl\n\n   +---+\n   | a |\n   +---+\n\nSee tbl_.\n",
  )
  assert_true(html.contains("<span id=\"tbl\"></span><table>"))
  assert_true(
    html.contains("<a class=\"reference internal\" href=\"#tbl\">tbl</a>"),
  )
}

///|
/// P3：`:name:` 重名时按 docutils 规则追加 -1。
test "P3 name 重名追加序号" {
  let html = frag(
    ".. code:: python\n   :name: same\n\n   a = 1\n\n.. code:: python\n   :name: same\n\n   b = 2\n",
  )
  assert_true(html.contains("id=\"same\""))
  assert_true(html.contains("id=\"same-1\""))
}

///|
/// P3：`contents` / `sectnum` 不接受 `:name:`（docutils 报 unknown option）。
test "P3 contents/sectnum 拒绝 name" {
  let c = parse(".. contents::\n   :name: toc\n\nOne\n---\n\nx\n")
  assert_true(c.messages.length() > 0)
  assert_true(c.messages[0].contains("unknown option"))
  let s = parse(".. sectnum::\n   :name: num\n\nOne\n---\n\nx\n")
  assert_true(s.messages.length() > 0)
  assert_true(s.messages[0].contains("unknown option"))
}

///|
/// meta：standalone 写入 <head>，fragment 丢弃（docutils 同）。
test "meta standalone 与 fragment" {
  let src = ".. meta::\n   :description: d & e\n\nTitle\n=====\n\nBody.\n"
  let full = to_html(src)
  assert_true(
    full.contains("<meta content=\"d &amp; e\" name=\"description\" />"),
  )
  assert_false(to_html(src, standalone=false).contains("<meta"))
}

///|
/// meta：续行并入同一值，空值不生成标签，attr=value 形式映射到对应属性。
test "meta 续行、空值与 attr=value" {
  let html = to_html(
    ".. meta::\n   :keywords: one\n      two\n   :empty:\n   :http-equiv=content-type: text/html; charset=utf-8\n\nTitle\n=====\n\nBody.\n",
  )
  assert_true(html.contains("<meta content=\"one two\" name=\"keywords\" />"))
  assert_false(html.contains("name=\"empty\""))
  assert_true(
    html.contains(
      "<meta content=\"text/html; charset=utf-8\" http-equiv=\"content-type\" />",
    ),
  )
}

///|
/// 行内标记不可嵌套：strong/emph 内层按字面文本处理（docutils 同）。
test "inline 不嵌套，内层为字面文本" {
  let strong = frag("**bold *emph* bold**\n")
  assert_true(strong.contains("<strong>bold *emph* bold</strong>"))
  assert_false(strong.contains("<em>"))
  let emph = frag("*emph **strong** emph* end\n")
  assert_true(emph.contains("<em>emph **strong*</em> emph*"))
}
