///|
/// 文档级收集项：超链接目标、替换定义、脚注定义。
pub struct TargetDef {
  name : String
  id : String
  uri : String?
}

///|
pub enum SubstValue {
  SubText(String)
  SubImage(ImageData)
}

///|
pub struct SubstDef {
  name : String
  value : SubstValue
}

///|
pub struct FootDef {
  label : String
  kind : FootKind
  name : String
  id : String
  body : Array[RstBlock]
}

///|
/// 标题样式：上/下装饰字符（无上装饰线时 over 为空串）。
pub struct SectionStyle {
  over : String
  under : String
}

///|
/// F5.4 目录指令参数
pub struct ContentsSpec {
  depth : Int32
  local_only : Bool
  title : String
}

///|
/// F5.5 节编号指令参数
pub struct SectnumSpec {
  prefix : String
  suffix : String
  depth : Int32
}

///|
/// 解析状态机（L2）：docutils 的 Body/Explicit/Text 三态在实现上体现为
/// 块分派（Body/Explicit）与段落行收集（Text）。
struct Parser {
  lines : Array[SrcLine]
  n : Int32
  mut pos : Int32
  msgs : Array[String]
  targets : Array[TargetDef]
  anon_uris : Array[String]
  substs : Array[SubstDef]
  foots : Array[FootDef]
  used_ids : Array[String]
  styles : Array[SectionStyle]
  contents : Array[ContentsSpec]
  sectnum : Array[SectnumSpec]
  // 共享可写标记：子解析器与父解析器共用一个数组，写入才能被 api 读到
  target_notes : Array[Bool]
}

///|
fn Parser::new(lines : Array[SrcLine]) -> Parser {
  {
    lines,
    n: lines.length(),
    pos: 0,
    msgs: [],
    targets: [],
    anon_uris: [],
    substs: [],
    foots: [],
    used_ids: [],
    styles: [],
    contents: [],
    target_notes: [],
    sectnum: [],
  }
}

///|
/// 子解析器：共享收集状态（数组为引用类型），行内容独立。
fn Parser::sub(self : Parser, lines : Array[SrcLine]) -> Parser {
  {
    lines,
    n: lines.length(),
    pos: 0,
    msgs: self.msgs,
    targets: self.targets,
    anon_uris: self.anon_uris,
    substs: self.substs,
    foots: self.foots,
    used_ids: self.used_ids,
    styles: self.styles,
    contents: self.contents,
    // 子解析器必须继承 target_notes 标记：指令常出现在嵌套块里
    target_notes: self.target_notes,
    sectnum: self.sectnum,
  }
}

///|
fn Parser::skip_blanks(self : Parser) -> Unit {
  while self.pos < self.n && self.lines[self.pos].is_blank() {
    self.pos = self.pos + 1
  }
}

///|
fn Parser::peek(self : Parser) -> SrcLine? {
  if self.pos < self.n {
    Some(self.lines[self.pos])
  } else {
    None
  }
}

///|
fn Parser::line_at(self : Parser, i : Int32) -> SrcLine? {
  if i >= 0 && i < self.n {
    Some(self.lines[i])
  } else {
    None
  }
}

///|
/// 块序列解析；stop 为节层级，遇到同级或更高级标题即返回。
fn parse_sequence(p : Parser, stop : Int32?) -> Array[RstBlock] {
  let out : Array[RstBlock] = []
  while true {
    p.skip_blanks()
    if p.pos >= p.n {
      break
    }
    if p.lines[p.pos].indent == 0 {
      match stop {
        Some(level) =>
          match peek_section_level(p) {
            Some(l) => if l <= level { break }
            None => ()
          }
        None => ()
      }
    }
    let ln = p.lines[p.pos]
    if ln.indent > 0 {
      // F2.9 块引用：相对上级再缩进的整段
      let chunk = take_indented_run(p, ln.indent)
      let subp = p.sub(dedent_lines(chunk, ln.indent))
      out.push(BlockQuote(parse_sequence(subp, None), []))
      continue
    }
    parse_block_into(p, out)
  }
  out
}

///|
/// 收集 indent >= q 的连续行（含空行）。
fn take_indented_run(p : Parser, q : Int32) -> Array[SrcLine] {
  let out : Array[SrcLine] = []
  while p.pos < p.n {
    let l = p.lines[p.pos]
    if !l.is_blank() && l.indent < q {
      break
    }
    out.push(l)
    p.pos = p.pos + 1
  }
  out
}

