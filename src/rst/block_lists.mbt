///|
fn parse_def_list(p : Parser, first_term : String) -> RstBlock {
  let items : Array[DefItem] = []
  let mut term_text = first_term
  while true {
    let (term, classifier) = split_classifier(term_text)
    // p.pos 可能指向术语行（第 2 项起）：先跳过它，再取定义体缩进
    let mut q = 0
    if p.pos < p.n {
      q = p.lines[p.pos].indent
    }
    if q == 0 && p.pos < p.n {
      p.pos = p.pos + 1
      q = match p.peek() {
        Some(l) => l.indent
        None => 0
      }
    }
    if p.pos >= p.n || q == 0 {
      items.push({
        term: parse_inline(term, p.msgs),
        classifier: None,
        body: [],
      })
      break
    }
    let chunk = take_indented_run(p, q)
    let body = parse_sequence(p.sub(dedent_lines(chunk, q)), None)
    items.push({
      term: parse_inline(term, p.msgs),
      classifier: if classifier.is_empty() {
        None
      } else {
        Some(parse_inline(classifier, p.msgs))
      },
      body,
    })
    p.skip_blanks()
    match p.peek() {
      Some(l) => {
        if l.indent > 0 {
          break
        }
        match p.line_at(p.pos + 1) {
          Some(n) =>
            if !n.is_blank() && n.indent > 0 && !starts_new_block(p, p.pos) {
              term_text = l.text
              continue
            }
          None => ()
        }
        break
      }
      None => break
    }
  }
  RstBlock::DefList(items, def_list_simple(items))
}

///|
fn def_list_simple(items : Array[DefItem]) -> Bool {
  let mut simple = true
  for it in items {
    if it.body.length() != 1 {
      simple = false
    }
    for b in it.body {
      match b {
        Paragraph(_, _) => ()
        _ => simple = false
      }
    }
  }
  simple
}

///|
/// "term : classifier" 拆分
fn split_classifier(text : String) -> (String, String) {
  match text.find(" : ") {
    Some(pos) => (sub(text, 0, pos), sub(text, pos + 3, text.length()))
    None => (text, "")
  }
}

///|
/// F2.4 项目符号列表（同层须同符号）
fn parse_bullet_list(p : Parser) -> RstBlock {
  let items : Array[Array[RstBlock]] = []
  let mark = bullet_marker(p.lines[p.pos].text).unwrap().0
  while true {
    p.skip_blanks()
    match p.peek() {
      None => break
      Some(l) => {
        if l.indent > 0 {
          break
        }
        match bullet_marker(l.text) {
          Some(m) => {
            if m.0 != mark {
              break
            }
            let item_lines = collect_item(p, m.1)
            items.push(parse_sequence(p.sub(item_lines), None))
          }
          None => break
        }
      }
    }
  }
  RstBlock::BulletList(items, list_simple(items))
}

///|
/// 收集列表项内容行，并按内容列去缩进。
fn collect_item(p : Parser, content : String) -> Array[SrcLine] {
  let marker_width = p.lines[p.pos].text.length() - content.length()
  p.pos = p.pos + 1
  let out : Array[SrcLine] = []
  if !content.is_empty() {
    out.push({ indent: 0, text: content, })
  }
  while p.pos < p.n {
    let l = p.lines[p.pos]
    if l.is_blank() {
      out.push({ indent: 0, text: "", })
      p.pos = p.pos + 1
      continue
    }
    if l.indent <= 0 {
      break
    }
    let rel = if l.indent > marker_width { l.indent - marker_width } else { 0 }
    out.push({ indent: rel, text: l.text, })
    p.pos = p.pos + 1
  }
  out
}

///|
/// docutils SimpleListChecker 语义：列表项只能是「单段」或「单段 + simple 子列表」。
fn list_simple(items : Array[Array[RstBlock]]) -> Bool {
  let mut simple = true
  for item in items {
    if !item_is_simple(item) {
      simple = false
    }
  }
  simple
}

///|
fn item_is_simple(item : Array[RstBlock]) -> Bool {
  if item.length() == 0 {
    return false
  }
  let mut i = 0
  while i < item.length() {
    match item[i] {
      Paragraph(_, _) =>
        // 只允许一项段落，且其后最多一个 simple 子列表
        if i != 0 || item.length() > 2 {
          return false
        }
      BulletList(_, s) => if !s || i + 1 != item.length() { return false }
      EnumList(_, _, s) => if !s || i + 1 != item.length() { return false }
      _ => return false
    }
    i = i + 1
  }
  true
}

