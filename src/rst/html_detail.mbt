///|
fn HtmlWriter::render_contents(
  self : HtmlWriter,
  entries : Array[ContentsEntry],
  outer : Bool,
  auto : Bool,
) -> Unit {
  if entries.length() == 0 {
    return
  }
  // P2-6：auto-toc 只在启用 sectnum 时出现；内层 `simple` 只在外层有
  let base = if auto { "auto-toc" } else { "" }
  let cls = if outer {
    if base.is_empty() {
      "simple"
    } else {
      base + " simple"
    }
  } else {
    base
  }
  if cls.is_empty() {
    self.w("<ul>\n")
  } else {
    self.w("<ul class=\"" + cls + "\">\n")
  }
  for e in entries {
    self.w(
      "<li><p><a class=\"reference internal\" href=\"#" + esc_attr(e.id) + "\">",
    )
    self.render_inlines(e.title)
    self.w("</a></p>\n")
    self.render_contents(e.children, false, auto)
    self.w("</li>\n")
  }
  self.w("</ul>\n")
}

///|
fn HtmlWriter::render_label(
  self : HtmlWriter,
  label : String,
  backref : String?,
) -> Unit {
  self.w("<span class=\"label\"><span class=\"fn-bracket\">[</span>")
  match backref {
    Some(ref_id) =>
      self.w(
        "<a role=\"doc-backlink\" href=\"#" +
        esc_attr(ref_id) +
        "\">" +
        esc(label) +
        "</a>",
      )
    None => self.w(esc(label))
  }
  self.w("<span class=\"fn-bracket\">]</span></span>\n")
}

///|
fn HtmlWriter::render_line_items(
  self : HtmlWriter,
  items : Array[LineItem],
) -> Unit {
  self.w("<div class=\"line-block\">\n")
  for it in items {
    self.w("<div class=\"line\">")
    self.render_inlines(it.text)
    self.w("</div>\n")
    if it.children.length() > 0 {
      self.render_line_items(it.children)
    }
  }
  self.w("</div>\n")
}

///|
/// 列表开标签：simple 类仅在父级非 simple 时输出（docutils compact_simple 语义）
fn HtmlWriter::render_list_open(
  self : HtmlWriter,
  tag : String,
  kind : String,
  simple : Bool,
  classes~ : Array[String] = [],
) -> Unit {
  let mut cls = kind
  // P2-5：class:: 加的类排在最前，simple 在后（对齐 docutils 的 class 顺序）
  if !classes.is_empty() {
    cls = if cls.is_empty() {
      join_classes(classes)
    } else {
      join_classes(classes) + " " + cls
    }
  }
  if simple && !self.in_simple {
    cls = if cls.is_empty() { "simple" } else { cls + " simple" }
  }
  if cls.is_empty() {
    self.w("<" + tag + ">\n")
  } else {
    self.w("<" + tag + " class=\"" + cls + "\">\n")
  }
  if simple {
    self.in_simple = true
  }
}

///|
fn HtmlWriter::render_list_close(self : HtmlWriter, tag : String) -> Unit {
  self.in_simple = false
  self.w("</" + tag + ">\n")
}

///|
/// 提示块 class：`admonition` + kind + 附加类，去重后按字母序（对齐 docutils）。
fn admonition_classes(kind : String, classes : Array[String]) -> String {
  let all : Array[String] = ["admonition", kind]
  for c in classes {
    all.push(c)
  }
  let uniq : Array[String] = []
  for c in all {
    if !uniq.contains(c) {
      uniq.push(c)
    }
  }
  let mut i = 1
  while i < uniq.length() {
    let v = uniq[i]
    let mut j = i
    while j > 0 && uniq[j - 1].compare(v) < 0 {
      uniq[j] = uniq[j - 1]
      j = j - 1
    }
    uniq[j] = v
    i = i + 1
  }
  join_classes(uniq)
}

///|
fn join_classes(classes : Array[String]) -> String {
  let buf = StringBuilder()
  let mut first = true
  for c in classes {
    if !first {
      buf.write_string(" ")
    }
    buf.write_string(c)
    first = false
  }
  buf.to_string()
}

///|
fn HtmlWriter::render_img_attrs(self : HtmlWriter, img : ImageData) -> Unit {
  let alt = img.alt.unwrap_or(img.uri)
  self.w(" alt=\"" + esc_attr(alt) + "\"")
  let classes : Array[String] = []
  match img.align {
    Some(a) => classes.push("align-" + a)
    None => ()
  }
  for c in img.classes {
    classes.push(c)
  }
  if classes.length() > 0 {
    self.w(" class=\"" + esc_attr(join_classes(classes)) + "\"")
  }
  match img.height {
    Some(h) =>
      match parse_dec(h) {
        Some(_) => self.w(" height=\"" + esc_attr(scaled(h, img.scale)) + "\"")
        None => ()
      }
    None => ()
  }
  self.w(" src=\"" + esc_attr(img.uri) + "\"")
  match img.width {
    Some(wd) =>
      match parse_dec(wd) {
        Some(_) => self.w(" width=\"" + esc_attr(scaled(wd, img.scale)) + "\"")
        None =>
          self.w(" style=\"width: " + esc_attr(scaled(wd, img.scale)) + ";\"")
      }
    None => ()
  }
  match img.height {
    Some(h) =>
      if parse_dec(h) is None {
        self.w(" style=\"height: " + esc_attr(h) + ";\"")
      }
    None => ()
  }
}

