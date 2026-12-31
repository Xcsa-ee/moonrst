///|
/// HTML 渲染上下文（L4）
priv struct HtmlWriter {
  buf : StringBuilder
  heading_offset : Int32
  mut in_simple : Bool
  // `<ul>` 进入/退出时保存与恢复父级 simple 状态（对齐 docutils 的 context 栈）
  simple_stack : Array[Bool]
}

///|
fn HtmlWriter::new(heading_offset : Int32) -> HtmlWriter {
  { buf: StringBuilder(), heading_offset, in_simple: false, simple_stack: [], }
}

///|
fn HtmlWriter::finish(self : HtmlWriter) -> String {
  self.buf.to_string()
}

///|
fn HtmlWriter::w(self : HtmlWriter, text : String) -> Unit {
  self.buf.write_string(text)
}

///|
fn HtmlWriter::render_blocks(
  self : HtmlWriter,
  blocks : Array[RstBlock],
) -> Unit {
  let mut i = 0
  while i < blocks.length() {
    match blocks[i] {
      Footnote(_, _, _, _) | Citation(_, _, _, _) => {
        // 连续脚注/引文合并到列表容器
        let is_cite = match blocks[i] {
          Citation(_, _, _, _) => true
          _ => false
        }
        let mut j = i
        let items : Array[RstBlock] = []
        while j < blocks.length() {
          let same = match blocks[j] {
            Footnote(_, _, _, _) => !is_cite
            Citation(_, _, _, _) => is_cite
            _ => false
          }
          if !same {
            break
          }
          items.push(blocks[j])
          j = j + 1
        }
        if is_cite {
          self.w("\n<div role=\"list\" class=\"citation-list\">\n")
          for it in items {
            self.render_block(it)
          }
          self.w("</div>\n")
        } else {
          self.w("\n<aside class=\"footnote-list brackets\">\n")
          for it in items {
            self.render_block(it)
          }
          self.w("</aside>\n")
        }
        i = j
      }
      _ => {
        self.render_block(blocks[i])
        i = i + 1
      }
    }
  }
}

///|
fn HtmlWriter::render_figure(
  self : HtmlWriter,
  img : ImageData,
  caption : Array[RstBlock],
  legend : Array[RstBlock],
  figwidth : String?,
  extra_classes : Array[String],
) -> Unit {
  let attrs = StringBuilder()
  let cls : Array[String] = []
  match img.align {
    Some(a) => cls.push("align-" + a)
    None => ()
  }
  for c in extra_classes {
    cls.push(c)
  }
  if cls.length() > 0 {
    attrs.write_string(" class=\"" + esc_attr(join_classes(cls)) + "\"")
  }
  match figwidth {
    Some(w) => attrs.write_string(" style=\"width: " + esc_attr(w) + "\"")
    None => ()
  }
  self.w("<figure" + attrs.to_string() + ">\n<img")
  let inner : ImageData = {
    uri: img.uri,
    alt: img.alt,
    width: img.width,
    height: img.height,
    scale: img.scale,
    align: None,
    classes: img.classes,
    target: img.target,
  }
  self.render_img_attrs(inner)
  self.w(" />\n")
  if caption.length() > 0 || legend.length() > 0 {
    self.w("<figcaption>\n")
    self.render_blocks(caption)
    if legend.length() > 0 {
      self.w("<div class=\"legend\">\n")
      self.render_blocks(legend)
      self.w("</div>\n")
    }
    self.w("</figcaption>\n")
  }
  self.w("</figure>\n")
}

