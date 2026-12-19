///|
/// P0-1：间接目标 `.. _a: b_` 应解析到 b 的 URI，而不是把 "b_" 当 URL。
test "P0-1 间接目标解析到 URI" {
  let html = frag(".. _a: b_\n.. _b: http://x\n\nSee a_.\n")
  assert_true(html.contains("href=\"http://x\""))
  assert_false(html.contains("href=\"b_\""))
}

///|
/// P0-1：间接目标指向内部目标（无 URI）时解析为 #id。
test "P0-1 间接目标解析到内部锚点" {
  let html = frag(".. _a: b_\n.. _b:\n\nSee a_.\n\nPara.\n")
  assert_true(html.contains("href=\"#b\""))
}

///|
/// P0-1：循环间接目标不能死循环，必须正常产出。
test "P0-1 循环间接目标不死循环" {
  let html = frag(".. _a: b_\n.. _b: a_\n\nSee a_.\n")
  assert_true(html.contains("See"))
}

///|
/// P0-1：`.. title::` 是文档元信息，docutils 不把它渲染成 `<h1 class="title">`；
/// 只有从节标题提升来的标题才占 `<h1>`。
test "P0-1 title 指令不产生 h1" {
  let html = to_html(".. title:: My Doc Title\n\nBody para.\n")
  assert_true(html.contains("<title>My Doc Title</title>"))
  assert_false(html.contains("<h1 class=\"title\">"))
}

///|
/// P0-1：提升来的节标题必须占 `<h1 class="title">`（防止上一条把正常路径一起关掉）。
test "P0-1 提升标题仍输出 h1" {
  let html = to_html("Doc Title\n=========\n\nBody text.\n")
  assert_true(html.contains("<h1 class=\"title\">Doc Title</h1>"))
}

///|
/// P1-3：`replace` 的多行正文必须完整保留。
test "P1-3 多行 replace 保留第二行" {
  let html = frag(".. |x| replace:: a\n   b\n\nVal |x| end.\n")
  assert_true(html.contains("b end"))
  assert_true(html.contains("a\nb"))
}

///|
/// P2-4：文档副标题不进 section，单独渲染为 subtitle。
test "P2-4 副标题不进 section" {
  let html = to_html(
    "Doc Title\n=========\n\nSub Title\n---------\n\nBody text.\n",
    standalone=false,
  )
  assert_false(html.contains("<h2>Sub Title</h2>"))
  assert_false(html.contains("<section id=\"sub-title\">"))
}

///|
/// P2-4：standalone 输出 title 与 subtitle。
test "P2-4 standalone 输出 title 与 subtitle" {
  let html = to_html(
    "Doc Title\n=========\n\nSub Title\n---------\n\nBody text.\n",
  )
  assert_true(html.contains("<title>Doc Title</title>"))
  assert_true(html.contains("<h1 class=\"title\">Doc Title</h1>"))
  assert_true(
    html.contains("<p class=\"subtitle\" id=\"sub-title\">Sub Title</p>"),
  )
}

///|
/// P2-4：标题节在子节之前还有正文时，子节不是副标题。
test "P2-4 子节前有正文不提升为副标题" {
  let html = to_html(
    "Doc Title\n=========\n\nlead text\n\nSub Title\n---------\n\nBody.\n",
  )
  assert_false(html.contains("class=\"subtitle\""))
  assert_true(html.contains("<h2>Sub Title</h2>"))
}

///|
/// P2-5：`.. class::` 加到紧随其后的段落上。
test "P2-5 class 指令作用于下一段落" {
  let html = frag(".. class:: special\n\nPara one.\n")
  assert_true(html.contains("<p class=\"special\">Para one.</p>"))
  assert_false(html.contains("Unknown directive"))
}

///|
/// P2-5：连续两个 class 指令累积。
test "P2-5 class 指令累积" {
  let html = frag(".. class:: a\n\n.. class:: b\n\nPara.\n")
  assert_true(html.contains("<p class=\"a b\">Para.</p>"))
}

///|
/// P2-5：class 指令后没有元素时报错。
test "P2-5 class 指令无后继元素报错" {
  let html = frag(".. class:: a\n")
  assert_true(html.contains("system-message"))
}

///|
/// P2-5：header/footer 属文档级，片段里不出现。
test "P2-5 header footer 不进片段" {
  let body = to_html(
    ".. header:: Page header\n\n.. footer:: Footer line\n\nBody.\n",
    standalone=false,
  )
  assert_false(body.contains("Page header"))
  assert_false(body.contains("Footer line"))
}

///|
/// P2-5：header/footer 在 standalone 中渲染成 header/footer 元素。
test "P2-5 header footer 渲染到 standalone" {
  let html = to_html(
    ".. header:: Page header\n\n.. footer:: Footer line\n\nBody.\n",
  )
  assert_true(html.contains("<header>\n<p>Page header</p>\n</header>"))
  assert_true(html.contains("<footer>\n<p>Footer line</p>\n</footer>"))
}

///|
/// B9：`.. title::` 仅写入 document title，不回填 HTML `<title>`（无节标题时为空）。
test "B9 title 指令写入 title 标签并优先于节标题" {
  let doc = parse(".. title:: My Doc Title\n\nSec\n===\n\nBody.\n")
  assert_true(doc.meta_title is Some(_))
  let html = to_html(".. title:: My Doc Title\n\nSec\n===\n\nBody.\n")
  assert_true(html.contains("<title>My Doc Title</title>"))
  assert_true(html.contains("<h1 class=\"title\">Sec</h1>"))
}

