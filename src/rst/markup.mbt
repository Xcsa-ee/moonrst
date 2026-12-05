///|
/// 整行由同一 ASCII 标点字符重复构成时返回 (字符, 长度)。
pub fn punct_run(text : String) -> (String, Int32)? {
  if text.is_empty() {
    return None
  }
  let first = text.at(0).to_int()
  if !is_punct_code(first) {
    return None
  }
  let mut i = 0
  while i < text.length() && text.at(i).to_int() == first {
    i = i + 1
  }
  if i == text.length() {
    Some((text[0:1].to_owned(), i))
  } else {
    None
  }
}

///|
/// ASCII 标点（docutils 标题装饰线只接受可打印标点）。
pub fn is_punct_code(c : Int32) -> Bool {
  (c >= 33 && c <= 47) ||
  (c >= 58 && c <= 64) ||
  (c >= 91 && c <= 96) ||
  (c >= 123 && c <= 126)
}

///|
/// 标题下划线：同一字符重复，长度 >= 4 且 >= 标题长度。
pub fn underline_matches(text : String, title_len : Int32) -> Bool {
  match punct_run(text) {
    None => false
    Some((_, len)) => len >= title_len
  }
}

///|
/// 过渡线：同一标点重复 >= 4 且整行只有它。
pub fn is_transition_line(text : String) -> Bool {
  match punct_run(text) {
    None => false
    Some((_, len)) => len >= 4
  }
}

///|
/// F2.4 项目符号：返回 (符号, 内容)。内容已去掉符号后的空格。
pub fn bullet_marker(text : String) -> (String, String)? {
  if text.length() < 2 {
    return None
  }
  let marker = text[0:1].to_owned()
  let code = text.at(0).to_int()
  let ok = code == 45 ||
    code == 43 ||
    code == 42 ||
    text.has_prefix("•") ||
    text.has_prefix("‣") ||
    text.has_prefix("⁃")
  if !ok {
    return None
  }
  let rest = sub_from(text, marker.length())
  if rest.is_empty() {
    Some((marker, ""))
  } else if rest[0:1] == " " || rest[0:1] == "\t" {
    Some((marker, trim_start(rest)))
  } else {
    None
  }
}

///|
/// F2.5 枚举标记：返回 (类型, 内容)。
pub fn enum_marker(text : String) -> (String, String)? {
  let mut i = 0
  let n = text.length()
  if i >= n {
    return None
  }
  if text.at(0).to_int() == 35 {
    // "#."
    if n >= 2 && (text.at(1).to_int() == 46 || text.at(1).to_int() == 41) {
      if n >= 3 && text.at(2).to_int() == 32 {
        return Some(("arabic", trim_start(sub_from(text, 2))))
      }
    }
    return None
  }
  while i < n && is_alnum_code(text.at(i).to_int()) {
    i = i + 1
  }
  if i == 0 || i >= n {
    return None
  }
  let delim = text.at(i).to_int()
  if delim != 46 && delim != 41 {
    return None
  }
  if i + 1 >= n || text.at(i + 1).to_int() != 32 {
    return None
  }
  let token = sub(text, 0, i)
  match enum_kind(token) {
    None => None
    Some(kind) => Some((kind, trim_start(sub_from(text, i + 1))))
  }
}

///|
fn is_alnum_code(c : Int32) -> Bool {
  (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122)
}

///|
/// 标记 → 列表类型；首项不合法（不是 1 / a / A / i / I）时返回 None。
pub fn enum_kind(token : String) -> String? {
  if all_digits(token) {
    if token == "1" {
      Some("arabic")
    } else {
      None
    }
  } else if token.length() == 1 {
    let c = token.at(0).to_int()
    if c == 97 {
      Some("loweralpha")
    } else if c == 65 {
      Some("upperalpha")
    } else if c == 105 {
      Some("lowerroman")
    } else if c == 73 {
      Some("upperroman")
    } else {
      None
    }
  } else {
    None
  }
}

///|
/// 续项判定：给定列表类型，判断该行是否为同类枚举项（编号可任意）。
/// 返回项内容；不是同类项返回 None。
pub fn enum_continue(text : String, kind : String) -> String? {
  let mut i = 0
  let n = text.length()
  if n >= 3 && text.at(0).to_int() == 35 {
    // "#." 自动编号，与当前类型兼容
    if (text.at(1).to_int() == 46 || text.at(1).to_int() == 41) &&
      text.at(2).to_int() == 32 {
      return Some(trim_start(sub_from(text, 2)))
    }
    return None
  }
  while i < n && is_alnum_code(text.at(i).to_int()) {
    i = i + 1
  }
  if i == 0 || i + 1 >= n {
    return None
  }
  let delim = text.at(i).to_int()
  if (delim != 46 && delim != 41) || text.at(i + 1).to_int() != 32 {
    return None
  }
  let token = sub(text, 0, i)
  let ok = if kind == "arabic" {
    all_digits(token)
  } else if kind == "loweralpha" {
    token.length() == 1 &&
    token.at(0).to_int() >= 97 &&
    token.at(0).to_int() <= 122
  } else if kind == "upperalpha" {
    token.length() == 1 &&
    token.at(0).to_int() >= 65 &&
    token.at(0).to_int() <= 90
  } else if kind == "lowerroman" {
    is_roman(token) && token.to_lower() == token
  } else if kind == "upperroman" {
    is_roman(token) && token.to_upper() == token
  } else {
    false
  }
  if ok {
    Some(trim_start(sub_from(text, i + 1)))
  } else {
    None
  }
}

