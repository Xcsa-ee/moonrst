///|
fn frag_with(
  src : String,
  base_dir~ : String = "",
  clock~ : (() -> DateTime)? = None,
  url_fetcher~ : ((String) -> String?)? = None,
) -> String {
  render_document(
    parse_with(src, base_dir~, clock~, url_fetcher~),
    standalone=false,
  )
}

///|
test "B1 include 读取受控相对文件" {
  let src = ".. include:: 32-include.inc.txt\n"
  let doc = parse_with(src, base_dir="tests/fixtures")
  assert_eq(doc.messages.length(), 0)
  let html = render_document(doc, standalone=false)
  assert_true(html.contains("Included <em>emphasis</em> text."))
  assert_true(html.contains("Second included paragraph."))
}

///|
test "B1 include 支持 literal/code/start-after" {
  let lit = frag_with(
    ".. include:: 32-include.inc.txt\n   :literal:\n",
    base_dir="tests/fixtures",
  )
  assert_true(lit.contains("Included *emphasis* text."))
  assert_false(lit.contains("<em>emphasis</em>"))
  let code = frag_with(
    ".. include:: 32-include.inc.txt\n   :code: text\n",
    base_dir="tests/fixtures",
  )
  assert_true(code.contains("code text literal-block"))
  let slice = frag_with(
    ".. include:: 32-include.inc.txt\n   :start-after: Included\n",
    base_dir="tests/fixtures",
  )
  assert_true(slice.contains("<em>emphasis</em>"))
  assert_false(slice.contains("Included"))
}

///|
test "B1 include 拒绝路径穿越与绝对路径" {
  let up = parse_with(".. include:: ../moon.mod\n", base_dir="tests/fixtures")
  assert_true(up.messages.length() > 0)
  assert_true(up.messages[0].contains("refusing path"))
  let html = render_document(up, standalone=false)
  assert_true(html.contains("system-message"))
  assert_false(html.contains("name = \"Xcsa-ee/moonrst\""))
  let abs = parse_with(".. include:: /etc/passwd\n", base_dir="tests/fixtures")
  assert_true(abs.messages.length() > 0)
  assert_true(abs.messages[0].contains("refusing path"))
}

///|
test "B1 include 缺失文件给出诊断" {
  let doc = parse_with(
    ".. include:: missing-file.rst\n",
    base_dir="tests/fixtures",
  )
  assert_true(doc.messages.length() == 1)
  assert_true(doc.messages[0].contains("cannot read"))
}

///|
test "B3 raw :file: 读取受控相对文件" {
  let src =
    #|.. raw:: html
    #|   :file: 33-raw-file.html
    #|
  let doc = parse_with(src, base_dir="tests/fixtures")
  assert_eq(doc.messages.length(), 0)
  let html = render_document(doc, standalone=false)
  assert_true(html.contains("<b>FROM FILE</b>"))
  let bad = parse_with(
    ".. raw:: html\n   :file: ../moon.mod\n",
    base_dir="tests/fixtures",
  )
  assert_true(bad.messages.length() > 0)
  assert_true(bad.messages[0].contains("cannot read guarded file"))
}

///|
test "B4 raw :url: 宿主注入 fetcher 时读取" {
  let src =
    #|.. raw:: html
    #|   :url: https://example.invalid/asset.html
    #|
  let doc = parse_with(
    src,
    base_dir="tests/fixtures",
    url_fetcher=Some(fn(_url) { Some("<i>FROM URL</i>") }),
  )
  assert_eq(doc.messages.length(), 0)
  let html = render_document(doc, standalone=false)
  assert_true(html.contains("<i>FROM URL</i>"))
}

///|
test "B4 fixture raw :url: 在注入 fetcher 下成功读取" {
  let src = @fs.read_file_to_string("tests/fixtures/38-raw-url.rst") catch {
    _ => ""
  }
  assert_false(src.is_empty())
  let doc = parse_with(
    src,
    base_dir="tests/fixtures",
    url_fetcher=Some(url => {
      if url == "https://example.invalid/asset.html" {
        Some("<b>FETCHED</b>")
      } else {
        None
      }
    }),
  )
  assert_eq(doc.messages.length(), 0)
  let html = render_document(doc, standalone=false)
  assert_true(html.contains("<b>FETCHED</b>"))
}

///|
test "B4 raw :url: 无 fetcher 与非法 scheme 被拒绝" {
  let src =
    #|.. raw:: html
    #|   :url: https://example.invalid/asset.html
    #|
  let doc = parse_with(src, base_dir="tests/fixtures")
  assert_true(doc.messages.length() == 1)
  assert_true(doc.messages[0].contains("cannot fetch URL"))
  let bad = parse_with(
    ".. raw:: html\n   :url: ftp://example.invalid/x\n",
    base_dir="tests/fixtures",
    url_fetcher=Some(fn(_url) { Some("<b>x</b>") }),
  )
  assert_true(bad.messages.length() == 1)
  assert_true(bad.messages[0].contains("scheme guard"))
}

