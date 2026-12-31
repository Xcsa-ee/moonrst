///|
/// 网格表单元格中间态（含列区间与跨行计数）
priv struct GCell {
  start : Int32
  stop : Int32
  lines : Array[String]
  mut rowspan : Int32
}

///|
/// 表格解析结果：结构不完整时 error 非空，调用方据此产出 system_message，
/// 而不是把畸形表格静默渲染成一张看似正常的表。
priv struct TableResult {
  node : TableNode
  error : String?
}

///|
/// F2.15 网格表：按 `+` 交点解析行列跨度。
fn parse_grid_table(p : Parser) -> TableResult {
  let raw : Array[String] = []
  while p.pos < p.n {
    let l = p.lines[p.pos]
    if l.is_blank() {
      break
    }
    let t = l.text
    if t.has_prefix("+") || t.has_prefix("|") {
      raw.push(t)
      p.pos = p.pos + 1
    } else {
      break
    }
  }
  if raw.length() < 2 {
    return {
      node: {
        caption: None,
        head: [],
        body: [],
        widths: [],
        align: None,
        width: None,
      },
      error: None,
    }
  }
  // 结构校验放在建表之前：缺底边框、右边框错位、分隔线交点缺失都报诊断。
  match grid_table_error(raw) {
    Some(msg) =>
      return {
        node: {
          caption: None,
          head: [],
          body: [],
          widths: [],
          align: None,
          width: None,
        },
        error: Some(msg),
      }
    None => ()
  }
  let cols = plus_positions(raw[0])
  // 行与分隔线
  let row_lines : Array[Array[String]] = []
  let seps : Array[String] = []
  let mut cur : Array[String] = []
  for line in raw {
    if is_grid_separator(line) {
      if cur.length() > 0 {
        row_lines.push(cur)
        cur = []
      }
      seps.push(line)
    } else {
      cur.push(line)
    }
  }
  if cur.length() > 0 {
    row_lines.push(cur)
  }
  // 生成行（含跨列/跨行）
  let rows : Array[Array[GCell]] = []
  let mut r = 0
  for lines in row_lines {
    rows.push(build_grid_row(lines, cols))
    r = r + 1
  }
  // 跨行合并：下方分隔线在该列区间内无 '-' 即纵向合并
  let mut i = 0
  while i < rows.length() - 1 && i + 1 < seps.length() {
    let sep = seps[i + 1]
    let merged : Array[GCell] = []
    for cell in rows[i] {
      if separator_has_dash(sep, cell.start, cell.stop) {
        merged.push(cell)
      } else {
        // 与下一行同区间单元格合并
        let next = rows[i + 1]
        let mut k = 0
        let mut hit = -1
        for c in next {
          if c.start >= cell.start && c.start < cell.stop {
            hit = k
          }
          k = k + 1
        }
        if hit >= 0 {
          let child = next[hit]
          cell.rowspan = cell.rowspan + child.rowspan
          for ln in child.lines {
            cell.lines.push(ln)
          }
          let rest : Array[GCell] = []
          let mut j = 0
          for c in next {
            if j != hit {
              rest.push(c)
            }
            j = j + 1
          }
          rows[i + 1] = rest
          merged.push(cell)
        } else {
          merged.push(cell)
        }
      }
    }
    rows[i] = merged
    i = i + 1
  }
  // 表头判定：出现含 '=' 的分隔线
  let mut head_count = 0
  let mut s = 0
  while s < seps.length() {
    if seps[s].contains_char('=') && s > 0 {
      head_count = s
      break
    }
    s = s + 1
  }
  let head : Array[TableRow] = []
  let body : Array[TableRow] = []
  let mut idx = 0
  for row in rows {
    let tr = { cells: cells_of(row, cols, p, idx < head_count), }
    if idx < head_count {
      head.push(tr)
    } else {
      body.push(tr)
    }
    idx = idx + 1
  }
  {
    node: { caption: None, head, body, widths: [], align: None, width: None, },
    error: None,
  }
}