///|
fn is_roman(token : String) -> Bool {
  if token.is_empty() {
    return false
  }
  let low = token.to_lower()
  let mut i = 0
  while i < low.length() {
    let c = low.at(i).to_int()
    if c != 105 &&
      c != 118 &&
      c != 120 &&
      c != 108 &&
      c != 99 &&
      c != 100 &&
      c != 109 {
      return false
    }
    i = i + 1
  }
  true
}

///|
/// F2.8 选项标记：`-a` / `--long=arg` / `/V`，描述前至少两个空格。
/// 返回 (选项序列, 同行描述)。
pub fn option_marker(text : String) -> (Array[(String, String)], String)? {
  if text.length() < 2 {
    return None
  }
  let first = text[0:1]
  if first != "-" && first != "/" {
    return None
  }
  // 选项头结束于连续两个空格或行尾
  let mut gap = -1
  let mut i = 1
  while i < text.length() {
    if text[i:i + 1] == " " {
      if i + 1 >= text.length() || text[i + 1:i + 2] == " " {
        gap = i
        break
      }
    }
    i = i + 1
  }
  let head_end = if gap >= 0 { gap } else { text.length() }
  let head = trim_end(sub(text, 0, head_end))
  let desc = if gap >= 0 { trim_start(sub_from(text, gap)) } else { "" }
  let options : Array[(String, String)] = []
  for part in head.split(",") {
    let opt = trim_start(part.to_owned())
    if opt.is_empty() {
      return None
    }
    let body = option_parts(opt)
    match body {
      None => return None
      Some(pair) => options.push(pair)
    }
  }
  if options.length() == 0 {
    return None
  }
  Some((options, desc))
}

///|
/// 单个选项拆成 (名字, 参数)：`--long=arg` → ("--long=", "arg")。
fn option_parts(opt : String) -> (String, String)? {
  let mut name = opt
  let mut arg = ""
  match opt.find("=") {
    Some(pos) => {
      name = sub(opt, 0, pos + 1)
      arg = sub_from(opt, pos + 1)
    }
    None => ()
  }
  // 校验：`-`/`--`/`/` 后须为字母数字或 `-`/`_`/`+`
  let start = if name.has_prefix("--") { 2 } else { 1 }
  if start == 1 {
    // 短选项 / VMS 选项：`-x`、`/V` 恰好两个字符
    let bare = if arg.is_empty() {
      name.length()
    } else {
      name.length() - arg.length() - 1
    }
    if bare != 2 {
      return None
    }
  } else {
    // 长选项：`--name`，名字首字符不得为 `-`（否则与过渡线冲突）
    if name.length() < 4 {
      return None
    }
    if name[start:start + 1] == "-" {
      return None
    }
  }
  if name.length() <= start {
    return None
  }
  let mut j = start
  while j < name.length() {
    let c = name.at(j).to_int()
    let ok = (c >= 48 && c <= 57) ||
      (c >= 65 && c <= 90) ||
      (c >= 97 && c <= 122) ||
      c == 45 ||
      c == 95 ||
      c == 43 ||
      c == 61
    if !ok {
      return None
    }
    j = j + 1
  }
  Some((name, arg))
}

///|
/// F2.7 字段标记：`:name:` + 空格或行尾。返回 (名字, 值)。
pub fn field_marker(text : String) -> (String, String)? {
  if text.length() < 3 || text.at(0).to_int() != 58 {
    return None
  }
  let mut i = 1
  while i < text.length() {
    let c = text.at(i).to_int()
    if c == 58 {
      let name = sub(text, 1, i)
      if name.is_empty() {
        return None
      }
      if name[0:1] == " " || name[name.length() - 1:name.length()] == " " {
        return None
      }
      let rest = sub_from(text, i + 1)
      if rest.is_empty() {
        return Some((name, ""))
      } else if rest[0:1] == " " {
        return Some((name, trim_start(rest)))
      }
      return None
    }
    i = i + 1
  }
  None
}

///|
/// F2.10 行块首行：`|` 后跟空格或行尾。
