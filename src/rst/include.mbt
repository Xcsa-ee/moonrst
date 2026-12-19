///|
/// B1：受控 include 实现。只读、限定根目录、拒绝绝对路径与 `..` 穿越、
/// 限制文件大小与递归深度；支持常见选项（literal/code/行切片/标记切片）。
fn include_error_block(
  arg : String,
  body : Array[SrcLine],
  msg : String,
  p : Parser,
) -> RstBlock {
  p.msgs.push(msg)
  directive_error_block("include", arg, body, msg)
}

///|
fn apply_include_slice(
  text : String,
  opts : Array[(String, String)],
) -> String? {
  let lines = normalize_lines(text)
  let mut start = 0
  let mut stop = lines.length()
  match option_value(opts, "start-line") {
    Some(v) =>
      match parse_dec(trim_start(v)) {
        Some(n) => if n >= 0 { start = n } else { return None }
        None => return None
      }
    None => ()
  }
  match option_value(opts, "end-line") {
    Some(v) =>
      match parse_dec(trim_start(v)) {
        Some(n) => if n >= 0 { stop = n } else { return None }
        None => return None
      }
    None => ()
  }
  if start > lines.length() {
    start = lines.length()
  }
  if stop > lines.length() {
    stop = lines.length()
  }
  if stop < start {
    stop = start
  }
  let selected : Array[String] = []
  let mut i = start
  while i < stop {
    selected.push(lines[i])
    i = i + 1
  }
  let mut joined = join_lines(selected)
  match option_value(opts, "start-after") {
    Some(marker) =>
      match joined.find(marker) {
        Some(pos) => {
          let mut from = pos + marker.length()
          if from < joined.length() && joined.at(from).to_int() == 10 {
            from = from + 1
          }
          joined = sub_from(joined, from)
        }
        None => return None
      }
    None => ()
  }
  match option_value(opts, "end-before") {
    Some(marker) =>
      match joined.find(marker) {
        Some(pos) => joined = sub(joined, 0, pos)
        None => return None
      }
    None => ()
  }
  Some(joined)
}

///|
fn include_literal_lines(
  text : String,
  opts : Array[(String, String)],
) -> RstBlock {
  let lines : Array[SrcLine] = []
  for l in normalize_lines(text) {
    lines.push({ indent: 0, text: trim_start(l), })
  }
  let classes = class_list(opts)
  let base = if classes.is_empty() {
    ["literal-block"]
  } else {
    let out = classes.copy()
    out.push("literal-block")
    out
  }
  RstBlock::LiteralBlock(join_raw(lines), base)
}

