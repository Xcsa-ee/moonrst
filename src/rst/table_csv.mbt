///|
fn parse_csv_table(p : Parser, arg : String, body : Array[SrcLine]) -> RstBlock {
  let (opts, content) = split_options(body)
  let caption = if trim_start(arg).is_empty() {
    None
  } else {
    Some(parse_inline(trim_start(arg), p.msgs))
  }
  let head_cells : Array[String] = match option_value(opts, "header") {
    Some(h) => split_csv(h)
    None => []
  }
  let head : Array[TableRow] = []
  if head_cells.length() > 0 {
    head.push({ cells: csv_cells(head_cells, p, true), })
  }
  let body_rows : Array[TableRow] = []
  for line in content {
    if line.is_blank() {
      continue
    }
    let cells = split_csv(line.text)
    body_rows.push({ cells: csv_cells(cells, p, false), })
  }
  RstBlock::Table({ caption, head, body: body_rows, })
}

///|
fn split_csv(text : String) -> Array[String] {
  let raw : Array[String] = []
  let mut cur = ""
  let mut inq = false
  let mut i = 0
  while i < text.length() {
    let ch = text[i:i + 1]
    if inq {
      if ch == "\"" {
        if i + 1 < text.length() && text[i + 1:i + 2] == "\"" {
          cur = cur + "\""
          i = i + 1
        } else {
          inq = false
        }
      } else {
        cur = cur + ch.to_owned()
      }
    } else if ch == "\"" {
      inq = true
    } else if ch == "," {
      raw.push(cur)
      cur = ""
    } else {
      cur = cur + ch.to_owned()
    }
    i = i + 1
  }
  raw.push(cur)
  let out : Array[String] = []
  for s in raw {
    out.push(trim_start(s))
  }
  out
}

///|
fn csv_cells(
  cells : Array[String],
  p : Parser,
  is_head : Bool,
) -> Array[TableCell] {
  let out : Array[TableCell] = []
  for c in cells {
    let blocks = if c.is_empty() {
      []
    } else {
      parse_sequence(p.sub([{ indent: 0, text: c, }]), None)
    }
    out.push({ colspan: 1, rowspan: 1, is_head, body: blocks, })
  }
  out
}

///|
/// F3.3 list-table 指令
fn parse_list_table(
  p : Parser,
  arg : String,
  body : Array[SrcLine],
) -> RstBlock {
  let (opts, content) = split_options(body)
  let caption = if trim_start(arg).is_empty() {
    None
  } else {
    Some(parse_inline(trim_start(arg), p.msgs))
  }
  let header_rows = int_option(opts, "header-rows", 0)
  let blocks = parse_sequence(p.sub(content), None)
  let head : Array[TableRow] = []
  let body_rows : Array[TableRow] = []
  let mut row_index = 0
  for b in blocks {
    match b {
      BulletList(items, _) =>
        for item in items {
          let cells : Array[TableCell] = []
          for child in item {
            match child {
              BulletList(cell_items, _) =>
                for ci in cell_items {
                  cells.push({
                    colspan: 1,
                    rowspan: 1,
                    is_head: row_index < header_rows,
                    body: ci,
                  })
                }
              Paragraph(inlines, _) =>
                cells.push({
                  colspan: 1,
                  rowspan: 1,
                  is_head: row_index < header_rows,
                  body: [RstBlock::Paragraph(inlines, None)],
                })
              _ => ()
            }
          }
          let row : TableRow = { cells, }
          if row_index < header_rows {
            head.push(row)
          } else {
            body_rows.push(row)
          }
          row_index = row_index + 1
        }
      _ => ()
    }
  }
  RstBlock::Table({ caption, head, body: body_rows, })
}