///|
/// 网格表结构校验，文案对齐 docutils 0.23.1 的错误信息：
/// - 底边框缺失：`Bottom border missing or corrupt.`
/// - 右边框/交点错位：`Right border not aligned or missing.`
fn grid_table_error(raw : Array[String]) -> String? {
  let top = raw[0]
  let cols = plus_positions(top)
  if cols.length() < 2 {
    return Some("Malformed table. Right border not aligned or missing.")
  }
  // 底边框缺失优先判定（docutils 对 `+---+---+` + 短内容行也报 Bottom border）
  if !raw[raw.length() - 1].has_prefix("+") {
    return Some("Malformed table. Bottom border missing or corrupt.")
  }
  // 所有行必须与顶边框等宽（尾随空白已由 L1 剥离）
  for line in raw {
    if line.length() != top.length() {
      return Some("Malformed table. Right border not aligned or missing.")
    }
  }
  // 分隔线（含跨行单元格的局部边框）：列边界只能是 '+' 或 '|'（跨列单元格内部可为空格）；
  // 内容行两侧必须是 '|'。
  for line in raw {
    if is_grid_separator(line) {
      for pos in cols {
        let c = char_at(line, pos)
        if c != 43 && c != 124 && c != 32 {
          return Some("Malformed table. Right border not aligned or missing.")
        }
      }
    } else if char_at(line, cols[0]) != 124 ||
      char_at(line, cols[cols.length() - 1]) != 124 {
      return Some("Malformed table. Right border not aligned or missing.")
    }
  }
  None
}

///|
/// 网格表分隔线判定：只由边框字符/空格组成，且同时含水平线字符与交叉点。
/// 跨行单元格的局部边框形如 `|      +------+------+`，也属于分隔线。
fn is_grid_separator(line : String) -> Bool {
  let mut has_rule = false
  let mut has_plus = false
  let mut i = 0
  while i < line.length() {
    let c = line.at(i).to_int()
    if c == 45 || c == 61 {
      has_rule = true
    } else if c == 43 {
      has_plus = true
    } else if c != 124 && c != 32 {
      return false
    }
    i = i + 1
  }
  has_rule && has_plus
}

///|
fn plus_positions(line : String) -> Array[Int32] {
  let out : Array[Int32] = []
  let mut i = 0
  while i < line.length() {
    if line.at(i).to_int() == 43 {
      out.push(i)
    }
    i = i + 1
  }
  out
}

///|
fn separator_has_dash(sep : String, start : Int32, stop : Int32) -> Bool {
  let mut i = start
  let mut dash = false
  while i < stop && i < sep.length() {
    let c = sep.at(i).to_int()
    // '-' 为普通分隔线，'=' 为表头分隔线，两者都表示该列在两行间断开
    if c == 45 || c == 61 {
      dash = true
    }
    i = i + 1
  }
  dash
}

///|
/// 单行内容组 → 单元格（按首行 `|` 位置判定跨列）
fn build_grid_row(lines : Array[String], cols : Array[Int32]) -> Array[GCell] {
  let bounds : Array[Int32] = []
  let first = lines[0]
  bounds.push(cols[0])
  let mut k = 1
  while k < cols.length() - 1 {
    if char_at(first, cols[k]) == 124 {
      bounds.push(cols[k])
    }
    k = k + 1
  }
  bounds.push(cols[cols.length() - 1])
  let out : Array[GCell] = []
  let mut j = 0
  while j + 1 < bounds.length() {
    let start = bounds[j]
    let stop = bounds[j + 1]
    let cell_lines : Array[String] = []
    for ln in lines {
      let piece = sub(ln, start + 1, stop)
      cell_lines.push(trim_end(piece))
    }
    out.push({ start, stop, lines: cell_lines, rowspan: 1, })
    j = j + 1
  }
  out
}

///|
fn char_at(line : String, i : Int32) -> Int32 {
  if i < 0 || i >= line.length() {
    -1
  } else {
    line.at(i).to_int()
  }
}

///|
fn cells_of(
  row : Array[GCell],
  cols : Array[Int32],
  p : Parser,
  is_head : Bool,
) -> Array[TableCell] {
  let out : Array[TableCell] = []
  for cell in row {
    let text = trim_block(cell.lines)
    let blocks = parse_sequence(p.sub([{ indent: 0, text, }]), None)
    let mut span = 0
    let mut k = 0
    while k + 1 < cols.length() {
      if cols[k] >= cell.start && cols[k] < cell.stop {
        span = span + 1
      }
      k = k + 1
    }
    out.push({
      colspan: if span > 0 {
        span
      } else {
        1
      },
      rowspan: cell.rowspan,
      is_head,
      is_stub: false,
      body: if text.is_empty() {
        []
      } else {
        blocks
      },
    })
  }
  out
}

///|
fn trim_block(lines : Array[String]) -> String {
  let texts : Array[String] = []
  for l in lines {
    texts.push(trim_end(l))
  }
  let mut begin = 0
  while begin < texts.length() && texts[begin].is_empty() {
    begin = begin + 1
  }
  let mut stop = texts.length()
  while stop > begin && texts[stop - 1].is_empty() {
    stop = stop - 1
  }
  let out : Array[String] = []
  let mut i = begin
  while i < stop {
    out.push(trim_start(texts[i]))
    i = i + 1
  }
  join_lines(out)
}