///|
/// P2-5：`date` 在正文里只能用于替换定义，docutils 报 Invalid context。
test "P2-5 date 指令正文上下文报错" {
  let html = frag(".. date:: 2026-12-06\n")
  assert_true(html.contains("Invalid context"))
  assert_true(html.contains("2026-12-06"))
}

///|
/// P1-3：替换定义里的 `date` 需要系统时钟，本项目（wasm-gc）取不到时间。
/// 明确不支持：不回显格式串假当日期，而是给出诊断并替换为空文本。
test "P1-3 替换定义 date 明确不支持" {
  let doc = parse(".. |d| date:: %Y-%m-%d\n\nToday: |d|\n")
  assert_true(doc.messages.length() > 0)
  assert_true(doc.messages[0].contains("\"date\" directive"))
  let html = render_document(doc, standalone=false)
  assert_false(html.contains("%Y-%m-%d"))
  assert_true(html.contains("Today:"))
}

///|
/// P1-4：`.. line-block::` 与 `| line` 行块语法是两回事，这里是指令版本。
test "P1-4 line-block 指令" {
  let html = frag(".. line-block::\n\n   first line\n   second *emph* line\n")
  assert_true(html.contains("<div class=\"line-block\">"))
  assert_true(html.contains("<div class=\"line\">first line</div>"))
  assert_true(
    html.contains("<div class=\"line\">second <em>emph</em> line</div>"),
  )
}

///|
/// P1-4：line-block 里的空行产出 `<div class="line"><br /></div>`。
test "P1-4 line-block 空行输出 br" {
  let html = frag(".. line-block::\n\n   first\n\n   third\n")
  assert_true(html.contains("<div class=\"line\"><br /></div>"))
}

///|
/// P1-4：`default-role` 之后单个反引号按指定角色解析。
test "P1-4 default-role 生效" {
  let html = frag(".. default-role:: emphasis\n\nplain `emph text` here\n")
  assert_true(html.contains("<em>emph text</em>"))
  assert_false(html.contains("<cite>"))
}

///|
/// P1-4：`role` 定义的自定义角色把角色名加成 class。
test "P1-4 role 自定义角色" {
  let html = frag(".. role:: hi(strong)\n\n:hi:`hello` tail\n")
  assert_true(html.contains("<strong class=\"hi\">hello</strong>"))
  assert_false(html.contains(":hi:"))
}

///|
/// P1-4：`role` 带 `:class:` 时以选项 class 为准，不再叠加角色名。
test "P1-4 role 带 class 选项" {
  let html = frag(".. role:: eh(emphasis)\n   :class: warn\n\n:eh:`x` y\n")
  assert_true(html.contains("<em class=\"warn\">x</em>"))
}

///|
/// P1-4：未知基角色应报错且不定义该角色。
test "P1-4 role 未知基角色报错" {
  let doc = parse(".. role:: zz(nosuchbase)\n\n:zz:`q`\n")
  assert_true(doc.messages.length() > 0)
  assert_true(doc.messages[0].contains("Unknown interpreted text role"))
  let html = render_document(doc, standalone=false)
  assert_true(html.contains(":zz:"))
}

///|
/// P2-5 顺带发现：`.. __:` / 注释出现在节标题之前时，docutils 仍然提升文档标题
/// （目标与注释不阻断提升），本项目原先不提升，导致多套一层 <section>。
test "P2-5 前置目标不阻断标题提升" {
  let html = to_html(
    ".. __: http://a.example\n.. __: http://b.example\n\nTitle Here\n==========\n\nSee one__ here.\n",
  )
  assert_true(html.contains("<h1 class=\"title\">Title Here</h1>"))
  assert_false(html.contains("<h2>Title Here</h2>"))
}

///|
/// P2-6：contents 的 `<nav>` id 来自标题（docutils 用标题 slug），不是固定 "contents"。
test "P2-6 contents nav id 取标题 slug" {
  let html = frag(".. contents:: Table\n\nOne\n===\n\nText.\n")
  assert_true(
    html.contains("<nav class=\"contents\" id=\"table\" role=\"doc-toc\">"),
  )
}

///|
/// P2-6：没有 `sectnum` 时 docutils 不给目录加 auto-toc。
test "P2-6 无 sectnum 不加 auto-toc" {
  let html = frag(".. contents:: Table\n\nOne\n===\n\nText.\n")
  assert_true(html.contains("<ul class=\"simple\">"))
  assert_false(html.contains("auto-toc"))
}

///|
/// P3-6：未注册角色保留原始写法，作为 problematic 呈现。
test "P3-6 uri-reference 角色保留原文" {
  let html = frag(":uri-reference:`http://e.com/y`\n")
  assert_true(html.contains("problematic"))
  assert_true(html.contains(":uri-reference:`http://e.com/y`"))
}

///|
/// P3-6：anonymous-reference 角色同样保留原文并给出角色名错误消息。
test "P3-6 anonymous-reference 角色报未知角色" {
  let doc = parse(":anonymous-reference:`demo <http://e.com/w>`\n")
  assert_true(doc.messages.length() > 0)
  assert_true(doc.messages[0].contains("Unknown interpreted text role"))
  let html = render_document(doc, standalone=false)
  assert_true(html.contains(":anonymous-reference:"))
  assert_true(html.contains("&lt;http://e.com/w&gt;"))
}

///|
/// 附带：literal-block 类名不应重复。
test "P1-3 literal-block 类名不重复" {
  let html = frag("::\n\n   code\n")
  assert_false(html.contains("literal-block literal-block"))
}
