///|
/// 表格实际列数（取各行单元格数的最大值）。
fn table_columns(node : TableNode) -> Int32 {
  let mut cols = 0
  for row in node.head {
    if row.cells.length() > cols {
      cols = row.cells.length()
    }
  }
  for row in node.body {
    if row.cells.length() > cols {
      cols = row.cells.length()
    }
  }
  cols
}

///|
/// 缺陷2：`:widths:` 与真实列数一致时才输出 colgroup
/// （docutils 在个数不一致时报错，且不输出列宽）。
fn HtmlWriter::render_colgroup(self : HtmlWriter, node : TableNode) -> Unit {
  if node.widths.length() > 0 && node.widths.length() == table_columns(node) {
    self.w("<colgroup>\n")
    for w in node.widths {
      self.w("<col style=\"width: " + esc_attr(w) + "\" />\n")
    }
    self.w("</colgroup>\n")
  }
}
