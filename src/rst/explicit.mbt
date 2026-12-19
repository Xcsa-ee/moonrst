///|
/// F2.18 显式标记入口：`..` 开头的行。
pub fn is_explicit_start(text : String) -> Bool {
  text == ".." || text.has_prefix(".. ")
}

///|
/// 显式标记分派：目标 → 替换定义 → 脚注/引文 → 指令 → 注释。
fn parse_explicit(p : Parser) -> RstBlock {
  let first = p.lines[p.pos].text
  let rest = if first == ".." { "" } else { sub_from(first, 3) }
  p.pos = p.pos + 1
  let body = collect_indented_block(p)
  if rest.has_prefix("__:") {
    // 匿名目标
    let uri = trim_start(sub_from(rest, 3))
    p.anon_uris.push(uri)
    let id = unique_id("anonymous-target", p.used_ids)
    return RstBlock::Target(id, Some(uri))
  }
  if rest.has_prefix("_") {
    return parse_target(p, rest, body)
  }
  if rest.has_prefix("|") {
    return parse_substitution_def(p, rest, body)
  }
  if rest.has_prefix("[") {
    return parse_footnote_def(p, rest, body)
  }
  match directive_name(rest) {
    Some((name, arg)) => parse_directive(p, name, arg, body)
    None => RstBlock::Comment
  }
}

///|
/// 收集显式标记的缩进主体，并按最小缩进去缩进。
fn collect_indented_block(p : Parser) -> Array[SrcLine] {
  let raw : Array[SrcLine] = []
  while p.pos < p.n {
    let l = p.lines[p.pos]
    if l.is_blank() {
      raw.push({ indent: 0, text: "", })
      p.pos = p.pos + 1
      continue
    }
    if l.indent <= 0 {
      break
    }
    raw.push(l)
    p.pos = p.pos + 1
  }
  let mut q = -1
  for l in raw {
    if !l.is_blank() && (q < 0 || l.indent < q) {
      q = l.indent
    }
  }
  if q < 0 {
    return []
  }
  dedent_lines(raw, q)
}

///|
/// F2.18 超链接目标：`.. _name: uri` / `.. _name:`
fn parse_target(p : Parser, rest : String, body : Array[SrcLine]) -> RstBlock {
  match rest.find(":") {
    None => RstBlock::Comment
    Some(pos) => {
      let name = normalize_name(sub(rest, 1, pos))
      let mut uri = trim_start(sub_from(rest, pos + 1))
      // 续行形式：URI 位于紧随的缩进行
      if uri.is_empty() {
        for l in body {
          if !l.is_blank() {
            uri = trim_start(l.text)
            break
          }
        }
      }
      if name.is_empty() {
        return RstBlock::Comment
      }
      let id = unique_id(name, p.used_ids)
      p.targets.push({
        name,
        id,
        uri: if uri.is_empty() {
          None
        } else {
          Some(uri)
        },
      })
      if !uri.is_empty() && body.length() > 0 {
        // 目标带有缩进主体时，主体为后续内容，单独解析
        let _ = body
      }
      RstBlock::Target(id, if uri.is_empty() { None } else { Some(uri) })
    }
  }
}

///|
/// F2.18 替换定义：`.. |name| replace::` / `image::`
fn parse_substitution_def(
  p : Parser,
  rest : String,
  body : Array[SrcLine],
) -> RstBlock {
  // rest 形如 "|name| replace:: text"，从第 1 个字符起找闭合竖线
  match rest[1:].find("|") {
    None => RstBlock::Comment
    Some(rel) => {
      let close = rel + 1
      let name = normalize_name(sub(rest, 1, close))
      let tail = trim_start(sub_from(rest, close + 1))
      match directive_name(tail) {
        None => RstBlock::Comment
        Some((dir, arg)) => {
          // P1-3：replace 的正文可能跨行，参数行之后的内容必须拼回去
          let mut full = arg
          let extra = join_raw(body)
          if !extra.is_empty() {
            full = if full.is_empty() { extra } else { full + "\n" + extra }
          }
          let value = if dir == "replace" {
            SubstValue::SubText(full)
          } else if dir == "image" {
            let (opts, _) = split_options(body)
            SubstValue::SubImage(image_from_opts(arg, opts))
          } else if dir == "unicode" {
            SubstValue::SubText(unicode_escape(trim_start(arg)))
          } else if dir == "date" {
            // B5：由宿主注入可选时钟；未注入时保留诊断并替换为空文本。
            let fmt = trim_start(arg)
            match p.load.clock {
              Some(clock) => SubstValue::SubText(format_today(clock(), fmt))
              None => {
                let msg = "The \"date\" directive requires a host clock; substituted an empty string."
                p.msgs.push(msg)
                SubstValue::SubText("")
              }
            }
          } else {
            SubstValue::SubText(full)
          }
          p.substs.push({ name, value, })
          RstBlock::Comment
        }
      }
    }
  }
}

