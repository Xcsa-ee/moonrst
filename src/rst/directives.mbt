///|
/// F3.2 指令注册与分派：已知指令走实现，未知指令产生 system_message。
fn parse_directive(
  p : Parser,
  name : String,
  arg : String,
  body : Array[SrcLine],
) -> RstBlock {
  // F3.10 选项校验：未知选项 → system_message
  match allowed_options(name) {
    None => ()
    Some(allowed) => {
      let (opts0, _) = split_options(body)
      for (k, _) in opts0 {
        if !allowed.contains(k) {
          p.msgs.push(
            "Error in \"" +
            name +
            "\" directive: unknown option: \"" +
            k +
            "\".",
          )
        }
      }
    }
  }
  match name {
    "note"
    | "attention"
    | "caution"
    | "danger"
    | "error"
    | "hint"
    | "important"
    | "tip"
    | "warning" => {
      let (opts, content) = split_options(body)
      let blocks = parse_sequence(p.sub(content), None)
      // 指令参数即首段正文（.. note:: 内容）
      if !trim_start(arg).is_empty() {
        blocks.insert(
          0,
          RstBlock::Paragraph(parse_inline(trim_start(arg), p.msgs), None),
        )
      }
      let classes = class_list(opts)
      RstBlock::Admonition(name, [Text(capitalize(name))], blocks, classes)
    }
    "admonition" => {
      let (opts, content) = split_options(body)
      let blocks = parse_sequence(p.sub(content), None)
      RstBlock::Admonition(
        "admonition",
        parse_inline(trim_start(arg), p.msgs),
        blocks,
        class_list(opts),
      )
    }
    "image" => {
      let (opts, _) = split_options(body)
      RstBlock::Image(image_from_opts(arg, opts))
    }
    "figure" => parse_figure(p, arg, body)
    "code" | "code-block" => {
      let (_, content) = split_options(body)
      let lang = trim_start(arg)
      let classes = if lang.is_empty() { ["code"] } else { ["code", lang] }
      RstBlock::LiteralBlock(join_raw(content), classes)
    }
    "parsed-literal" => {
      let (_, content) = split_options(body)
      let lines : Array[Array[Inline]] = []
      let mut started = false
      for l in content {
        if !started && l.is_blank() {
          continue
        }
        started = true
        lines.push(parse_inline(l.text, p.msgs))
      }
      while lines.length() > 0 &&
            ({
              let last = lines[lines.length() - 1]
              last.length() == 0
            }) {
        let _ = lines.pop()
      }
      RstBlock::ParsedLiteral(lines)
    }
    "math" => {
      let (_, content) = split_options(body)
      let text = if trim_start(arg).is_empty() {
        join_raw(content)
      } else {
        trim_start(arg)
      }
      RstBlock::Container([RstBlock::LiteralBlock(text, ["math"])], ["math"])
    }
    "rubric" => RstBlock::Rubric(parse_inline(trim_start(arg), p.msgs))
    "topic" | "sidebar" => {
      let (_, content) = split_options(body)
      let blocks = parse_sequence(p.sub(content), None)
      let title = parse_inline(trim_start(arg), p.msgs)
      if name == "topic" {
        RstBlock::Topic(title, blocks)
      } else {
        RstBlock::Sidebar(title, blocks)
      }
    }
    "epigraph" | "pull-quote" | "highlights" => {
      let (_, content) = split_options(body)
      let blocks = parse_sequence(p.sub(content), None)
      RstBlock::BlockQuote(blocks, [name])
    }
    "container" => {
      let (opts, content) = split_options(body)
      let blocks = parse_sequence(p.sub(content), None)
      // 参数中的类名 + :class: 选项都作为容器类
      let classes : Array[String] = []
      for w in trim_start(arg).split(" ") {
        let t = w.to_owned()
        if !t.is_empty() {
          classes.push(t)
        }
      }
      for c in class_list(opts) {
        classes.push(c)
      }
      RstBlock::Container(blocks, classes)
    }
    "compound" => {
      let (_, content) = split_options(body)
      RstBlock::Compound(parse_sequence(p.sub(content), None))
    }
    "contents" => {
      let (opts, _) = split_options(body)
      let depth = int_option(opts, "depth", 0)
      let lo = bool_option(opts, "local")
      let title = trim_start(arg)
      p.contents.push({ depth, local_only: lo, title, })
      RstBlock::ContentsPlaceholder(depth, lo, title)
    }
    "sectnum" => {
      let (opts, _) = split_options(body)
      let spec : SectnumSpec = {
        prefix: option_value(opts, "prefix").unwrap_or(""),
        suffix: option_value(opts, "suffix").unwrap_or(""),
        depth: int_option(opts, "depth", 0),
      }
      p.sectnum.push(spec)
      RstBlock::SectnumPlaceholder(spec.depth, spec.prefix, spec.suffix)
    }
    "table" => {
      let (_, content) = split_options(body)
      // 内容即网格/简单表正文：先剥离内容缩进再解析
      let mut min_indent = -1
      for l in content {
        if !l.is_blank() && (min_indent < 0 || l.indent < min_indent) {
          min_indent = l.indent
        }
      }
      let base = if min_indent > 0 { min_indent } else { 0 }
      let saved = p.sub(dedent_lines(content, base))
      saved.skip_blanks()
      let node = parse_grid_table(saved)
      let caption = if trim_start(arg).is_empty() {
        node.caption
      } else {
        Some(parse_inline(trim_start(arg), p.msgs))
      }
      RstBlock::Table({ caption, head: node.head, body: node.body, })
    }
    "csv-table" => parse_csv_table(p, arg, body)
    "list-table" => parse_list_table(p, arg, body)
    "replace" =>
      // 独立使用无意义：保留文本为段落
      RstBlock::Paragraph(parse_inline(trim_start(arg), p.msgs), None)
    "target-notes" => {
      // F5.6：把"被引用过的外部目标"在文档末尾转成脚注列表。
      // 真正的节点在变换期由 apply_target_notes 生成，这里只置标记。
      if p.target_notes.is_empty() {
        p.target_notes.push(true)
      }
      RstBlock::TargetNotesPlaceholder
    }
    "raw" => {
      let (opts, content) = split_options(body)
      let format = trim_start(arg)
      if format.is_empty() {
        let msg = "Raw directive requires a format argument."
        p.msgs.push(msg)
        RstBlock::SystemMessage(msg)
      } else {
        let text = join_raw(content)
        let has_file = option_value(opts, "file") is Some(_)
        let has_url = option_value(opts, "url") is Some(_)
        if has_file || has_url {
          // F3.7：:file:/:url: 属于文件系统与网络语义，超出本项目边界（见 README 已知不支持项）
          let msg = "Raw directive :file:/:url: options are not supported."
          p.msgs.push(msg)
          RstBlock::Compound([
            RstBlock::SystemMessage(msg),
            RstBlock::RawBlock(format, text),
          ])
        } else {
          RstBlock::RawBlock(format, text)
        }
      }
    }
    _ => {
      let msg = "Unknown directive type \"" + name + "\"."
      p.msgs.push(msg)
      // F3.2：原样保留文本
      let lines : Array[SrcLine] = [
        { indent: 0, text: ".. " + name + ":: " + arg, },
      ]
      for l in body {
        lines.push(l)
      }
      RstBlock::Compound([
        RstBlock::SystemMessage(msg),
        RstBlock::LiteralBlock(join_raw(lines), ["literal-block"]),
      ])
    }
  }
}

///|
/// F3.10 各指令允许的选项名；返回 None 表示未知指令。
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
  RstBlock::Figure(image, caption, legend)
}
