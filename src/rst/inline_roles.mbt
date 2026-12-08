///|
fn find_inline_end(s : String, start : Int32) -> Int32? {
  let mut j = start
  while j < s.length() {
    if cu(s, j) == 96 {
      if j + 1 >= s.length() {
        return Some(j)
      }
      if !is_alnum_cu(cu(s, j + 1)) {
        return Some(j)
      }
    }
    j = j + 1
  }
  None
}

///|
/// 解析 ":name:" 形式的角色名，返回 (名字, 结尾位置)。
fn parse_role_name(s : String, start : Int32) -> (String, Int32)? {
  // start 指向第一个 ':'
  let mut i = start + 1
  while i < s.length() {
    let c = cu(s, i)
    if is_alnum_cu(c) || c == 45 {
      i = i + 1
    } else if c == 58 {
      let name = sub(s, start + 1, i).to_lower()
      if name.is_empty() {
        return None
      }
      return Some((name, i + 1))
    } else {
      return None
    }
  }
  None
}

///|
/// F4.3 词序二：:role:`text`
fn Inliner::role_prefix(self : Inliner) -> Bool {
  match parse_role_name(self.s, self.i) {
    None => false
    Some((role, next)) => {
      if cu(self.s, next) != 96 {
        return false
      }
      match find_pat(self.s, next + 1, "`") {
        None => false
        Some(j) => {
          let content = sub(self.s, next + 1, j)
          let raw = sub(self.s, self.i, j + 1)
          self.emit(apply_role(role, content, raw, self.msgs))
          self.i = j + 1
          true
        }
      }
    }
  }
}

///|
/// F4.3：角色 → 行内节点。未注册角色保留**完整原文**（含 `:role:` 前缀与反引号），
/// 与 docutils 一致：正文里看不出被解析过，只有 system_message 记录错误。
fn apply_role(
  role : String,
  content : String,
  raw : String,
  msgs : Array[String],
) -> Inline {
  // P1-4：`.. role::` 定义的角色优先（docutils 也允许覆盖内置名）
  match custom_roles.get(role) {
    Some(def) => RoleEl(def.tag, unescape_inline(content), def.classes)
    None => apply_builtin_role(role, content, raw, msgs)
  }
}

///|
fn apply_builtin_role(
  role : String,
  content : String,
  raw : String,
  msgs : Array[String],
) -> Inline {
  match role {
    "emphasis" => Emph([Text(unescape_inline(content))])
    "strong" => Strong([Text(unescape_inline(content))])
    "literal" => Literal(unescape_inline(content))
    "code" => Code(content)
    "math" => MathText(content)
    "subscript" | "sub" => Subscript(unescape_inline(content))
    "superscript" | "sup" => Superscript(unescape_inline(content))
    "title-reference" => TitleRef(unescape_inline(content))
    "title" => TitleRef(unescape_inline(content))
    "abbreviation" | "acronym" =>
      match split_explanation(unescape_inline(content)) {
        Some((text, expl)) => Abbrev(text, Some(expl))
        None => Abbrev(unescape_inline(content), None)
      }
    "raw" => Raw(content)
    _ => {
      msgs.push("Unknown interpreted text role \"" + role + "\".")
      Problematic(raw, "Unknown interpreted text role")
    }
  }
}

///|
/// "text <explanation>" 形式的角色说明拆分。
fn split_explanation(content : String) -> (String, String)? {
  if !content.has_suffix(">") {
    return None
  }
  match content.rev_find("<") {
    None => None
    Some(pos) =>
      Some(
        (
          trim_end(sub(content, 0, pos)),
          sub(content, pos + 1, content.length() - 1),
        ),
      )
  }
}

///|
/// F4.1 强调 / 加粗。
fn Inliner::star(self : Inliner) -> Bool {
  if !left_ok(self.s, self.i) {
    return false
  }
  let strong = cu(self.s, self.i + 1) == 42
  let width = if strong { 2 } else { 1 }
  let content_start = self.i + width
  if cu(self.s, content_start) == -1 || is_ws_cu(cu(self.s, content_start)) {
    return false
  }
  match find_close_star(self.s, content_start, width) {
    None => {
      // F4.13 未闭合：原文保留 + system_message
      self.msgs.push(
        if strong {
          "Inline strong start-string without end-string."
        } else {
          "Inline emphasis start-string without end-string."
        },
      )
      false
    }
    Some(j) => {
      let content = sub(self.s, content_start, j)
      // RST 规范：行内标记不可嵌套；内容按字面文本处理（仅反转义）
      let kids : Array[Inline] = [Text(unescape_inline(content))]
      self.emit(if strong { Strong(kids) } else { Emph(kids) })
      self.i = j + width
      true
    }
  }
}

///|
fn find_close_star(s : String, start : Int32, width : Int32) -> Int32? {
  let mut i = start
  while i < s.length() {
    let c = cu(s, i)
    if c == 92 {
      i = i + 2
      continue
    }
    if c == 42 {
      if width == 1 {
        // docutils：单星号结束串只要求前一个字符非空白、后一个字符是边界；
        // 双星号中的第二颗星也可以成为结束串（不跳过成对星号）。
        if right_ok(s, i + 1) && !is_ws_cu(cu(s, i - 1)) {
          return Some(i)
        }
      } else if cu(s, i + 1) == 42 &&
        right_ok(s, i + 2) &&
        !is_ws_cu(cu(s, i - 1)) {
        return Some(i)
      }
    }
    i = i + 1
  }
  None
}

