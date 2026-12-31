///|
/// F3.1 指令语法骨架：参数 + 选项 + 内容
test "F3.1 指令骨架" {
  let html = frag(".. note:: First line\n   :class: extra\n\n   Second.\n")
  assert_true(html.contains("<aside class=\"admonition extra note\">"))
  assert_true(html.contains("<p class=\"admonition-title\">Note</p>"))
  assert_true(html.contains("<p>First line</p>"))
  assert_true(html.contains("<p>Second.</p>"))
}

///|
/// F3.2 指令注册表：未知名字产出 system_message 并保留原文
test "F3.2 指令注册表" {
  let doc = parse(".. nosuchdirective::\n\n   keep me\n")
  assert_true(doc.messages.length() > 0)
  let html = render_document(doc, standalone=false)
  assert_true(html.contains("keep me"))
}

///|
/// F3.3 表格类指令：table / csv-table / list-table
test "F3.3 表格类指令" {
  let grid = frag(".. table:: T\n\n   +---+---+\n   | a | b |\n   +---+---+\n")
  assert_true(grid.contains("<caption>T</caption>"))
  assert_true(grid.contains("<p>a</p>"))
  let csv = frag(".. csv-table::\n   :header: \"h\"\n\n   \"v\"\n")
  assert_true(csv.contains("<th class=\"head\">"))
  let list = frag(".. list-table::\n\n   * - x\n     - y\n")
  assert_true(list.contains("<p>y</p>"))
}

///|
/// F3.4 提示块：9 种标准名 + 通用 admonition
test "F3.4 提示块" {
  assert_true(
    frag(".. warning::\n\n   Careful.\n").contains(
      "class=\"admonition warning\"",
    ),
  )
  let custom = frag(".. admonition:: Title\n\n   Body.\n")
  assert_true(custom.contains("<aside class=\"admonition\">"))
  assert_true(custom.contains("<p class=\"admonition-title\">Title</p>"))
}

///|
/// F3.5 版式类：topic / sidebar / rubric / epigraph / container / compound
test "F3.5 版式类指令" {
  assert_true(
    frag(".. topic:: T\n\n   body\n").contains("<aside class=\"topic\">"),
  )
  assert_true(
    frag(".. sidebar:: S\n\n   body\n").contains("<aside class=\"sidebar\">"),
  )
  assert_true(frag(".. rubric:: R\n").contains("<p class=\"rubric\">R</p>"))
  assert_true(
    frag(".. epigraph::\n\n   q\n").contains("<blockquote class=\"epigraph\">"),
  )
  assert_true(
    frag(".. container:: custom\n\n   body\n").contains(
      "<div class=\"custom docutils container\">",
    ),
  )
  assert_true(
    frag(".. compound::\n\n   body\n").contains("<div class=\"compound\">"),
  )
}

///|
/// F3.6 图片与图：选项与题注
test "F3.6 图片与图" {
  let img = frag(
    ".. image:: a.png\n   :alt: ALT\n   :width: 100px\n   :scale: 50\n",
  )
  assert_true(img.contains("alt=\"ALT\""))
  assert_true(img.contains("src=\"a.png\""))
  assert_true(img.contains("width: 50px;"))
  let fig = frag(".. figure:: a.png\n   :align: center\n\n   Caption.\n")
  assert_true(fig.contains("<figure class=\"align-center\">"))
  assert_true(fig.contains("<figcaption>"))
  assert_true(fig.contains("<p>Caption.</p>"))
}

///|
/// F3.7 代码与字面：code/code-block、parsed-literal、math
test "F3.7 代码与字面指令" {
  let code = frag(".. code-block:: python\n\n   print(1)\n")
  assert_true(code.contains("<pre class=\"code python literal-block\">"))
  assert_true(code.contains("print(1)"))
  let parsed = frag(".. parsed-literal::\n\n   **b** and ``l``\n")
  assert_true(
    parsed.contains("<pre class=\"literal-block\"><strong>b</strong>"),
  )
  assert_true(parsed.contains("<span class=\"docutils literal\">l</span>"))
  assert_true(
    frag(".. math::\n\n   a^2\n").contains(
      "<pre class=\"math literal-block\">a^2</pre>",
    ),
  )
}

///|
/// F3.8 目录与编号指令
test "F3.8 目录与编号指令" {
  let toc = frag(".. contents::\n\nAlpha\n=====\n\nbody\n")
  assert_true(
    toc.contains("<nav class=\"contents\" id=\"contents\" role=\"doc-toc\">"),
  )
  // docutils：`.. sectnum::` 在单个顶层节前不阻断标题提升，编号只对多节文档可见
  let num = frag(".. sectnum::\n\nOne\n===\n\nTwo\n===\n")
  assert_true(num.contains("<span class=\"sectnum\">1 </span>One"))
}

///|
/// F3.9 文档部件：replace 支持；include 属安全边界，产出 system_message
test "F3.9 文档部件" {
  let html = frag(".. |n| replace:: text\n\nValue |n|.\n")
  assert_true(html.contains("Value text."))
  let inc = parse(".. include:: other.rst\n")
  assert_true(inc.messages.length() > 0)
}

