///|
/// 切片辅助：保持 String 语义，避免 StringView 泄漏到调用方。
fn sub(s : String, a : Int32, b : Int32) -> String {
  let start = if a < 0 { 0 } else if a > s.length() { s.length() } else { a }
  let end = if b < start {
    start
  } else if b > s.length() {
    s.length()
  } else {
    b
  }
  s[start:end].to_owned()
}

///|
fn sub_from(s : String, a : Int32) -> String {
  let start = if a < 0 { 0 } else if a > s.length() { s.length() } else { a }
  s[start:].to_owned()
}

///|
fn trim_end(s : String) -> String {
  let mut end = s.length()
  while end > 0 {
    let c = s.at(end - 1).to_int()
    if c == 32 || c == 9 || c == 10 || c == 13 || c == 11 || c == 12 {
      end = end - 1
    } else {
      break
    }
  }
  sub(s, 0, end)
}

///|
fn trim_start(s : String) -> String {
  let mut i = 0
  while i < s.length() {
    let c = s.at(i).to_int()
    if c == 32 || c == 9 || c == 10 || c == 13 || c == 11 || c == 12 {
      i = i + 1
    } else {
      break
    }
  }
  sub_from(s, i)
}

///|
/// 十进制解析（无符号）。不合法返回 None。
fn parse_dec(s : String) -> Int32? {
  let text = trim_start(s)
  if text.is_empty() {
    return None
  }
  let mut value = 0
  for c in text {
    if !c.is_ascii_digit() {
      return None
    }
    value = value * 10 + (c.to_int() - 48)
  }
  Some(value)
}

///|
/// 十六进制解析（可带 0x / U+ 前缀）。
fn parse_hex(s : String) -> Int32? {
  let mut text = trim_start(s)
  if text.has_prefix("0x") || text.has_prefix("0X") {
    text = sub_from(text, 2)
  } else if text.has_prefix("U+") || text.has_prefix("u+") {
    text = sub_from(text, 2)
  }
  if text.is_empty() {
    return None
  }
  let mut value = 0
  for c in text {
    let code = c.to_int()
    let digit = if c.is_ascii_digit() {
      code - 48
    } else if code >= 97 && code <= 102 {
      code - 87
    } else if code >= 65 && code <= 70 {
      code - 55
    } else {
      return None
    }
    value = value * 16 + digit
  }
  Some(value)
}