///|
test "B5 date 替换使用宿主注入时钟" {
  let src =
    #|.. |today| date:: %Y-%m-%d
    #|
    #|Today: |today|.
  let doc = parse_with(src, clock=Some(fn() { DateTime::new(2026, 12, 19) }))
  assert_eq(doc.messages.length(), 0)
  let html = render_document(doc, standalone=false)
  assert_true(html.contains("Today: 2026-12-19."))
}

///|
test "B5 date 无时钟保留诊断且不回显格式串" {
  let doc = parse(".. |d| date:: %Y-%m-%d\n\nToday: |d|\n")
  assert_true(doc.messages.length() > 0)
  assert_true(doc.messages[0].contains("host clock"))
  let html = render_document(doc, standalone=false)
  assert_false(html.contains("%Y-%m-%d"))
}

///|
test "B7 指令 class 选项挂载" {
  let topic = frag(".. topic:: T\n   :class: special\n\n   body\n")
  assert_true(topic.contains("<aside class=\"topic special\">"))
  let sidebar = frag(
    ".. sidebar:: S\n   :class: special\n   :subtitle: Sub\n\n   body\n",
  )
  assert_true(sidebar.contains("<aside class=\"special sidebar\">"))
  assert_true(sidebar.contains("<p class=\"sidebar-subtitle\">Sub</p>"))
  let rubric = frag(".. rubric:: R\n   :class: special\n")
  assert_true(rubric.contains("<p class=\"special rubric\">R</p>"))
  let math = frag(".. math::\n   :class: special\n\n   a^2\n")
  assert_true(math.contains("special"))
  let fig = frag(".. figure:: pic.png\n   :figclass: special\n\n   cap\n")
  assert_true(fig.contains("<figure class=\"special\">"))
  let notes = frag(
    "See ext_.\n\n.. _ext: https://example.com/x\n\n.. target-notes::\n   :class: special\n",
  )
  assert_true(notes.contains("<span class=\"special\"> </span>"))
  assert_true(notes.contains("<a class=\"brackets special\""))
}

///|
test "B2 contents backlinks top/entry/none" {
  let top = frag(".. contents::\n   :backlinks: top\n\nAlpha\n-----\n\na\n")
  assert_true(top.contains("id=\"toc-entry-1\""))
  assert_true(
    top.contains(
      "<a class=\"toc-backref\" href=\"#contents\" role=\"doc-backlink\">Alpha</a>",
    ),
  )
  let entry = frag(".. contents::\n   :backlinks: entry\n\nAlpha\n-----\n\na\n")
  assert_true(
    entry.contains(
      "<a class=\"toc-backref\" href=\"#toc-entry-1\" role=\"doc-backlink\">Alpha</a>",
    ),
  )
  let none = frag(".. contents::\n   :backlinks: none\n\nAlpha\n-----\n\na\n")
  assert_false(none.contains("toc-backref"))
}

///|
test "B6 contents local 在 compound 容器内按父链生成" {
  let html = frag(
    ".. compound::\n\n   .. contents::\n      :local:\n\n   Alpha\n   ^^^^^\n\n   a\n\n   Beta\n   ^^^^\n\n   b\n",
  )
  assert_true(html.contains("<nav class=\"contents local\""))
  assert_true(html.contains("href=\"#alpha\""))
  assert_true(html.contains("href=\"#beta\""))
}

///|
test "B8 文首字段列表提升为 docinfo" {
  let html = frag(
    ":Author: Alice\n:Version: 1.0\n:Custom Field: hello\n\nBody.\n",
  )
  assert_true(html.contains("<dl class=\"docinfo simple\">"))
  assert_true(
    html.contains(
      "<dt class=\"author\">Author<span class=\"colon\">:</span></dt>",
    ),
  )
  assert_true(html.contains("<dd class=\"version\">1.0</dd>"))
  assert_true(html.contains("<dt class=\"custom-field\">Custom Field"))
  // 非文首字段列表仍保持 field-list
  let late = frag("Intro.\n\n:Name: value\n")
  assert_true(late.contains("<dl class=\"field-list"))
}

///|
test "B9 title 指令与节标题优先级" {
  let both = to_html(".. title:: Meta Title\n\nSec\n===\n\nBody.\n")
  assert_true(both.contains("<title>Meta Title</title>"))
  assert_true(both.contains("<h1 class=\"title\">Sec</h1>"))
  let only_section = to_html("Sec\n===\n\nBody.\n")
  assert_true(only_section.contains("<title>Sec</title>"))
}

///|
test "B1 路径守卫保留 Unix 风格绝对根目录" {
  let ctx = LoadCtx::new("/tmp/moonrst-fixtures", None, None)
  let ok = resolve_guarded(ctx, "sub/inc.txt")
  assert_true(
    match ok {
      Some((resolved, dir)) =>
        resolved == "/tmp/moonrst-fixtures/sub/inc.txt" &&
        dir == "/tmp/moonrst-fixtures/sub"
      None => false
    },
  )
  assert_true(resolve_guarded(ctx, "../escape.txt") is None)
  assert_true(resolve_guarded(ctx, "/etc/passwd") is None)
}
