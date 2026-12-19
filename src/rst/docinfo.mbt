///|
/// B8：识别文档首个非 PreBibliographic 块位置的字段列表，提升为 docinfo。
fn promote_docinfo(blocks : Array[RstBlock]) -> Array[RstBlock] {
  let mut idx = -1
  let mut i = 0
  while i < blocks.length() {
    let skip = match blocks[i] {
      Comment | Target(_, _) | SystemMessage(_) | SectnumPlaceholder(_, _, _) =>
        true
      _ => false
    }
    if !skip {
      idx = i
      break
    }
    i = i + 1
  }
  if idx < 0 {
    return blocks
  }
  match blocks[idx] {
    FieldList(fields, simple) => {
      let out = blocks.copy()
      out[idx] = Docinfo(fields, simple)
      out
    }
    _ => blocks
  }
}

///|
fn normalized_field_name(name : String) -> String {
  let buf = StringBuilder()
  let mut last_space = false
  for c in name.to_lower() {
    let code = c.to_int()
    if code == 32 || code == 9 || code == 10 || code == 13 {
      if !last_space && buf.to_string().length() > 0 {
        buf.write_string(" ")
        last_space = true
      }
    } else {
      buf.write_string(c.to_string())
      last_space = false
    }
  }
  trim_end(buf.to_string())
}

///|
fn is_biblio_name(norm : String) -> Bool {
  match norm {
    "author"
    | "authors"
    | "organization"
    | "address"
    | "contact"
    | "version"
    | "revision"
    | "status"
    | "date"
    | "copyright"
    | "dedication"
    | "abstract" => true
    _ => false
  }
}

///|
/// docutils 文本型书目字段：直接输出行内内容，不包 `<p>`。
fn biblio_inline_field(norm : String) -> Bool {
  match norm {
    "organization" | "version" | "revision" | "status" | "date" | "copyright" =>
      true
    _ => false
  }
}

///|
/// 字段名 → 样式 class（canonical 用规范名，其它用 make_id 归一化名）。
fn docinfo_class(norm : String) -> String {
  let id = make_id(norm)
  if id.is_empty() {
    "field"
  } else {
    id
  }
}

///|
/// 文档信息标题：canonical 字段显示规范 label，其它保留字段名原文。
fn docinfo_label(field : Field, norm : String) -> String {
  match norm {
    "author" => "Author"
    "authors" => "Authors"
    "organization" => "Organization"
    "address" => "Address"
    "contact" => "Contact"
    "version" => "Version"
    "revision" => "Revision"
    "status" => "Status"
    "date" => "Date"
    "copyright" => "Copyright"
    "dedication" => "Dedication"
    "abstract" => "Abstract"
    _ => inline_text(field.name)
  }
}

///|
fn HtmlWriter::render_docinfo(
  self : HtmlWriter,
  fields : Array[Field],
  simple : Bool,
) -> Unit {
  let cls = if simple { "docinfo simple" } else { "docinfo" }
  self.w("<dl class=\"" + cls + "\">\n")
  for field in fields {
    let raw_name = inline_text(field.name)
    let norm = normalized_field_name(raw_name)
    let biblio = is_biblio_name(norm)
    let cls_name = if biblio { norm } else { docinfo_class(norm) }
    let label = docinfo_label(field, norm)
    self.w("<dt class=\"" + esc_attr(cls_name) + "\">")
    self.w(esc(label))
    self.w("<span class=\"colon\">:</span></dt>\n")
    self.w("<dd class=\"" + esc_attr(cls_name) + "\">")
    if biblio && biblio_inline_field(norm) {
      match field.body {
        [Paragraph(inlines, _)] => self.render_inlines(inlines)
        _ => self.render_blocks(field.body)
      }
    } else if biblio && norm == "author" {
      match field.body {
        [Paragraph(inlines, _)] => {
          self.w("<p>")
          self.render_inlines(inlines)
          self.w("</p>")
        }
        _ => self.render_blocks(field.body)
      }
    } else if biblio && norm == "authors" {
      match field.body {
        [Paragraph(inlines, _)] => {
          let text = inline_text(inlines)
          let names : Array[String] = []
          for part in text.split(";") {
            let p = trim_start(part.to_owned())
            if p.is_empty() {
              continue
            }
            for subpart in p.split(",") {
              let q = trim_start(subpart.to_owned())
              if !q.is_empty() {
                names.push(q)
              }
            }
          }
          for nm in names {
            self.w("<p>")
            self.w(esc(nm))
            self.w("</p>\n")
          }
        }
        _ => self.render_blocks(field.body)
      }
    } else {
      self.render_blocks(field.body)
    }
    self.w("</dd>\n")
  }
  self.w("</dl>\n")
}
