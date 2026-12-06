///|
fn allowed_options(name : String) -> Array[String]? {
  let common = ["class", "name"]
  match name {
    "note"
    | "attention"
    | "caution"
    | "danger"
    | "error"
    | "hint"
    | "important"
    | "tip"
    | "warning"
    | "admonition"
    | "topic"
    | "epigraph"
    | "pull-quote"
    | "highlights"
    | "compound"
    | "parsed-literal"
    | "rubric"
    | "math" => Some(common)
    "sidebar" => Some(["class", "name", "subtitle"])
    "image" =>
      Some([
        "alt", "height", "width", "scale", "align", "target", "class", "name",
      ])
    "figure" =>
      Some([
        "alt", "height", "width", "scale", "align", "target", "class", "name", "figwidth",
        "figclass",
      ])
    "code" | "code-block" => Some(["class", "name", "number-lines"])
    "container" => Some(["class", "name"])
    "contents" => Some(["depth", "local", "backlinks", "class", "name"])
    "sectnum" => Some(["depth", "prefix", "suffix", "start", "class", "name"])
    "table" => Some(["class", "name", "align", "widths", "width"])
    "csv-table" =>
      Some([
        "header", "header-rows", "stub-columns", "widths", "class", "name", "align",
        "delim", "quote", "escape",
      ])
    "list-table" =>
      Some(["header-rows", "stub-columns", "widths", "class", "name", "align"])
    "replace" => Some([])
    "class" => Some([])
    "header" | "footer" => Some(["class", "name"])
    "title" | "date" => Some([])
    "line-block" => Some(["class", "name"])
    "default-role" => Some([])
    "role" => Some(["class"])
    "target-notes" => Some(["class", "name"])
    "raw" => Some(["file", "url", "encoding", "class", "name"])
    _ => None
  }
}

///|
fn capitalize(s : String) -> String {
  if s.is_empty() {
    return s
  }
  let head = s[0:1].to_owned().to_upper()
  head + sub_from(s, 1)
}

///|
fn class_list(opts : Array[(String, String)]) -> Array[String] {
  let out : Array[String] = []
  match option_value(opts, "class") {
    None => ()
    Some(v) =>
      for part in v.split(" ") {
        let cls = trim_start(part.to_owned())
        if !cls.is_empty() {
          out.push(cls)
        }
      }
  }
  out
}

///|
fn int_option(
  opts : Array[(String, String)],
  key : String,
  fallback : Int32,
) -> Int32 {
  match option_value(opts, key) {
    None => fallback
    Some(v) =>
      match parse_dec(v) {
        Some(n) => n
        None => fallback
      }
  }
}

///|
fn bool_option(opts : Array[(String, String)], key : String) -> Bool {
  match option_value(opts, key) {
    None => false
    Some(_) => true
  }
}

///|
fn join_raw(lines : Array[SrcLine]) -> String {
  let texts : Array[String] = []
  let mut q = -1
  for l in lines {
    if !l.is_blank() && (q < 0 || l.indent < q) {
      q = l.indent
    }
  }
  let base = if q < 0 { 0 } else { q }
  for l in lines {
    if l.is_blank() {
      texts.push("")
    } else {
      let pad = if l.indent > base { l.indent - base } else { 0 }
      texts.push(" ".repeat(pad) + l.text)
    }
  }
  while texts.length() > 0 && texts[texts.length() - 1].is_empty() {
    let _ = texts.pop()
  }
  while texts.length() > 0 && texts[0].is_empty() {
    let _ = texts.remove(0)
  }
  join_lines(texts)
}

///|
/// F3.6 图：图 + 题注（首段）+ 图例（余下块）
fn parse_figure(p : Parser, arg : String, body : Array[SrcLine]) -> RstBlock {
  let (opts, content) = split_options(body)
  let image = image_from_opts(arg, opts)
  let blocks = parse_sequence(p.sub(content), None)
  let caption : Array[RstBlock] = []
  let legend : Array[RstBlock] = []
  let mut i = 0
  for b in blocks {
    if i == 0 {
      match b {
        Paragraph(_, _) => caption.push(b)
        _ => legend.push(b)
      }
    } else {
      legend.push(b)
    }
    i = i + 1
  }
  RstBlock::Figure(image, caption, legend, option_value(opts, "figwidth"))
}

///|
/// 缺陷2：`:widths: 1 2` → ["33.3%", "66.7%"]（docutils 固定一位小数）。
fn col_widths(opts : Array[(String, String)]) -> Array[String] {
  let out : Array[String] = []
  match option_value(opts, "widths") {
    None => ()
    Some(v) => {
      let nums : Array[Int32] = []
      let mut total = 0
      for part in v.split(" ") {
        let token = trim_start(part.to_owned())
        if token.is_empty() {
          continue
        }
        match parse_dec(token) {
          Some(n) =>
            if n > 0 {
              nums.push(n)
              total = total + n
            }
          None => ()
        }
      }
      if total > 0 && nums.length() > 0 {
        for n in nums {
          let tenths = (n * 1000 + total / 2) / total
          out.push(
            (tenths / 10).to_string() + "." + (tenths % 10).to_string() + "%",
          )
        }
      }
    }
  }
  out
}
