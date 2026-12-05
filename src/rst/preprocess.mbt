///|
/// 一行输入：缩进列数 + 去掉缩进后的内容。空白行 indent=0、text=""。
pub struct SrcLine {
  indent : Int32
  text : String
}

///|
pub fn SrcLine::is_blank(self : SrcLine) -> Bool {
  self.text.is_empty()
}

///|
/// F1.3 行尾统一 + F1.2 制表符展开 + F1.1 尾随空白裁剪。
pub fn normalize_lines(source : String) -> Array[String] {
  let mut s = source
  // 去 BOM（依据：§4.3 标注为工程必需项）
  if s.has_prefix("\u{FEFF}") {
    s = sub_from(s, 1)
  }
  s = s.replace_all(old="\r\n", new="\n")
  s = s.replace_all(old="\r", new="\n")
  let raw = s.split("\n")
  let out : Array[String] = []
  for part in raw {
    let line = expand_tabs(sub_from(part.to_owned(), 0))
    out.push(trim_end(line))
  }
  out
}

///|
/// F1.2：制表符对齐到 8 的倍数（依据：§4.3 标注为未核实常量，默认对齐 docutils）。
fn expand_tabs(line : String) -> String {
  if !line.contains_char('\t') {
    return line
  }
  let buf = StringBuilder()
  let mut width = 0
  for c in line {
    if c == '\t' {
      let pad = 8 - width % 8
      for _ in 0..<pad {
        buf.write_string(" ")
      }
      width = width + pad
    } else {
      buf.write_string(c.to_string())
      width = width + 1
    }
  }
  buf.to_string()
}

///|
/// 计算一行前导空格数。
pub fn count_indent(line : String) -> Int32 {
  let mut i = 0
  while i < line.length() && line.at(i) == 0x20 {
    i = i + 1
  }
  i
}

///|
/// F1.4 最小公共缩进剥离 + F1.5 空行归一：生成缩进感知的行数组。
pub fn preprocess(source : String) -> Array[SrcLine] {
  let texts = normalize_lines(source)
  // F1.4：全文非空行的最小公共缩进
  let mut common = -1
  for t in texts {
    if !t.is_empty() {
      let ind = count_indent(t)
      if common < 0 || ind < common {
        common = ind
      }
    }
  }
  let cut = if common < 0 { 0 } else { common }
  let out : Array[SrcLine] = []
  for t in texts {
    if t.is_empty() {
      out.push({ indent: 0, text: "", })
    } else {
      let ind = count_indent(t) - cut
      let body = sub_from(t, ind + cut)
      out.push({ indent: ind, text: body, })
    }
  }
  out
}

///|
/// 把一段行整体左移 n 列（构造子块输入时使用）。
pub fn dedent_lines(lines : Array[SrcLine], n : Int32) -> Array[SrcLine] {
  let out : Array[SrcLine] = []
  for l in lines {
    if l.is_blank() {
      out.push({ indent: 0, text: "", })
    } else {
      let ind = if l.indent > n { l.indent - n } else { 0 }
      let text = l.text
      // 行内容已剥离缩进，多余缩进保留为前导空格
      out.push({ indent: ind, text, })
    }
  }
  out
}
