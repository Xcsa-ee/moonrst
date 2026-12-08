///|
/// 取第 i 个 UTF-16 码元，越界返回 -1。
fn cu(s : String, i : Int32) -> Int32 {
  if i < 0 || i >= s.length() {
    -1
  } else {
    s.at(i).to_int()
  }
}

///|
fn is_ws_cu(c : Int32) -> Bool {
  c == 32 || c == 9 || c == 10 || c == 13 || c == 12 || c == 11
}

///|
fn is_alnum_cu(c : Int32) -> Bool {
  (c >= 48 && c <= 57) ||
  (c >= 65 && c <= 90) ||
  (c >= 97 && c <= 122) ||
  c > 127
}

///|
/// F4.1 左边界：串首，或空白，或 docutils 允许的前导标点。
fn left_ok(s : String, i : Int32) -> Bool {
  if i <= 0 {
    return true
  }
  let c = cu(s, i - 1)
  is_ws_cu(c) ||
  c == 45 ||
  c == 58 ||
  c == 47 ||
  c == 34 ||
  c == 39 ||
  c == 60 ||
  c == 40 ||
  c == 91 ||
  c == 123
}

///|
/// F4.1 右边界：串尾，或空白，或 docutils 允许的尾随标点。
fn right_ok(s : String, i : Int32) -> Bool {
  if i >= s.length() {
    return true
  }
  let c = cu(s, i)
  is_ws_cu(c) ||
  c == 45 ||
  c == 46 ||
  c == 44 ||
  c == 58 ||
  c == 59 ||
  c == 33 ||
  c == 63 ||
  c == 92 ||
  c == 47 ||
  c == 34 ||
  c == 39 ||
  c == 41 ||
  c == 93 ||
  c == 125 ||
  c == 62
}

///|
/// 从 start 起查找 pat 的位置（不处理转义，调用方自行分段）。
fn find_pat(s : String, start : Int32, pat : String) -> Int32? {
  if start > s.length() {
    return None
  }
  match s[start:].find(pat) {
    None => None
    Some(pos) => Some(start + pos)
  }
}

///|
priv struct Inliner {
  s : String
  n : Int32
  mut i : Int32
  mut pending : String
  out : Array[Inline]
  msgs : Array[String]
}

///|
/// F4.x：行内标记解析入口。
pub fn parse_inline(text : String, msgs : Array[String]) -> Array[Inline] {
  if !has_markup(text) {
    return if text.is_empty() { [] } else { [Text(text)] }
  }
  let inliner = Inliner::new(text, msgs)
  inliner.run()
  inliner.out
}

///|
fn has_markup(s : String) -> Bool {
  s.contains_char('\\') ||
  s.contains_char('`') ||
  s.contains_char('*') ||
  s.contains_char('_') ||
  s.contains_char('|') ||
  s.contains_char('[') ||
  s.contains_char(':')
}

///|
fn Inliner::new(s : String, msgs : Array[String]) -> Inliner {
  { s, n: s.length(), i: 0, pending: "", out: [], msgs, }
}

///|
fn Inliner::flush(self : Inliner) -> Unit {
  if !self.pending.is_empty() {
    self.out.push(Text(self.pending))
    self.pending = ""
  }
}

///|
fn Inliner::emit(self : Inliner, node : Inline) -> Unit {
  self.flush()
  self.out.push(node)
}

///|
/// 追加第 i 个码元（高位代理时连取两个码元）。
fn Inliner::take(self : Inliner) -> Unit {
  let c = cu(self.s, self.i)
  let w = if c >= 0xD800 && c <= 0xDBFF { 2 } else { 1 }
  let end = if self.i + w > self.n { self.n } else { self.i + w }
  self.pending = self.pending + sub(self.s, self.i, end)
  self.i = end
}

