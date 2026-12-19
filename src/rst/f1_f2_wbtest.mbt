///|
/// 测试辅助：源码 → body 片段。
fn frag(src : String) -> String {
  to_html(src, standalone=false)
}

///|
/// F1.1 行列切分与尾随空白裁剪
test "F1.1 尾随空白裁剪" {
  assert_true(frag("A   \n\nB\t\n").contains("<p>A</p>"))
}

///|
/// F1.2 制表符按 8 列展开
test "F1.2 制表符展开" {
  assert_true(frag("A\n\n\tindented\n").contains("<blockquote>"))
}

///|
/// F1.3 `\r\n` 归一为 `\n`
test "F1.3 行尾统一" {
  let html = frag("A\r\n\r\nB\r\n")
  assert_true(html.contains("<p>A</p>"))
  assert_false(html.contains("\r"))
}

///|
/// F1.4 最小公共缩进剥离
test "F1.4 公共缩进剥离" {
  let html = frag("  A\n\n  B\n")
  assert_true(html.contains("<p>A</p>"))
  assert_false(html.contains("<blockquote>"))
}

///|
/// F1.5 连续空行归一
test "F1.5 空行归一" {
  let html = frag("A\n\n\n\nB\n")
  assert_true(html.contains("<p>A</p>"))
  assert_true(html.contains("<p>B</p>"))
}

///|
/// F2.1 节与标题：装饰字符首次出现顺序决定层级
test "F2.1 节与标题" {
  let html = frag("One\n===\n\nSub\n---\n\nTwo\n===\n")
  assert_true(html.contains("<h2>One</h2>"))
  assert_true(html.contains("<h3>Sub</h3>"))
  assert_true(html.contains("<h2>Two</h2>"))
}

///|
/// F2.2 层级冲突：同一装饰字符上下样式不一致 → system_message
test "F2.2 层级冲突检测" {
  let doc = parse("====\nT1\n====\n\nT2\n====\n")
  assert_true(doc.messages.length() > 0)
}

///|
/// F2.3 段落：连续非空行合并
test "F2.3 段落合并" {
  assert_true(frag("alpha\nbeta\n").contains("<p>alpha\nbeta</p>"))
}

///|
/// F2.4 项目符号列表
test "F2.4 项目符号列表" {
  let html = frag("- a\n- b\n")
  assert_true(html.contains("<ul"))
  assert_true(html.contains("<li><p>a</p>"))
}

///|
/// F2.5 枚举列表
test "F2.5 枚举列表" {
  let html = frag("1. a\n2. b\n")
  assert_true(html.contains("<ol"))
  assert_true(html.contains("<li><p>b</p>"))
}

///|
/// F2.6 定义列表
test "F2.6 定义列表" {
  let html = frag("term\n   definition\n")
  assert_true(html.contains("<dt>term</dt>"))
  assert_true(html.contains("<dd><p>definition</p>"))
}

///|
/// F2.7 字段列表
test "F2.7 字段列表" {
  // 文首字段列表属于 docinfo（B8）；正文中的字段列表才渲染为 field-list
  let html = frag("Intro paragraph.\n\n:Name: value\n")
  assert_true(html.contains("<dl class=\"field-list"))
  assert_true(html.contains("<span class=\"colon\">:</span>"))
}

///|
/// F2.8 选项列表
test "F2.8 选项列表" {
  let html = frag("-a  short option\n--long=val  long option\n")
  assert_true(html.contains("<dl class=\"option-list\">"))
  assert_true(html.contains("<span class=\"option\">-a</span>"))
  assert_true(html.contains("<var>val</var>"))
}

///|
/// F2.9 块引用
test "F2.9 块引用" {
  assert_true(frag("para\n\n   quoted\n").contains("<blockquote>"))
}

///|
/// F2.10 行块
test "F2.10 行块" {
  let html = frag("| line one\n| line two\n")
  assert_true(html.contains("<div class=\"line-block\">"))
  assert_true(html.contains("line two"))
}

///|
/// F2.11 字面块：段末 `::`
test "F2.11 字面块" {
  let html = frag("Example::\n\n   code here\n")
  assert_true(html.contains("<pre class=\"literal-block\">code here</pre>"))
  assert_false(html.contains("::"))
}

///|
/// F2.12 引用式字面块
test "F2.12 引用式字面块" {
  let html = frag("::\n\n   > quoted\n")
  assert_true(html.contains("<pre class=\"literal-block\">&gt; quoted</pre>"))
}

///|
/// F2.13 doctest 块
test "F2.13 doctest 块" {
  let html = frag(">>> 1 + 1\n2\n")
  assert_true(html.contains("<pre class=\"code python doctest\">"))
  assert_true(html.contains("&gt;&gt;&gt; 1 + 1"))
}

///|
/// F2.14 过渡线
test "F2.14 过渡线" {
  assert_true(frag("A\n\n----\n\nB\n").contains("<hr class=\"docutils\" />"))
}

///|
/// F2.15 网格表
test "F2.15 网格表" {
  let html = frag("+---+---+\n| a | b |\n+===+===+\n| 1 | 2 |\n+---+---+\n")
  assert_true(html.contains("<thead>"))
  assert_true(html.contains("<th class=\"head\">"))
  assert_true(html.contains("<td><p>1</p>"))
}

///|
/// F2.16 简单表
test "F2.16 简单表" {
  let html = frag(
    "=====  =====\ncol 1  col 2\n=====  =====\na      b\n=====  =====\n",
  )
  assert_true(html.contains("<thead>"))
  assert_true(html.contains("<p>col 1</p>"))
  assert_true(html.contains("<p>a</p>"))
}

///|
/// F2.17 表格类指令
test "F2.17 表格类指令" {
  let csv = frag(
    ".. csv-table:: Cap\n   :header: \"h1\", \"h2\"\n\n   \"a\", \"b\"\n",
  )
  assert_true(csv.contains("<caption>Cap</caption>"))
  assert_true(csv.contains("<p>h1</p>"))
  let list = frag(
    ".. list-table:: L\n   :header-rows: 1\n\n   * - x\n     - y\n",
  )
  assert_true(list.contains("<caption>L</caption>"))
  assert_true(list.contains("<p>x</p>"))
}

///|
/// F2.18 显式标记分派失败：未知指令 → system_message + 原文保留
test "F2.18 未知指令保留原文" {
  let html = frag(".. unknown-directive::\n\n   body text\n")
  assert_true(html.contains("system-message"))
  assert_true(html.contains(".. unknown-directive::"))
  assert_true(html.contains("body text"))
}

///|
/// F2.19 注释不产出内容
test "F2.19 注释" {
  let html = frag(".. a comment\n\nvisible\n")
  assert_false(html.contains("a comment"))
  assert_true(html.contains("<p>visible</p>"))
}

///|
/// F2.20 空注释
test "F2.20 空注释" {
  let html = frag("..\n\nvisible\n")
  assert_true(html.contains("<p>visible</p>"))
}

///|
/// F2.21 文档树不可变：同一源码两次渲染结果一致
test "F2.21 文档树不可变" {
  let src = "Title\n=====\n\npara\n"
  let a = to_html(src, standalone=false)
  let b = render_document(parse(src), standalone=false)
  assert_eq(a, b)
}