///|
/// F3.10 指令选项校验：未知选项 → system_message
test "F3.10 指令选项校验" {
  let doc = parse(".. image:: a.png\n   :bogus: 1\n")
  assert_true(doc.messages.length() > 0)
}

///|
/// F4.1 强调与加粗
test "F4.1 强调与加粗" {
  let html = frag("*em* and **strong**\n")
  assert_true(html.contains("<em>em</em>"))
  assert_true(html.contains("<strong>strong</strong>"))
}

///|
/// F4.2 行内字面：内部不解析
test "F4.2 行内字面" {
  let html = frag("``a *b* c``\n")
  assert_true(html.contains("<span class=\"docutils literal\">a *b* c</span>"))
  assert_false(html.contains("<em>"))
}

///|
/// F4.3 解释文本与角色：两种词序
test "F4.3 解释文本与角色" {
  assert_true(frag(":code:`x=1`\n").contains("<code>x=1</code>"))
  assert_true(frag("`x=1`:code:\n").contains("<code>x=1</code>"))
  assert_true(frag("`Title`\n").contains("<cite>Title</cite>"))
}

///|
/// F4.4 引用：命名 / 匿名 / 内联
test "F4.4 引用" {
  let named = frag(".. _t:\n   https://e.com\n\nsee t_\n")
  assert_true(
    named.contains(
      "<a class=\"reference external\" href=\"https://e.com\">t</a>",
    ),
  )
  let anon = frag("`x`__\n\n__ https://e.org\n")
  assert_true(anon.contains("href=\"https://e.org\""))
  let inline = frag("`MoonBit <https://m.dev>`_\n")
  assert_true(inline.contains("href=\"https://m.dev\""))
  assert_true(inline.contains(">MoonBit</a>"))
}

///|
/// F4.5 脚注与引文引用
test "F4.5 脚注与引文引用" {
  let html = frag(
    "A [#f]_ and [CIT]_.\n\n.. [#f] note body\n\n.. [CIT] cite body\n",
  )
  assert_true(html.contains("class=\"footnote-list brackets\""))
  assert_true(html.contains("class=\"citation-list\""))
  assert_true(html.contains("note body"))
}

///|
/// F4.6 替换引用
test "F4.6 替换引用" {
  let html = frag(".. |logo| image:: logo.png\n   :alt: LOGO\n\nSee |logo|.\n")
  assert_true(html.contains("<img alt=\"LOGO\" src=\"logo.png\" />"))
}

///|
/// F4.7 上标与下标
test "F4.7 上标与下标" {
  let html = frag("H\\ :sub:`2`\\ O and E=MC\\ :sup:`2`\n")
  assert_true(html.contains("<sub>2</sub>"))
  assert_true(html.contains("<sup>2</sup>"))
}

///|
/// F4.8 缩写与首字母缩略
test "F4.8 缩写" {
  assert_true(
    frag(":abbreviation:`HTML (HyperText)`\n").contains(
      "<abbr>HTML (HyperText)</abbr>",
    ),
  )
  assert_true(frag(":acronym:`NASA`\n").contains("<abbr>NASA</abbr>"))
}

///|
/// F4.9 行内数学 / 代码 / 原文（raw 一律转义，见 §4.4 安全边界）
test "F4.9 行内数学与代码" {
  assert_true(frag(":math:`a^2`\n").contains("<span class=\"math\">a^2</span>"))
  assert_true(frag(":code:`v=1`\n").contains("<code>v=1</code>"))
  assert_true(frag(":raw:`<b>x</b>`\n").contains("&lt;b&gt;x&lt;/b&gt;"))
}

///|
/// F4.10 `ref` 角色属 Sphinx 扩展：第一版不做，按未知角色处理
test "F4.10 ref 角色未实现" {
  let doc = parse(":ref:`label`\n")
  assert_true(doc.messages.length() > 0)
}

///|
/// F4.11 转义
test "F4.11 转义" {
  let html = frag("\\*not em\\*\n")
  assert_true(html.contains("*not em*"))
  assert_false(html.contains("<em>"))
}

///|
/// F4.12 行内嵌套限制：字面内部不递归
test "F4.12 行内嵌套限制" {
  let html = frag("``**not strong**``\n")
  assert_false(html.contains("<strong>"))
  assert_true(html.contains("**not strong**"))
}

///|
/// F4.13 未闭合标记恢复：原文保留 + system_message
test "F4.13 未闭合标记恢复" {
  let doc = parse("*unclosed text\n")
  let html = render_document(doc, standalone=false)
  assert_true(html.contains("*unclosed text"))
  assert_true(doc.messages.length() > 0)
}

///|
test "F3.5 pull-quote 与 highlights 指令" {
  let pq = frag(".. pull-quote::\n\n   Quoted text.\n")
  assert_true(pq.contains("<blockquote class=\"pull-quote\">"))
  let hl = frag(".. highlights::\n\n   Highlighted text.\n")
  assert_true(hl.contains("<blockquote class=\"highlights\">"))
}