///|
/// `unicode:: 0x00a0` 之类的转义（仅支持十六进制与十进制码位）。
fn unicode_escape(arg : String) -> String {
  let parts = arg.split(" ")
  let buf = StringBuilder()
  for raw in parts {
    let token = raw.to_owned()
    if token.is_empty() {
      continue
    }
    let text = if token.has_prefix("0x") || token.has_prefix("0X") {
      match parse_hex(token) {
        Some(code) => code.unsafe_to_char().to_string()
        None => token
      }
    } else if token.has_prefix("U+") {
      match parse_hex(token) {
        Some(code) => code.unsafe_to_char().to_string()
        None => token
      }
    } else {
      token
    }
    buf.write_string(text)
  }
  buf.to_string()
}

///|
/// F2.18 脚注 / 引文定义：`.. [#label] body`
fn parse_footnote_def(
  p : Parser,
  rest : String,
  body : Array[SrcLine],
) -> RstBlock {
  match rest.find("]") {
    None => RstBlock::Comment
    Some(close) => {
      let label = sub(rest, 1, close)
      let first = trim_start(sub_from(rest, close + 1))
      let blocks : Array[SrcLine] = []
      if !first.is_empty() {
        blocks.push({ indent: 0, text: first, })
      }
      for l in body {
        blocks.push(l)
      }
      let parsed = parse_sequence(p.sub(blocks), None)
      let kind = foot_kind_of(label)
      let name = if kind == AutoNamed {
        normalize_name(sub_from(label, 1))
      } else if kind == Citation {
        normalize_name(label)
      } else {
        ""
      }
      let id = if !name.is_empty() {
        unique_id(name, p.used_ids)
      } else {
        let mut auto_n = 0
        for f in p.foots {
          if f.name.is_empty() {
            auto_n = auto_n + 1
          }
        }
        unique_id("footnote-" + (auto_n + 1).to_string(), p.used_ids)
      }
      p.foots.push({ label, kind, name, id, body: parsed, })
      if kind == Citation {
        RstBlock::Citation(id, label, None, parsed)
      } else {
        RstBlock::Footnote(id, label, None, parsed)
      }
    }
  }
}

///|
fn foot_kind_of(label : String) -> FootKind {
  if all_digits(label) {
    Numeric
  } else if label == "*" {
    Symbol
  } else if label == "#" {
    Auto
  } else if label.has_prefix("#") {
    AutoNamed
  } else {
    Citation
  }
}

///|
/// 指令名识别：`name::`，返回 (名字, 同行参数)。
pub fn directive_name(text : String) -> (String, String)? {
  match text.find("::") {
    None => None
    Some(pos) => {
      let name = sub(text, 0, pos).to_lower()
      if name.is_empty() {
        return None
      }
      let mut ok = true
      for c in name {
        if !((c.is_ascii_alphabetic() || c.is_ascii_digit()) ||
          c == '-' ||
          c == '_') {
          ok = false
        }
      }
      if !ok {
        None
      } else {
        Some((name, trim_start(sub_from(text, pos + 2))))
      }
    }
  }
}

///|
/// 指令选项块拆分为 (选项表, 内容行)。
fn split_options(
  body : Array[SrcLine],
) -> (Array[(String, String)], Array[SrcLine]) {
  let opts : Array[(String, String)] = []
  let mut i = 0
  while i < body.length() {
    match field_marker(body[i].text) {
      Some((name, value)) => {
        opts.push((name.to_lower(), value))
        i = i + 1
      }
      None => break
    }
  }
  if i > 0 && i < body.length() && body[i].is_blank() {
    i = i + 1
  }
  let content : Array[SrcLine] = []
  while i < body.length() {
    content.push(body[i])
    i = i + 1
  }
  (opts, content)
}

///|
fn option_value(opts : Array[(String, String)], key : String) -> String? {
  let mut found : String? = None
  for (k, v) in opts {
    if k == key {
      found = Some(v)
    }
  }
  found
}

///|
fn image_from_opts(uri : String, opts : Array[(String, String)]) -> ImageData {
  let classes : Array[String] = []
  match option_value(opts, "class") {
    Some(v) =>
      for part in v.split(" ") {
        let cls = trim_start(part.to_owned())
        if !cls.is_empty() {
          classes.push(cls)
        }
      }
    None => ()
  }
  {
    uri: trim_start(uri),
    alt: option_value(opts, "alt"),
    width: option_value(opts, "width"),
    height: option_value(opts, "height"),
    scale: option_value(opts, "scale"),
    align: option_value(opts, "align"),
    classes,
    target: option_value(opts, "target"),
  }
}
