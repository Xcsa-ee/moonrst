///|
fn parse_csv_table(p : Parser, arg : String, body : Array[SrcLine]) -> RstBlock {
  let (opts, content) = split_options(body)
  let caption = if trim_start(arg).is_empty() {
    None
  } else {
    Some(parse_inline(trim_start(arg), p.msgs))
  }
  // 缺陷1：`:delim:`/`:quote:`/`:escape:` 决定切分方式，缺省是逗号 + 双引号
  let dialect = CsvDialect::from_options(opts)
  // 非法选项值不能退回默认值继续产出表格（docutils 同样不产出表格）：
  // 生成 system_message + 原始指令文本，由渲染层输出诊断。
  let errors = dialect.validate()
  if errors.length() > 0 {
    let msg = "Error in \"csv-table\" directive:\n" + errors.join("\n")
    p.msgs.push(msg)
    return directive_error_block("csv-table", arg, body, msg)
  }
  let head_cells : Array[String] = match option_value(opts, "header") {
    Some(h) => dialect.split(h)
    None => []
  }
  let rows : Array[Array[String]] = []
  for line in content {
    if line.is_blank() {
      continue
    }
    rows.push(dialect.split(line.text))
  }
  // P1：`:header-rows:` 把正文前 N 行升级为表头
  let want_head = int_option(opts, "header-rows", 0)
  let head_rows = if want_head > rows.length() {
    p.msgs.push(
      want_head.to_string() +
      " header row(s) specified but only " +
      rows.length().to_string() +
      " row(s) of data supplied (\"csv-table\" directive).",
    )
    rows.length()
  } else if want_head < 0 {
    0
  } else {
    want_head
  }
  let head : Array[TableRow] = []
  if head_cells.length() > 0 {
    head.push({ cells: csv_cells(head_cells, p, true), })
  }
  let body_rows : Array[TableRow] = []
  let mut i = 0
  for r in rows {
    let row : TableRow = { cells: csv_cells(r, p, i < head_rows), }
    if i < head_rows {
      head.push(row)
    } else {
      body_rows.push(row)
    }
    i = i + 1
  }
  // P1：`:stub-columns:` 把每行前 N 个单元格标成行首（<th class="stub">）
  let cols = max_columns([head, body_rows])
  let stub = stub_columns(opts, cols, "csv-table", p)
  let block = RstBlock::Table({
    caption,
    head: mark_stub_rows(head, stub),
    body: mark_stub_rows(body_rows, stub),
    widths: col_widths(opts),
    align: table_align(opts),
    width: table_width(opts),
  })
  maybe_class(block, opts)
}

///|
/// P1：一组表格行的最大列数。
fn max_columns(groups : Array[Array[TableRow]]) -> Int32 {
  let mut cols = 0
  for rows in groups {
    for row in rows {
      if row.cells.length() > cols {
        cols = row.cells.length()
      }
    }
  }
  cols
}

///|
/// P1：给每行前 n 个单元格打 stub 标记（n 为 0 时原样返回）。
fn mark_stub_rows(rows : Array[TableRow], n : Int32) -> Array[TableRow] {
  if n <= 0 {
    return rows
  }
  let out : Array[TableRow] = []
  for row in rows {
    let cells : Array[TableCell] = []
    let mut i = 0
    for c in row.cells {
      cells.push({
        colspan: c.colspan,
        rowspan: c.rowspan,
        is_head: c.is_head,
        is_stub: i < n,
        body: c.body,
      })
      i = i + 1
    }
    out.push({ cells, })
  }
  out
}

///|
/// csv-table 的切分规则（对齐 docutils 的 DocutilsDialect）：
/// 给 `:escape:` 时关闭双写引号转义、改用转义字符；否则 `""` 表示一个引号。
priv struct CsvDialect {
  delim : String
  quote : String
  escape : String?
}

///|
fn CsvDialect::from_options(opts : Array[(String, String)]) -> CsvDialect {
  let delim = match option_value(opts, "delim") {
    Some(v) => delimiter_char(v)
    None => ","
  }
  let quote = match option_value(opts, "quote") {
    Some(v) => v
    None => "\""
  }
  { delim, quote, escape: option_value(opts, "escape"), }
}