///|
fn Inliner::run(self : Inliner) -> Unit {
  while self.i < self.n {
    let c = cu(self.s, self.i)
    let handled = if c == 92 {
      self.escape()
    } else if c == 96 {
      self.backtick()
    } else if c == 42 {
      self.star()
    } else if c == 58 {
      self.role_prefix()
    } else if c == 91 {
      self.footnote()
    } else if c == 124 {
      self.substitution()
    } else if c == 95 {
      self.reference()
    } else {
      false
    }
    if !handled {
      self.take()
    }
  }
  self.flush()
}

///|
/// F4.11：反斜杠转义下一个字符。
fn Inliner::escape(self : Inliner) -> Bool {
  if self.i + 1 >= self.n {
    return false
  }
  let c = cu(self.s, self.i + 1)
  if is_ws_cu(c) {
    // "\ " 表示一个受保护的空格，直接吞掉反斜杠
    self.i = self.i + 2
    return true
  }
  self.pending = self.pending +
    sub(self.s, self.i + 1, self.i + 1 + char_units(self.s, self.i + 1))
  self.i = self.i + 1 + char_units(self.s, self.i + 1)
  true
}

///|
fn char_units(s : String, i : Int32) -> Int32 {
  let c = cu(s, i)
  if c >= 0xD800 && c <= 0xDBFF {
    2
  } else {
    1
  }
}

///|
/// F4.2 行内字面 / F4.3 解释文本与角色 / F4.4 引用。
fn Inliner::backtick(self : Inliner) -> Bool {
  if !left_ok(self.s, self.i) {
    return false
  }
  if cu(self.s, self.i + 1) == 96 {
    return self.literal_markup()
  }
  self.interpreted_text()
}

///|
fn Inliner::literal_markup(self : Inliner) -> Bool {
  match find_pat(self.s, self.i + 2, "``") {
    None => false
    Some(j) => {
      let content = sub(self.s, self.i + 2, j)
      self.emit(Literal(content))
      self.i = j + 2
      true
    }
  }
}

///|
/// `text` / `text`:role: / `text <uri>`_
fn Inliner::interpreted_text(self : Inliner) -> Bool {
  match find_inline_end(self.s, self.i + 1) {
    None => {
      self.msgs.push(
        "Inline interpreted text or phrase reference start-string without end-string.",
      )
      false
    }
    Some(j) => {
      let content = sub(self.s, self.i + 1, j)
      let mut after = j + 1
      // 角色后缀形式 `text`:role:
      if cu(self.s, after) == 58 {
        match parse_role_name(self.s, after) {
          Some((role, next)) => {
            let raw = sub(self.s, self.i, next)
            self.emit(apply_role(role, content, raw, self.msgs))
            self.i = next
            return true
          }
          None => ()
        }
      }
      // 引用形式：`text`_ 与 `text`__
      if cu(self.s, after) == 95 {
        let mut double = false
        if cu(self.s, after + 1) == 95 {
          double = true
          after = after + 1
        }
        let node = make_reference(content, double)
        self.emit(node)
        self.i = after + 1
        return true
      }
      // P1-4：`.. default-role::` 生效时，裸反引号按默认角色解析
      if !default_role.val.is_empty() {
        let raw = sub(self.s, self.i, j + 1)
        self.emit(apply_role(default_role.val, content, raw, self.msgs))
        self.i = j + 1
        return true
      }
      self.emit(TitleRef(unescape_inline(content)))
      self.i = j + 1
      true
    }
  }
}

///|
/// 行内标记内容的反转义（docutils unescape）：反斜杠转义下一字符；
/// 转义空白（`\ `）连同空白一起删除。
fn unescape_inline(s : String) -> String {
  let buf = StringBuilder()
  let mut i = 0
  while i < s.length() {
    if cu(s, i) == 92 && i + 1 < s.length() {
      if is_ws_cu(cu(s, i + 1)) {
        i = i + 2
      } else {
        let w = char_units(s, i + 1)
        buf.write_string(sub(s, i + 1, i + 1 + w))
        i = i + 1 + w
      }
    } else {
      let w = char_units(s, i)
      buf.write_string(sub(s, i, i + w))
      i = i + w
    }
  }
  buf.to_string()
}
