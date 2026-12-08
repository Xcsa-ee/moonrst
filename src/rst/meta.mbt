///|
/// meta 指令：把字段列表收集为文档 <head> 的 meta 标签。
/// docutils 只允许 `:name: content` 与 `:attr=value: content` 两种字段名；
/// 空内容与非法字段名只产生诊断、不生成标签（report_level=5 下不可见）。
fn parse_meta(p : Parser, body : Array[SrcLine]) -> RstBlock {
  // 记录本块首个标签在 p.meta 中的下标；docutils 逆序的是"块"，块内字段保持源码顺序
  let block_start = p.meta.length()
  let before_body_at_block = !p.saw_body
  let mut i = 0
  while i < body.length() {
    if body[i].is_blank() {
      i = i + 1
      continue
    }
    match meta_field(body[i].text) {
      None => {
        p.msgs.push("Invalid meta directive.")
        i = i + 1
      }
      Some((name, first)) => {
        let parts : Array[String] = []
        let head = trim_end(trim_start(first))
        if !head.is_empty() {
          parts.push(head)
        }
        // 续行：缩进深于字段行的非空行，按空格拼进同一个值
        let base = body[i].indent
        let mut j = i + 1
        while j < body.length() && !body[j].is_blank() && body[j].indent > base {
          let t = trim_end(trim_start(body[j].text))
          if !t.is_empty() {
            parts.push(t)
          }
          j = j + 1
        }
        i = j
        let mut value = ""
        for part in parts {
          if value.is_empty() {
            value = part
          } else {
            value = value + " " + part
          }
        }
        if value.is_empty() {
          // docutils: 空内容只出 info，不生成 meta
          continue
        }
        match meta_attrs(name, value) {
          Some(attrs) => p.meta.push(attrs)
          None =>
            p.msgs.push("Error parsing meta tag attribute \"" + name + "\".")
        }
      }
    }
  }
  // 记录块边界与"是否位于正文之前"，供 head 渲染时按块逆序
  if before_body_at_block && p.meta.length() > block_start {
    p.meta_blocks.push((block_start, p.meta.length()))
  }
  RstBlock::Comment
}

///|
/// meta 字段行 `:name: value`；字段名可含 `=` 与空格（docutils 允许 attr=value）。
fn meta_field(text : String) -> (String, String)? {
  if !text.has_prefix(":") {
    return None
  }
  let mut i = 1
  while i < text.length() {
    let c = cu(text, i)
    if c == 92 {
      i = i + 2
      continue
    }
    if c == 58 {
      let name = sub(text, 1, i)
      if name.is_empty() {
        return None
      }
      return Some((name, sub_from(text, i + 1)))
    }
    i = i + 1
  }
  None
}

///|
/// 字段名 → 有序属性表：content 在首位，其余来自 `attr=value` 形式的词。
fn meta_attrs(name : String, value : String) -> Array[(String, String)]? {
  let tokens : Array[String] = []
  for raw in unescape_inline(name).split(" ") {
    let t = trim_end(trim_start(raw.to_owned()))
    if !t.is_empty() {
      tokens.push(t)
    }
  }
  if tokens.is_empty() {
    return None
  }
  let attrs : Array[(String, String)] = [("content", unescape_inline(value))]
  let first = tokens[0]
  match meta_attr_token(first) {
    Some(pair) => attrs.push(pair)
    None =>
      if valid_attr_name(first) {
        attrs.push(("name", unescape_inline(first)))
      } else {
        return None
      }
  }
  let mut i = 1
  while i < tokens.length() {
    match meta_attr_token(tokens[i]) {
      Some(pair) => attrs.push(pair)
      None => return None
    }
    i = i + 1
  }
  Some(attrs)
}

///|
fn meta_attr_token(token : String) -> (String, String)? {
  match token.find("=") {
    Some(pos) =>
      if pos > 0 && pos + 1 < token.length() {
        let key = sub(token, 0, pos).to_lower()
        if valid_attr_name(key) {
          Some((key, unescape_inline(sub_from(token, pos + 1))))
        } else {
          None
        }
      } else {
        None
      }
    None => None
  }
}

///|
/// 属性名限定为 ASCII 字母/数字/`-`/`_`，避免把非法输入直接写进标签。
fn valid_attr_name(name : String) -> Bool {
  if name.is_empty() {
    return false
  }
  for c in name {
    if !(c.is_ascii_alphabetic() || c.is_ascii_digit() || c == '-' || c == '_') {
      return false
    }
  }
  true
}