///|
/// F2.5 枚举列表（同层须同型）
fn parse_enum_list(p : Parser) -> RstBlock {
  let items : Array[Array[RstBlock]] = []
  let kind = enum_marker(p.lines[p.pos].text).unwrap().0
  while true {
    p.skip_blanks()
    match p.peek() {
      None => break
      Some(l) => {
        if l.indent > 0 {
          break
        }
        match enum_continue(l.text, kind) {
          Some(content) => {
            let item_lines = collect_item(p, content)
            items.push(parse_sequence(p.sub(item_lines), None))
          }
          None => break
        }
      }
    }
  }
  RstBlock::EnumList(items, kind, list_simple(items))
}

///|
/// F2.7 字段列表
fn parse_field_list(p : Parser) -> RstBlock {
  let fields : Array[Field] = []
  while true {
    p.skip_blanks()
    match p.peek() {
      None => break
      Some(l) => {
        if l.indent > 0 {
          break
        }
        match field_marker(l.text) {
          None => break
          Some((name, value)) => {
            let body = parse_field_body(p, name, value)
            fields.push({ name: parse_inline(name, p.msgs), body, })
          }
        }
      }
    }
  }
  RstBlock::FieldList(fields, field_list_simple(fields))
}

///|
fn parse_field_body(
  p : Parser,
  name : String,
  value : String,
) -> Array[RstBlock] {
  let marker_width = name.length() + 2
  p.pos = p.pos + 1
  let lines : Array[SrcLine] = []
  if !value.is_empty() {
    lines.push({ indent: 0, text: value, })
  }
  while p.pos < p.n {
    let l = p.lines[p.pos]
    if l.is_blank() {
      lines.push({ indent: 0, text: "", })
      p.pos = p.pos + 1
      continue
    }
    if l.indent <= 0 {
      break
    }
    let rel = if l.indent > marker_width { l.indent - marker_width } else { 0 }
    lines.push({ indent: rel, text: l.text, })
    p.pos = p.pos + 1
  }
  let mut has_text = false
  for l in lines {
    if !l.is_blank() {
      has_text = true
    }
  }
  if !has_text {
    return [RstBlock::Paragraph([], None)]
  }
  parse_sequence(p.sub(lines), None)
}

///|
/// F2.8 选项列表
fn parse_option_list(p : Parser) -> RstBlock {
  let items : Array[OptionItem] = []
  while true {
    p.skip_blanks()
    match p.peek() {
      None => break
      Some(l) => {
        if l.indent > 0 {
          break
        }
        match option_marker(l.text) {
          None => break
          Some((options, desc)) => {
            let body = option_body(p, desc)
            items.push({ options, body, })
          }
        }
      }
    }
  }
  RstBlock::OptionList(items)
}

///|
/// 选项描述：同行剩余 + 后续缩进块。
fn option_body(p : Parser, desc : String) -> Array[RstBlock] {
  let head = p.peek()
  let head_indent = match head {
    Some(l) => l.indent
    None => 0
  }
  p.pos = p.pos + 1
  let lines : Array[SrcLine] = []
  if !desc.is_empty() {
    lines.push({ indent: 0, text: desc, })
  }
  let mut base = -1
  while p.pos < p.n {
    let l = p.lines[p.pos]
    if l.is_blank() {
      lines.push({ indent: 0, text: "", })
      p.pos = p.pos + 1
      continue
    }
    if l.indent <= head_indent {
      break
    }
    if base < 0 {
      base = l.indent
    }
    let rel = if l.indent > base { l.indent - base } else { 0 }
    lines.push({ indent: rel, text: l.text, })
    p.pos = p.pos + 1
  }
  // 丢弃尾部空行
  while lines.length() > 0 && lines[lines.length() - 1].is_blank() {
    let _ = lines.pop()
  }
  if lines.length() == 0 {
    return [RstBlock::Paragraph([], None)]
  }
  parse_sequence(p.sub(lines), None)
}

///|
fn field_list_simple(fields : Array[Field]) -> Bool {
  let mut simple = true
  for f in fields {
    if f.body.length() != 1 {
      simple = false
    }
  }
  simple
}