///|
/// F2.16 简单表：多空格列间隙对齐，`=` 边框分隔表头。
fn parse_simple_table(p : Parser) -> TableResult {
  let top = p.lines[p.pos].text
  let runs = simple_table_borders(top)
  p.pos = p.pos + 1
  // 每行一条记录；行尾紧接 `=` 边框的记为 closed
  let lines : Array[String] = []
  let closed : Array[Bool] = []
  while p.pos < p.n {
    let l = p.lines[p.pos]
    if l.is_blank() {
      break
    }
    let t = l.text
    if is_eq_border(t) {
      if lines.length() > 0 {
        closed[lines.length() - 1] = true
      }
      p.pos = p.pos + 1
      match p.line_at(p.pos) {
        None => break
        Some(n) => if n.is_blank() { break }
      }
      continue
    }
    lines.push(t)
    closed.push(false)
    p.pos = p.pos + 1
  }
  let bounds : Array[Int32] = []
  for (start, _) in runs {
    bounds.push(start)
  }
  // 结构校验：最后一条数据行后面必须有 `=` 边框，否则 docutils 报畸形表。
  if lines.length() > 0 && !closed[closed.length() - 1] {
    return {
      node: {
        caption: None,
        head: [],
        body: [],
        widths: [],
        align: None,
        width: None,
      },
      error: Some("Malformed table. No bottom table border found."),
    }
  }
  let rows = split_simple_rows(lines, bounds)
  let header = rows.length() >= 2 && closed[0]
  let head : Array[TableRow] = []
  let body : Array[TableRow] = []
  let mut gi = 0
  for r in rows {
    let cells : Array[TableCell] = []
    for cell_lines in r {
      let text = trim_block(cell_lines)
      let blocks = if text.is_empty() {
        []
      } else {
        parse_sequence(p.sub([{ indent: 0, text, }]), None)
      }
      cells.push({
        colspan: 1,
        rowspan: 1,
        is_head: header && gi == 0,
        is_stub: false,
        body: blocks,
      })
    }
    let row : TableRow = { cells, }
    if header && gi == 0 {
      head.push(row)
    } else {
      body.push(row)
    }
    gi = gi + 1
  }
  {
    node: { caption: None, head, body, widths: [], align: None, width: None, },
    error: None,
  }
}

///|
/// 表格节点包装：结构错误时产出 system_message + 原始文本，绝不产出表格。
fn table_block(
  p : Parser,
  res : TableResult,
  source : Array[String],
) -> RstBlock {
  match res.error {
    Some(msg) => {
      p.msgs.push(msg)
      RstBlock::Compound([
        RstBlock::SystemMessage(msg),
        RstBlock::LiteralBlock(join_lines(source), ["literal-block"]),
      ])
    }
    None => RstBlock::Table(res.node)
  }
}

///|
/// 从解析器行缓冲取 [start, stop) 的原始文本（保留缩进），用于错误回显。
fn source_lines(
  lines : Array[SrcLine],
  start : Int32,
  stop : Int32,
) -> Array[String] {
  let out : Array[String] = []
  let mut i = start
  while i < stop && i < lines.length() {
    let l = lines[i]
    if l.is_blank() {
      out.push("")
    } else {
      out.push(" ".repeat(l.indent) + l.text)
    }
    i = i + 1
  }
  out
}

///|
/// 简单表行切分：首列非空即新行，否则视为上一行的续行（F2.16）。
fn split_simple_rows(
  lines : Array[String],
  bounds : Array[Int32],
) -> Array[Array[Array[String]]] {
  let rows : Array[Array[Array[String]]] = []
  let mut row : Array[Array[String]] = []
  for ln in lines {
    let first_stop = if bounds.length() > 1 { bounds[1] } else { 100000 }
    let first = if bounds.length() > 0 {
      sub(ln, bounds[0], first_stop)
    } else {
      ln
    }
    let cont = row.length() > 0 && trim_start(first).is_empty()
    if !cont {
      row = []
      for _ in 0..<bounds.length() {
        row.push([])
      }
      rows.push(row)
    }
    let mut c = 0
    while c < bounds.length() {
      let start = bounds[c]
      let stop = if c + 1 < bounds.length() { bounds[c + 1] } else { 100000 }
      row[c].push(sub(ln, start, stop))
      c = c + 1
    }
  }
  rows
}

///|
fn is_eq_border(text : String) -> Bool {
  let runs = simple_table_borders(text)
  if runs.length() < 2 {
    return false
  }
  let mut ok = true
  let mut i = 0
  while i < text.length() {
    let c = text.at(i).to_int()
    if c != 61 && c != 32 {
      ok = false
    }
    i = i + 1
  }
  ok
}

///|
/// F3.3 csv-table 指令