///|
fn parse_include(p : Parser, arg : String, body : Array[SrcLine]) -> RstBlock {
  let (opts, _) = split_options(body)
  let target = trim_start(arg)
  if target.is_empty() {
    return include_error_block(
      arg, body, "Error in \"include\" directive: missing path.", p,
    )
  }
  match option_value(opts, "encoding") {
    Some(enc) =>
      if trim_start(enc) != "utf8" && trim_start(enc) != "utf-8" {
        return include_error_block(
          arg, body, "Error in \"include\" directive: only utf-8 encoding is supported.",
          p,
        )
      }
    None => ()
  }
  match option_value(opts, "parser") {
    Some(pr) =>
      if trim_start(pr) != "rst" && trim_start(pr) != "restructuredtext" {
        return include_error_block(
          arg, body, "Error in \"include\" directive: only the reStructuredText parser is supported.",
          p,
        )
      }
    None => ()
  }
  if p.load.include_depth >= 8 {
    return include_error_block(
      arg, body, "Error in \"include\" directive: maximum include depth exceeded.",
      p,
    )
  }
  match resolve_guarded(p.load, target) {
    None =>
      return include_error_block(
        arg,
        body,
        "Error in \"include\" directive: refusing path outside the document root or containing '..': \"" +
        target +
        "\".",
        p,
      )
    Some((resolved, file_dir)) => {
      let raw = @fs.read_file_to_string(resolved) catch {
        _ =>
          return include_error_block(
            arg,
            body,
            "Error in \"include\" directive: cannot read \"" + target + "\".",
            p,
          )
      }
      if raw.length() > MAX_FILE_CHARS {
        return include_error_block(
          arg,
          body,
          "Error in \"include\" directive: file too large: \"" + target + "\".",
          p,
        )
      }
      let selected = match apply_include_slice(raw, opts) {
        Some(t) => t
        None =>
          return include_error_block(
            arg,
            body,
            "Error in \"include\" directive: invalid line range or missing marker in \"" +
            target +
            "\".",
            p,
          )
      }
      if bool_option(opts, "literal") {
        return include_literal_lines(selected, opts)
      }
      match option_value(opts, "code") {
        Some(lang) => {
          let classes : Array[String] = ["code"]
          let language = trim_start(lang)
          if !language.is_empty() {
            classes.push(language)
          }
          for c in class_list(opts) {
            classes.push(c)
          }
          return RstBlock::LiteralBlock(selected, classes)
        }
        None => ()
      }
      // 默认按 RST 解析；子解析器继承共享状态，当前目录切到被包含文件目录
      let prev_dir = p.load.current_dir
      p.load.current_dir = file_dir
      p.load.include_depth = p.load.include_depth + 1
      let subp = p.sub(preprocess(selected))
      let blocks = parse_sequence(subp, None)
      p.load.include_depth = p.load.include_depth - 1
      p.load.current_dir = prev_dir
      RstBlock::BlockGroup(blocks)
    }
  }
}

///|
fn wrap_raw_class(block : RstBlock, classes : Array[String]) -> RstBlock {
  if classes.is_empty() {
    block
  } else {
    RstBlock::Classed(classes, block)
  }
}

///|
/// B3/B4：raw 指令的 :file: / :url: 受控读取。
fn parse_raw_directive(
  p : Parser,
  arg : String,
  body : Array[SrcLine],
) -> RstBlock {
  let (opts, content) = split_options(body)
  let format = trim_start(arg)
  if format.is_empty() {
    let msg = "Raw directive requires a format argument."
    p.msgs.push(msg)
    return RstBlock::SystemMessage(msg)
  }
  let class_opts = class_list(opts)
  let file_opt = option_value(opts, "file")
  let url_opt = option_value(opts, "url")
  match (file_opt, url_opt) {
    (Some(_), Some(_)) => {
      let msg = "Error in \"raw\" directive: \"file\" and \"url\" options are mutually exclusive."
      p.msgs.push(msg)
      directive_error_block("raw", arg, body, msg)
    }
    (Some(path), None) =>
      match read_guarded(p.load, path) {
        None => {
          let msg = "Error in \"raw\" directive: cannot read guarded file \"" +
            trim_start(path) +
            "\"."
          p.msgs.push(msg)
          directive_error_block("raw", arg, body, msg)
        }
        Some(text) =>
          wrap_raw_class(RstBlock::RawBlock(format, text), class_opts)
      }
    (None, Some(url)) => {
      if !url_allowed(url) {
        let msg = "Error in \"raw\" directive: URL rejected by scheme guard \"" +
          trim_start(url) +
          "\"."
        p.msgs.push(msg)
        return directive_error_block("raw", arg, body, msg)
      }
      match fetch_guarded(p.load, url) {
        None => {
          let msg = "Error in \"raw\" directive: cannot fetch URL \"" +
            trim_start(url) +
            "\" (no host-injected fetcher, rejected URL, or fetch failed)."
          p.msgs.push(msg)
          directive_error_block("raw", arg, body, msg)
        }
        Some(text) =>
          wrap_raw_class(RstBlock::RawBlock(format, text), class_opts)
      }
    }
    (None, None) =>
      wrap_raw_class(RstBlock::RawBlock(format, join_raw(content)), class_opts)
  }
}