///|
fn scaled(value : String, scale : String?) -> String {
  match scale {
    None => value
    Some(s) =>
      match parse_dec(s) {
        None => value
        Some(pct) => {
          // 数值部分与单位分离后再缩放（100px + scale 50 → 50px）
          let mut i = 0
          while i < value.length() {
            let c = value.at(i).to_int()
            if (c >= 48 && c <= 57) || c == 46 {
              i = i + 1
            } else {
              break
            }
          }
          match parse_dec(sub(value, 0, i)) {
            None => value
            Some(base) => (base * pct / 100).to_string() + sub_from(value, i)
          }
        }
      }
  }
}

///|
fn HtmlWriter::render_table(self : HtmlWriter, node : TableNode) -> Unit {
  self.w("<table>\n")
  match node.caption {
    Some(c) => {
      self.w("<caption>")
      self.render_inlines(c)
      self.w("</caption>\n")
    }
    None => ()
  }
  self.render_colgroup(node)
  if node.head.length() > 0 {
    self.w("<thead>\n")
    for row in node.head {
      self.render_row(row, true)
    }
    self.w("</thead>\n")
  }
  self.w("<tbody>\n")
  for row in node.body {
    self.render_row(row, false)
  }
  self.w("</tbody>\n</table>\n")
}

///|
fn HtmlWriter::render_row(
  self : HtmlWriter,
  row : TableRow,
  in_head : Bool,
) -> Unit {
  self.w("<tr>")
  for cell in row.cells {
    let tag = if in_head || cell.is_head { "th" } else { "td" }
    self.w("<" + tag)
    if in_head {
      self.w(" class=\"head\"")
    }
    if cell.colspan > 1 {
      self.w(" colspan=\"" + cell.colspan.to_string() + "\"")
    }
    if cell.rowspan > 1 {
      self.w(" rowspan=\"" + cell.rowspan.to_string() + "\"")
    }
    self.w(">")
    self.render_blocks(cell.body)
    self.w("</" + tag + ">\n")
  }
  self.w("</tr>\n")
}

///|
pub fn HtmlWriter::render_inlines(
  self : HtmlWriter,
  items : Array[Inline],
) -> Unit {
  for it in items {
    self.render_inline(it)
  }
}

///|
pub fn HtmlWriter::render_inline(self : HtmlWriter, it : Inline) -> Unit {
  match it {
    Text(t) => self.w(esc(t))
    Emph(kids) => self.wrap("em", kids)
    Strong(kids) => self.wrap("strong", kids)
    Literal(t) =>
      self.w("<span class=\"docutils literal\">" + esc(t) + "</span>")
    TitleRef(t) => self.w("<cite>" + esc(t) + "</cite>")
    RoleEl(tag, t, classes) =>
      // P1-4：自定义角色的 class 挂在元素自身（docutils 语义）
      if classes.is_empty() {
        self.w("<" + tag + ">" + esc(t) + "</" + tag + ">")
      } else {
        self.w(
          "<" +
          tag +
          " class=\"" +
          esc_attr(classes.join(" ")) +
          "\">" +
          esc(t) +
          "</" +
          tag +
          ">",
        )
      }
    Code(t) => self.w("<code>" + esc(t) + "</code>")
    MathText(t) => self.w("<span class=\"math\">" + esc(t) + "</span>")
    Subscript(t) => self.w("<sub>" + esc(t) + "</sub>")
    Superscript(t) => self.w("<sup>" + esc(t) + "</sup>")
    Abbrev(t, expl) =>
      match expl {
        Some(e) =>
          self.w("<abbr title=\"" + esc_attr(e) + "\">" + esc(t) + "</abbr>")
        None => self.w("<abbr>" + esc(t) + "</abbr>")
      }
    Raw(t) => self.w(esc(t))
    Ref(kids, href) => {
      if href.has_prefix("#") {
        self.w(
          "<a class=\"reference internal\" href=\"" + esc_attr(href) + "\">",
        )
      } else {
        self.w(
          "<a class=\"reference external\" href=\"" + esc_attr(href) + "\">",
        )
      }
      self.render_inlines(kids)
      self.w("</a>")
    }
    FnRef(href, label, ref_id) =>
      self.w(
        "<a class=\"brackets\" href=\"" +
        esc_attr(href) +
        "\" id=\"" +
        esc_attr(ref_id) +
        "\" role=\"doc-noteref\"><span class=\"fn-bracket\">[</span>" +
        esc(label) +
        "<span class=\"fn-bracket\">]</span></a>",
      )
    CiteRef(href, label, ref_id) =>
      self.w(
        "<a class=\"citation-reference\" href=\"" +
        esc_attr(href) +
        "\" id=\"" +
        esc_attr(ref_id) +
        "\" role=\"doc-biblioref\">[" +
        esc(label) +
        "]</a>",
      )
    ImageInline(img) => {
      self.w("<img")
      self.render_img_attrs(img)
      self.w(" />")
    }
    NamedRef(kids, name) => {
      self.render_inlines(kids)
      self.w(esc("_" + name))
    }
    AnonRef(kids) => {
      self.render_inlines(kids)
      self.w("__")
    }
    UriRef(kids, _) => self.render_inlines(kids)
    SubstRef(name) => self.w(esc("|" + name + "|"))
    FootRef(label, _, _) => self.w(esc("[" + label + "]_"))
    SectNum(t) => self.w("<span class=\"sectnum\">" + esc(t) + "</span>")
    Problematic(text, _) =>
      self.w("<span class=\"problematic\">" + esc(text) + "</span>")
  }
}

///|
fn HtmlWriter::wrap(
  self : HtmlWriter,
  tag : String,
  kids : Array[Inline],
) -> Unit {
  self.w("<" + tag + ">")
  self.render_inlines(kids)
  self.w("</" + tag + ">")
}