///|
/// 单个块级元素的分派；段落/字面块可能产出多个节点。
fn parse_block_into(p : Parser, out : Array[RstBlock]) -> Unit {
  let text = p.lines[p.pos].text
  // F4.4 匿名目标：`__ uri`
  if text.has_prefix("__ ") {
    let uri = trim_start(sub_from(text, 2))
    if !uri.is_empty() {
      p.anon_uris.push(uri)
      p.pos = p.pos + 1
      return
    }
  }
  if is_explicit_start(text) {
    out.push(parse_explicit(p))
    return
  }
  if bullet_marker(text) is Some(_) {
    out.push(parse_bullet_list(p))
    return
  }
  if enum_marker(text) is Some(_) {
    out.push(parse_enum_list(p))
    return
  }
  if field_marker(text) is Some(_) {
    out.push(parse_field_list(p))
    return
  }
  if text.length() > 2 && option_marker(text) is Some(_) {
    out.push(parse_option_list(p))
    return
  }
  if is_line_block_line(text) {
    out.push(parse_line_block(p))
    return
  }
  if text.has_prefix(">>> ") || text == ">>>" {
    out.push(parse_doctest(p))
    return
  }
  if is_grid_table_start(text) {
    out.push(RstBlock::Table(parse_grid_table(p)))
    return
  }
  if is_simple_table_start(p) {
    out.push(RstBlock::Table(parse_simple_table(p)))
    return
  }
  if try_section(p) is Some(node) {
    out.push(node)
    return
  }
  if is_transition_line(text) {
    p.pos = p.pos + 1
    out.push(Transition)
    return
  }
  parse_paragraph_into(p, out)
}

///|
/// 段首是否为新块起始（供段落收集时判断终止）。
fn starts_new_block(p : Parser, i : Int32) -> Bool {
  match p.line_at(i) {
    None => false
    Some(l) => {
      if l.indent > 0 {
        return false
      }
      let t = l.text
      if is_explicit_start(t) ||
        bullet_marker(t) is Some(_) ||
        enum_marker(t) is Some(_) ||
        field_marker(t) is Some(_) ||
        is_line_block_line(t) ||
        t.has_prefix(">>> ") ||
        is_grid_table_start(t) {
        return true
      }
      if is_transition_line(t) {
        return true
      }
      is_simple_table_start_at(p, i)
    }
  }
}

///|
/// F2.3 段落 / F2.6 定义列表 / F2.11 字面块三者共用入口。
fn parse_paragraph_into(p : Parser, out : Array[RstBlock]) -> Unit {
  let texts : Array[String] = []
  let mut i = p.pos
  while i < p.n {
    let l = p.lines[i]
    if l.is_blank() || l.indent > 0 {
      break
    }
    if texts.length() > 0 {
      if starts_new_block(p, i) {
        break
      }
      match p.line_at(i + 1) {
        Some(next) => if underline_matches(next.text, l.text.length()) { break }
        None => ()
      }
    }
    texts.push(l.text)
    i = i + 1
  }
  if texts.length() == 0 {
    p.pos = p.pos + 1
    out.push(RstBlock::Paragraph([], None))
    return
  }
  p.pos = i
  let raw = join_lines(texts)
  // F2.6：单行术语 + 紧随缩进块
  if texts.length() == 1 {
    match p.line_at(p.pos) {
      Some(next) =>
        if !next.is_blank() && next.indent > 0 {
          out.push(parse_def_list(p, raw))
          return
        }
      None => ()
    }
  }
  // F2.11：段末 "::"
  if raw.has_suffix("::") {
    if raw == "::" {
      if literal_block_after(p) is Some(b) {
        out.push(b)
      }
      return
    }
    let body = if raw.has_suffix(" ::") {
      trim_end(sub(raw, 0, raw.length() - 3))
    } else if raw.has_suffix("\n::") {
      trim_end(sub(raw, 0, raw.length() - 3)) + ":"
    } else {
      sub(raw, 0, raw.length() - 1)
    }
    if !body.is_empty() {
      out.push(RstBlock::Paragraph(parse_inline(body, p.msgs), None))
    }
    if literal_block_after(p) is Some(b) {
      out.push(b)
    }
    return
  }
  out.push(RstBlock::Paragraph(parse_inline(raw, p.msgs), None))
}

///|
/// 空行 + 缩进块 → literal_block。
fn literal_block_after(p : Parser) -> RstBlock? {
  let save = p.pos
  p.skip_blanks()
  match p.peek() {
    None => {
      p.pos = save
      None
    }
    Some(l) =>
      if l.indent > 0 {
        let chunk = take_indented_run(p, l.indent)
        Some(RstBlock::LiteralBlock(literal_text(chunk, l.indent), []))
      } else {
        p.pos = save
        None
      }
  }
}

///|
/// 字面块文本：保留相对缩进。
fn literal_text(chunk : Array[SrcLine], q : Int32) -> String {
  let texts : Array[String] = []
  for l in chunk {
    if l.is_blank() {
      texts.push("")
    } else {
      let pad = if l.indent > q { l.indent - q } else { 0 }
      texts.push(" ".repeat(pad) + l.text)
    }
  }
  while texts.length() > 0 && texts[texts.length() - 1].is_empty() {
    let _ = texts.pop()
  }
  join_lines(texts)
}

///|
fn join_lines(texts : Array[String]) -> String {
  let buf = StringBuilder()
  let mut first = true
  for t in texts {
    if !first {
      buf.write_string("\n")
    }
    buf.write_string(t)
    first = false
  }
  buf.to_string()
}

///|
/// F2.6 定义列表：术语行 + 缩进块，可连续多项。