///|
/// 三个选项都必须是单字符（docutils 同样拒绝多字符，且不产出表格）。
/// 返回全部错误文案，由调用方决定是否终止解析；不在此处退回默认值。
fn CsvDialect::validate(self : CsvDialect) -> Array[String] {
  let out : Array[String] = []
  if self.delim.length() != 1 {
    out.push(csv_option_error("delim", self.delim))
  }
  if self.quote.length() != 1 {
    out.push(csv_option_error("quote", self.quote))
  }
  match self.escape {
    Some(e) => if e.length() != 1 { out.push(csv_option_error("escape", e)) }
    None => ()
  }
  out
}

///|
/// docutils 同一文案的逐行形态：
/// invalid option value: (option: "delim"; value: 'ab')
/// 'ab' invalid; must be a single character or a Unicode code.
fn csv_option_error(name : String, value : String) -> String {
  "invalid option value: (option: \"" +
  name +
  "\"; value: '" +
  value +
  "')\n'" +
  value +
  "' invalid; must be a single character or a Unicode code."
}

///|
/// 指令级错误：诊断节点 + 原始指令文本（docutils 错误路径同样回显原文、不产出元素）。
fn directive_error_block(
  name : String,
  arg : String,
  body : Array[SrcLine],
  msg : String,
) -> RstBlock {
  let texts : Array[String] = []
  let head = if trim_start(arg).is_empty() {
    ".. " + name + "::"
  } else {
    ".. " + name + ":: " + trim_start(arg)
  }
  texts.push(head)
  for l in body {
    if l.is_blank() {
      texts.push("")
    } else {
      texts.push(" ".repeat(l.indent) + l.text)
    }
  }
  RstBlock::Compound([
    RstBlock::SystemMessage(msg),
    RstBlock::LiteralBlock(join_lines(texts), ["literal-block"]),
  ])
}

///|
/// `:delim:` 支持 `tab` / `space` 之类的关键字（docutils 同名字段）。
fn delimiter_char(v : String) -> String {
  match v {
    "tab" => "\t"
    "space" => " "
    _ => v
  }
}

///|
fn CsvDialect::split(self : CsvDialect, text : String) -> Array[String] {
  let out : Array[String] = []
  let mut cur = ""
  let mut inq = false
  let mut started = false
  let mut i = 0
  while i < text.length() {
    let ch = text[i:i + 1]
    let at_escape = match self.escape {
      Some(e) => ch == e
      None => false
    }
    if at_escape && i + 1 < text.length() {
      // 转义字符原样带走下一个字符
      cur = cur + text[i + 1:i + 2].to_owned()
      started = true
      i = i + 2
    } else if inq {
      if ch == self.quote {
        if self.escape is None &&
          i + 1 < text.length() &&
          text[i + 1:i + 2] == self.quote {
          // 双写引号表示一个引号（docutils 的 doublequote）
          cur = cur + self.quote
          i = i + 2
        } else {
          inq = false
          i = i + 1
        }
      } else {
        cur = cur + ch.to_owned()
        i = i + 1
      }
    } else if ch == self.delim {
      out.push(cur)
      cur = ""
      started = false
      i = i + 1
    } else if ch == self.quote && !started {
      inq = true
      started = true
      i = i + 1
    } else if ch == " " && !started {
      // skipinitialspace：分隔符后的空白忽略，引号内的空白保留
      i = i + 1
    } else {
      cur = cur + ch.to_owned()
      started = true
      i = i + 1
    }
  }
  out.push(cur)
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
    out.push({ colspan: 1, rowspan: 1, is_head, is_stub: false, body: blocks, })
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
                    is_stub: false,
                    body: ci,
                  })
                }
              Paragraph(inlines, _) =>
                cells.push({
                  colspan: 1,
                  rowspan: 1,
                  is_head: row_index < header_rows,
                  is_stub: false,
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
  // P1：`:stub-columns:`（list-table 与 csv-table 同规则）
  let cols = max_columns([head, body_rows])
  let stub = stub_columns(opts, cols, "list-table", p)
  let block = RstBlock::Table({
    caption,
    head: mark_stub_rows(head, stub),
    body: mark_stub_rows(body_rows, stub),
    widths: col_widths(opts),
    align: table_align(opts),
    width: table_width(opts),
  })
  maybe_class(block, opts)
}
