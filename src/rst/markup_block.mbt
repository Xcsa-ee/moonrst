///|
pub fn is_line_block_line(text : String) -> Bool {
  text == "|" || text.has_prefix("| ")
}

///|
/// F2.15 网格表首行：+---+ 形式。
pub fn is_grid_table_start(text : String) -> Bool {
  if text.length() < 4 || text.at(0).to_int() != 43 {
    return false
  }
  if text.at(text.length() - 1).to_int() != 43 {
    return false
  }
  let mut has_dash = false
  let mut i = 0
  while i < text.length() {
    let c = text.at(i).to_int()
    if c == 45 || c == 61 {
      has_dash = true
    } else if c != 43 {
      return false
    }
    i = i + 1
  }
  has_dash
}

///|
/// F2.16 简单表首行：多列 "==== ====" 形式（至少两列，避免与标题混淆）。
pub fn is_simple_table_start(p : Parser) -> Bool {
  is_simple_table_start_at(p, p.pos)
}

///|
pub fn is_simple_table_start_at(p : Parser, i : Int32) -> Bool {
  match p.line_at(i) {
    None => false
    Some(l) => {
      if l.indent != 0 {
        return false
      }
      let borders = simple_table_borders(l.text)
      if borders.length() < 2 {
        return false
      }
      match p.line_at(i + 1) {
        None => false
        Some(next) => !next.is_blank()
      }
    }
  }
}

///|
/// 简单表首行/分隔行的列边界：[start, end) 列表。
pub fn simple_table_borders(text : String) -> Array[(Int32, Int32)] {
  let out : Array[(Int32, Int32)] = []
  let mut i = 0
  while i < text.length() {
    if text.at(i).to_int() == 61 {
      let start = i
      while i < text.length() && text.at(i).to_int() == 61 {
        i = i + 1
      }
      out.push((start, i))
    } else {
      i = i + 1
    }
  }
  out
}

///|
/// F2.1 节标题：文本行 + 等长装饰线（可带等长上装饰线）。
pub fn try_section(p : Parser) -> RstBlock? {
  match section_head(p) {
    None => None
    Some((over, under, title_idx)) => {
      let title = p.lines[title_idx].text
      let style = { over, under, }
      let level = style_level(p, style)
      p.pos = title_idx + 2
      let inline = parse_inline(title, p.msgs)
      let id = unique_id(inline_text(inline), p.used_ids)
      // F5.2：节标题同时作为隐式内部目标
      p.targets.push({
        name: normalize_name(inline_text(inline)),
        id,
        uri: None,
      })
      let children = parse_sequence(p, Some(level))
      Some(Section(level, id, inline, children))
    }
  }
}

///|
/// 前瞻：此处是否为节标题，返回其层级（不修改状态）。
pub fn peek_section_level(p : Parser) -> Int32? {
  match section_head(p) {
    None => None
    Some((over, under, _)) => {
      let mut found = 0
      let mut i = 0
      for s in p.styles {
        if s.over == over && s.under == under {
          found = i + 1
        }
        i = i + 1
      }
      if found == 0 {
        Some(p.styles.length() + 1)
      } else {
        Some(found)
      }
    }
  }
}

///|
/// 识别标题结构，返回 (上装饰字符, 下装饰字符, 标题行下标)。
fn section_head(p : Parser) -> (String, String, Int32)? {
  match p.peek() {
    None => None
    Some(l) => {
      if l.indent != 0 || l.is_blank() {
        return None
      }
      match punct_run(l.text) {
        Some((over_char, over_len)) => {
          if over_len < 4 {
            return None
          }
          match p.line_at(p.pos + 1) {
            None => None
            Some(title) => {
              if title.is_blank() {
                return None
              }
              match p.line_at(p.pos + 2) {
                None => None
                Some(under) =>
                  match punct_run(under.text) {
                    Some((under_char, under_len)) =>
                      if under_char == over_char && under_len == over_len {
                        Some((over_char, under_char, p.pos + 1))
                      } else {
                        None
                      }
                    None => None
                  }
              }
            }
          }
        }
        None =>
          match p.line_at(p.pos + 1) {
            None => None
            Some(under) =>
              match punct_run(under.text) {
                None => None
                Some((under_char, len)) =>
                  if len >= l.text.length() {
                    Some(("", under_char, p.pos))
                  } else {
                    None
                  }
              }
          }
      }
    }
  }
}

///|
/// 样式注册：首次出现即新增层级，返回 1-based 层级。
fn style_level(p : Parser, style : SectionStyle) -> Int32 {
  let mut i = 0
  let mut inconsistent = false
  for s in p.styles {
    if s.over == style.over && s.under == style.under {
      return i + 1
    }
    // F2.2：同一装饰字符的上下样式与既有记录不一致
    if s.under == style.under && s.over != style.over {
      inconsistent = true
    }
    i = i + 1
  }
  if inconsistent {
    p.msgs.push("Title level inconsistent: \"" + style.under + "\".")
  }
  p.styles.push(style)
  p.styles.length()
}

///|
/// F2.10 行块：按 "|" 后的内容缩进构造嵌套结构。
pub fn parse_line_block(p : Parser) -> RstBlock {
  let entries : Array[(Int32, String)] = []
  while p.pos < p.n {
    let l = p.lines[p.pos]
    if l.indent != 0 || !is_line_block_line(l.text) {
      break
    }
    let raw = if l.text == "|" { "" } else { sub_from(l.text, 1) }
    let depth = count_indent(raw)
    entries.push((depth, trim_start(raw)))
    p.pos = p.pos + 1
  }
  RstBlock::LineBlock(build_line_items(entries, 0, entries.length(), 0, p))
}

///|
fn build_line_items(
  entries : Array[(Int32, String)],
  start : Int32,
  end : Int32,
  base : Int32,
  p : Parser,
) -> Array[LineItem] {
  let out : Array[LineItem] = []
  let mut i = start
  while i < end {
    let (depth, text) = entries[i]
    if depth < base {
      break
    }
    let mut j = i + 1
    while j < end && entries[j].0 > depth {
      j = j + 1
    }
    let children = if j > i + 1 {
      build_line_items(entries, i + 1, j, depth + 1, p)
    } else {
      []
    }
    out.push({ text: parse_inline(text, p.msgs), children, })
    i = j
  }
  out
}

///|
/// F2.13 doctest 块：连续 ">>> " 起始的块，保留原有换行。
pub fn parse_doctest(p : Parser) -> RstBlock {
  let texts : Array[String] = []
  while p.pos < p.n {
    let l = p.lines[p.pos]
    if l.is_blank() {
      break
    }
    texts.push(l.text)
    p.pos = p.pos + 1
  }
  RstBlock::Doctest(join_lines(texts))
}
