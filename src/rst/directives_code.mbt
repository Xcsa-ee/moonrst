///|
/// `code` / `code-block` 指令：带 `:number-lines: [起始行号]` 时逐行编号，
/// 否则整块按原样输出（首尾空行在编号模式下裁掉，否则会多出一行空行号）。
fn parse_code_directive(arg : String, body : Array[SrcLine]) -> RstBlock {
  let (opts, content) = split_options(body)
  let lang = trim_start(arg)
  let classes = if lang.is_empty() { ["code"] } else { ["code", lang] }
  for c in class_list(opts) {
    classes.push(c)
  }
  match option_value(opts, "number-lines") {
    Some(v) => {
      let start = match parse_dec(trim_start(v)) {
        Some(n) => n
        None => 1
      }
      let lines : Array[String] = []
      let mut from = 0
      let mut to = content.length()
      while from < to && trim_start(content[from].text).is_empty() {
        from = from + 1
      }
      while to > from && trim_start(content[to - 1].text).is_empty() {
        to = to - 1
      }
      for i in from..<to {
        lines.push(content[i].text)
      }
      RstBlock::NumberedCode(classes, lines, start)
    }
    None => RstBlock::LiteralBlock(join_raw(content), classes)
  }
}