///|
/// F4.5 脚注 / 引文引用 [label]_
fn Inliner::footnote(self : Inliner) -> Bool {
  match find_pat(self.s, self.i + 1, "]") {
    None => false
    Some(j) => {
      if cu(self.s, j + 1) != 95 {
        return false
      }
      let label = sub(self.s, self.i + 1, j)
      if label.is_empty() || label.contains_any(chars=" \t") {
        return false
      }
      let parsed = classify_footnote(label)
      self.emit(parsed)
      self.i = j + 2
      true
    }
  }
}

///|
fn classify_footnote(label : String) -> Inline {
  if all_digits(label) {
    return FootRef(label, Numeric, label)
  }
  if label == "*" {
    return FootRef(label, Symbol, "*")
  }
  if label == "#" {
    return FootRef(label, Auto, "")
  }
  if label.has_prefix("#") {
    let name = sub_from(label, 1).to_lower()
    return FootRef(label, AutoNamed, name)
  }
  FootRef(label, Citation, label.to_lower())
}

///|
pub fn all_digits(s : String) -> Bool {
  if s.is_empty() {
    return false
  }
  let mut ok = true
  for c in s {
    if !c.is_ascii_digit() {
      ok = false
    }
  }
  ok
}

///|
/// F4.6 替换引用 |name|
fn Inliner::substitution(self : Inliner) -> Bool {
  match find_pat(self.s, self.i + 1, "|") {
    None => false
    Some(j) => {
      let name = sub(self.s, self.i + 1, j)
      if name.is_empty() || name.contains_any(chars="|") {
        return false
      }
      self.emit(SubstRef(name))
      self.i = j + 1
      true
    }
  }
}

///|
/// F4.4：name_ / name__ 形式引用
fn Inliner::reference(self : Inliner) -> Bool {
  // `name_` / `name__`：双下划线为匿名引用，右边界判据落在下划线之后
  let double = cu(self.s, self.i + 1) == 95
  let width = if double { 2 } else { 1 }
  if !right_ok(self.s, self.i + width) {
    return false
  }
  let (prefix, name) = pop_ref_name(self.pending)
  if name.is_empty() {
    return false
  }
  self.pending = prefix
  if double {
    self.emit(AnonRef([Text(name)]))
    self.i = self.i + 2
  } else {
    self.emit(NamedRef([Text(name)], name.to_lower()))
    self.i = self.i + 1
  }
  true
}

///|
/// 从行尾切出 simple reference name（[A-Za-z0-9]+([-._+:][A-Za-z0-9]+)*）。
fn pop_ref_name(p : String) -> (String, String) {
  let mut start = p.length()
  while start > 0 {
    let c = cu(p, start - 1)
    if is_alnum_cu(c) {
      start = start - 1
    } else if (c == 45 || c == 46 || c == 95 || c == 43 || c == 58) &&
      start >= 2 &&
      is_alnum_cu(cu(p, start - 2)) {
      start = start - 1
    } else {
      break
    }
  }
  (sub(p, 0, start), sub_from(p, start))
}

///|
/// `text <uri>`_ / `text`__ → 引用节点
fn make_reference(content : String, anonymous : Bool) -> Inline {
  let trimmed = trim_end(content)
  if trimmed.has_suffix(">") {
    match trimmed.rev_find("<") {
      Some(pos) => {
        let label = trim_end(sub(trimmed, 0, pos))
        let uri = unescape_inline(sub(trimmed, pos + 1, trimmed.length() - 1))
        let text = if label.is_empty() { uri } else { label }
        // RST 规范：引用文本不做嵌套行内解析（docutils phrase_ref 同）
        return UriRef([Text(unescape_inline(text))], uri)
      }
      None => ()
    }
  }
  let kids : Array[Inline] = [Text(unescape_inline(content))]
  if anonymous {
    AnonRef(kids)
  } else {
    NamedRef(kids, content.to_lower())
  }
}

///|
/// 名称归一化（引用名与目标名都用它比对）。
pub fn normalize_name(name : String) -> String {
  let mut out = ""
  let mut last_space = false
  for c in name.to_lower() {
    if c == ' ' || c == '\t' || c == '\n' {
      if !last_space {
        out = out + " "
      }
      last_space = true
    } else {
      out = out + c.to_string()
      last_space = false
    }
  }
  trim_end(out)
}

///|
/// P1-4：解析 `name(base)` 形式的角色规格；返回 (角色名, 基角色名)。
fn parse_role_spec(spec : String) -> (String, String)? {
  match spec.rev_find("(") {
    None => {
      let name = trim_end(spec)
      if name.is_empty() {
        None
      } else {
        Some((name, ""))
      }
    }
    Some(open) =>
      if !spec.has_suffix(")") {
        None
      } else {
        let name = trim_end(sub(spec, 0, open))
        let base = trim_start(sub(spec, open + 1, spec.length() - 1))
        if name.is_empty() || base.is_empty() {
          None
        } else {
          Some((name, base))
        }
      }
  }
}
