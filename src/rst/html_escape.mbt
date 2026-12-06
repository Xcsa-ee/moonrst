///|
/// F6.2 文本转义：& < > 三处替换（属性值再加引号）。
pub fn esc(text : String) -> String {
  let buf = StringBuilder()
  for c in text {
    if c == '&' {
      buf.write_string("&amp;")
    } else if c == '<' {
      buf.write_string("&lt;")
    } else if c == '>' {
      buf.write_string("&gt;")
    } else {
      buf.write_string(c.to_string())
    }
  }
  buf.to_string()
}

///|
pub fn esc_attr(text : String) -> String {
  let buf = StringBuilder()
  for c in text {
    if c == '&' {
      buf.write_string("&amp;")
    } else if c == '<' {
      buf.write_string("&lt;")
    } else if c == '>' {
      buf.write_string("&gt;")
    } else if c == '"' {
      buf.write_string("&quot;")
    } else {
      buf.write_string(c.to_string())
    }
  }
  buf.to_string()
}

///|
