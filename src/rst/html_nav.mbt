///|
/// 目录导航渲染（P2：local / class / role 与 docutils 对齐）。
fn HtmlWriter::render_contents_nav(
  self : HtmlWriter,
  entries : Array[ContentsEntry],
  title : String,
  auto : Bool,
  is_local : Bool,
  top : Bool,
  classes : Array[String],
) -> Unit {
  let shown = if title.is_empty() { "Contents" } else { title }
  // 类名顺序对齐 docutils：contents + `:class:` + local
  let mut cls = "contents"
  for c in classes {
    cls = cls + " " + c
  }
  if is_local {
    cls = cls + " local"
  }
  self.w(
    "<nav class=\"" +
    esc_attr(cls) +
    "\" id=\"" +
    esc_attr(make_id(shown)) +
    "\"",
  )
  // P2：role 只在目录是文档的直接子节点时出现（docutils 同）
  if top {
    self.w(" role=\"doc-toc\"")
  }
  self.w(">\n")
  // 局部目录默认不显示题目；显式标题或非局部目录才输出 topic-title
  if !(is_local && title.is_empty()) {
    self.w(
      "<p class=\"topic-title\"><a class=\"reference internal\" href=\"#top\">",
    )
    self.w(esc(shown))
    self.w("</a></p>\n")
  }
  self.render_contents(entries, true, auto)
  self.w("</nav>\n")
}
