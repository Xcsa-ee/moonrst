///|
fn HtmlWriter::render_table_ext(
  self : HtmlWriter,
  node : TableNode,
  extra_classes : Array[String],
) -> Unit {
  // P1：`:align:` → class="align-…"；`:width:` → style="width: …;"
  let classes : Array[String] = []
  match node.align {
    Some(a) => classes.push("align-" + a)
    None => ()
  }
  for c in extra_classes {
    classes.push(c)
  }
  self.w("<table")
  if classes.length() > 0 {
    self.w(" class=\"" + esc_attr(join_classes(classes)) + "\"")
  }
  match node.width {
    Some(v) => self.w(" style=\"width: " + esc_attr(v) + ";\"")
    None => ()
  }
  self.w(">\n")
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
    let tag = if in_head || cell.is_head || cell.is_stub { "th" } else { "td" }
    self.w("<" + tag)
    if in_head {
      self.w(
        if cell.is_stub {
          " class=\"head stub\""
        } else {
          " class=\"head\""
        },
      )
    } else if cell.is_stub {
      self.w(" class=\"stub\"")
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