///|
fn HtmlWriter::render_block(self : HtmlWriter, b : RstBlock) -> Unit {
  match b {
    Section(level, id, title, kids) => {
      let tag = "h" + (level + self.heading_offset).to_string()
      self.w("<section id=\"" + esc_attr(id) + "\">\n")
      self.w("<" + tag + ">")
      self.render_inlines(title)
      self.w("</" + tag + ">\n")
      self.render_blocks(kids)
      self.w("</section>\n")
    }
    Paragraph(inlines, id) => {
      match id {
        Some(pid) => self.w("<p id=\"" + esc_attr(pid) + "\">")
        None => self.w("<p>")
      }
      self.render_inlines(inlines)
      self.w("</p>\n")
    }
    // P2-5：class:: 尽量合并到元素自身标签；无法合并时退化为 div 包裹
    Classed(classes, Paragraph(inlines, id)) => {
      let cls = join_classes(classes)
      self.w("<p class=\"" + esc_attr(cls) + "\"")
      match id {
        Some(pid) => self.w(" id=\"" + esc_attr(pid) + "\"")
        None => ()
      }
      self.w(">")
      self.render_inlines(inlines)
      self.w("</p>\n")
    }
    Classed(classes, BulletList(items, simple)) => {
      self.render_list_open("ul", "", simple, classes~, bullet=true)
      for item in items {
        self.w("<li>")
        self.render_blocks(item)
        self.w("</li>\n")
      }
      self.render_list_close("ul", bullet=true)
    }
    Classed(classes, Topic(title, kids)) => {
      self.w(
        "<aside class=\"" +
        esc_attr("topic " + join_classes(classes)) +
        "\">\n<p class=\"topic-title\">",
      )
      self.render_inlines(title)
      self.w("</p>\n")
      self.render_blocks(kids)
      self.w("</aside>\n")
    }
    Classed(classes, Sidebar(title, subtitle, kids)) => {
      self.w(
        "<aside class=\"" +
        esc_attr(join_classes(classes) + " sidebar") +
        "\">\n<p class=\"sidebar-title\">",
      )
      self.render_inlines(title)
      self.w("</p>\n")
      match subtitle {
        Some(s) => {
          self.w("<p class=\"sidebar-subtitle\">")
          self.render_inlines(s)
          self.w("</p>\n")
        }
        None => ()
      }
      self.render_blocks(kids)
      self.w("</aside>\n")
    }
    Classed(classes, Compound(kids)) => {
      self.w(
        "<div class=\"" +
        esc_attr(join_classes(classes) + " compound") +
        "\">\n",
      )
      self.render_blocks(kids)
      self.w("</div>\n")
    }
    Classed(classes, ParsedLiteral(lines)) => {
      self.w(
        "<pre class=\"" +
        esc_attr(join_classes(classes) + " literal-block") +
        "\">",
      )
      let mut first = true
      for ln in lines {
        if !first {
          self.w("\n")
        }
        first = false
        self.render_inlines(ln)
      }
      self.w("</pre>\n")
    }
    Classed(classes, Rubric(inlines)) => {
      self.w(
        "<p class=\"" + esc_attr(join_classes(classes) + " rubric") + "\">",
      )
      self.render_inlines(inlines)
      self.w("</p>\n")
    }
    Classed(classes, LineBlock(items)) => {
      self.w(
        "<div class=\"" +
        esc_attr(join_classes(classes) + " line-block") +
        "\">\n",
      )
      for it in items {
        self.w("<div class=\"line\">")
        if it.text.is_empty() && it.children.length() == 0 {
          self.w("<br />")
        }
        self.render_inlines(it.text)
        self.w("</div>\n")
        if it.children.length() > 0 {
          self.render_line_items(it.children)
        }
      }
      self.w("</div>\n")
    }
    Classed(classes, LiteralBlock(text, base)) => {
      let merged = base.copy()
      for c in classes {
        merged.push(c)
      }
      self.literal_block(text, merged)
    }
    Classed(classes, NumberedCode(base, lines, start)) => {
      let merged = base.copy()
      for c in classes {
        merged.push(c)
      }
      self.numbered_code(merged, lines, start)
    }
    Classed(classes, Table(node)) => self.render_table_ext(node, classes)
    Classed(classes, Figure(img, caption, legend, figwidth)) =>
      self.render_figure(img, caption, legend, figwidth, classes)
    Classed(classes, inner) => {
      self.w("<div class=\"" + esc_attr(join_classes(classes)) + "\">\n")
      self.render_block(inner)
      self.w("</div>\n")
    }
    // P3：`:name:` 的 id 以锚点形式前置于元素（与内部目标同一挂载策略）
    Named(id, inner) => {
      self.w("<span id=\"" + esc_attr(id) + "\"></span>")
      self.render_block(inner)
    }
    BulletList(items, simple) => {
      self.render_list_open("ul", "", simple, bullet=true)
      for item in items {
        self.w("<li>")
        self.render_blocks(item)
        self.w("</li>\n")
      }
      self.render_list_close("ul", bullet=true)
    }
    EnumList(items, kind, simple) => {
      self.render_list_open("ol", kind, simple)
      for item in items {
        self.w("<li>")
        self.render_blocks(item)
        self.w("</li>\n")
      }
      self.render_list_close("ol")
    }
    OptionList(items) => {
      self.w("<dl class=\"option-list\">\n")
      for it in items {
        self.w("<dt><kbd>")
        let mut first = true
        for (opt, arg) in it.options {
          if !first {
            self.w(", ")
          }
          first = false
          self.w("<span class=\"option\">")
          self.w(esc(opt))
          if !arg.is_empty() {
            self.w("<var>" + esc(arg) + "</var>")
          }
          self.w("</span>")
        }
        self.w("</kbd></dt>\n<dd>")
        self.render_blocks(it.body)
        self.w("</dd>\n")
      }
      self.w("</dl>\n")
    }
    DefList(items, simple) => {
      self.w(if simple { "<dl class=\"simple\">\n" } else { "<dl>\n" })
      for it in items {
        self.w("<dt>")
        self.render_inlines(it.term)
        match it.classifier {
          Some(c) => {
            self.w("<span class=\"classifier\">")
            self.render_inlines(c)
            self.w("</span>")
          }
          None => ()
        }
        self.w("</dt>\n<dd>")
        self.render_blocks(it.body)
        self.w("</dd>\n")
      }
      self.w("</dl>\n")
    }
    FieldList(fields, simple) => {
      self.w(
        if simple {
          "<dl class=\"field-list simple\">\n"
        } else {
          "<dl class=\"field-list\">\n"
        },
      )
      for f in fields {
        self.w("<dt>")
        self.render_inlines(f.name)
        self.w("<span class=\"colon\">:</span></dt>\n<dd>")
        self.render_blocks(f.body)
        self.w("</dd>\n")
      }
      self.w("</dl>\n")
    }
    BlockQuote(kids, classes) => {
      let cls = join_classes(classes)
      if cls.is_empty() {
        self.w("<blockquote>\n")
      } else {
        self.w("<blockquote class=\"" + esc_attr(cls) + "\">\n")
      }
      self.render_blocks(kids)
      self.w("</blockquote>\n")
    }
    LineBlock(items) => {
      self.w("<div class=\"line-block\">\n")
      for it in items {
        self.w("<div class=\"line\">")
        if it.text.is_empty() && it.children.length() == 0 {
          // P1-4：line-block 的空行渲染成 <br />
          self.w("<br />")
        }
        self.render_inlines(it.text)
        self.w("</div>\n")
        if it.children.length() > 0 {
          self.render_line_items(it.children)
        }
      }
      self.w("</div>\n")
    }
    ParsedLiteral(lines) => {
      self.w("<pre class=\"literal-block\">")
      let mut first = true
      for ln in lines {
        if !first {
          self.w("\n")
        }
        first = false
        self.render_inlines(ln)
      }
      self.w("</pre>\n")
    }
    LiteralBlock(text, classes) => self.literal_block(text, classes)
    NumberedCode(classes, lines, start) =>
      self.numbered_code(classes, lines, start)
    Doctest(text) => {
      self.w("<pre class=\"code python doctest\">")
      self.w(esc(text))
      self.w("\n</pre>\n")
    }
    Transition => self.w("<hr class=\"docutils\" />\n")
    Table(node) => self.render_table_ext(node, [])
    Admonition(kind, title, kids, classes) => {
      let cls = admonition_classes(kind, classes)
      self.w("<aside class=\"" + esc_attr(cls) + "\">\n")
      if title.length() > 0 {
        self.w("<p class=\"admonition-title\">")
        self.render_inlines(title)
        self.w("</p>\n")
      }
      self.render_blocks(kids)
      self.w("</aside>\n")
    }
    Image(img) => {
      self.w("<img")
      self.render_img_attrs(img)
      self.w(" />\n")
    }
    Figure(img, caption, legend, figwidth) =>
      self.render_figure(img, caption, legend, figwidth, [])
    Topic(title, kids) => {
      self.w("<aside class=\"topic\">\n<p class=\"topic-title\">")
      self.render_inlines(title)
      self.w("</p>\n")
      self.render_blocks(kids)
      self.w("</aside>\n")
    }
    Sidebar(title, subtitle, kids) => {
      self.w("<aside class=\"sidebar\">\n<p class=\"sidebar-title\">")
      self.render_inlines(title)
      self.w("</p>\n")
      match subtitle {
        Some(s) => {
          self.w("<p class=\"sidebar-subtitle\">")
          self.render_inlines(s)
          self.w("</p>\n")
        }
        None => ()
      }
      self.render_blocks(kids)
      self.w("</aside>\n")
    }
    Rubric(inlines) => {
      self.w("<p class=\"rubric\">")
      self.render_inlines(inlines)
      self.w("</p>\n")
    }
    Container(kids, classes) => {
      let base = join_classes(classes)
      let cls = if base.is_empty() {
        "docutils container"
      } else {
        base + " docutils container"
      }
      self.w("<div class=\"" + esc_attr(cls) + "\">\n")
      self.render_blocks(kids)
      self.w("</div>\n")
    }
    Compound(kids) => {
      self.w("<div class=\"compound\">\n")
      self.render_blocks(kids)
      self.w("</div>\n")
    }
    Footnote(id, label, backref, kids) => {
      self.w(
        "<aside class=\"footnote brackets\" id=\"" +
        esc_attr(id) +
        "\" role=\"doc-footnote\">\n",
      )
      self.render_label(label, backref)
      self.render_blocks(kids)
      self.w("</aside>\n")
    }
    Citation(id, label, backref, kids) => {
      self.w(
        "<div class=\"citation\" id=\"" +
        esc_attr(id) +
        "\" role=\"doc-biblioentry\">\n",
      )
      self.render_label(label, backref)
      self.render_blocks(kids)
      self.w("</div>\n")
    }
    // 外部目标（有 URI）不产出可见节点，与 docutils 一致；
    // 内部目标保留 anchor span，供 `#id` 引用跳转。
    Target(_, Some(_)) => ()
    Target(id, None) => self.w("<span id=\"" + esc_attr(id) + "\"></span>")
    SystemMessage(msg) => {
      self.w(
        "<div class=\"system-message\">\n<p class=\"system-message-title\">",
      )
      self.w(esc(msg))
      self.w("</p>\n</div>\n")
    }
    Comment => ()
    RawBlock(format, text) =>
      // 只有 html 格式原样直出；其它 writer 的 raw 在 HTML 输出里一律丢弃
      // （与 docutils 一致：raw 只对"匹配当前 writer"的格式生效）。
      if format == "html" {
        self.w(text)
        self.w("\n")
      }
    ContentsPlaceholder(_, _, _, _, _) | SectnumPlaceholder(_, _, _) => ()
    BlockGroup(kids) => self.render_blocks(kids)
    Docinfo(fields, simple) => self.render_docinfo(fields, simple)
    TargetNotesPlaceholder => ()
    ContentsNav(entries, title, auto, is_local, top, classes) =>
      self.render_contents_nav(entries, title, auto, is_local, top, classes)
  }
}
