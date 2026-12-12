///|
/// F3.2 指令注册与分派：已知指令走实现，未知指令产生 system_message。
fn parse_directive(
  p : Parser,
  name : String,
  arg : String,
  body : Array[SrcLine],
) -> RstBlock {
  // F3.10 选项校验：未知选项 → system_message
  let (opts_all, _) = split_options(body)
  let allows_name = match allowed_options(name) {
    Some(allowed) => allowed.contains("name")
    None => false
  }
  match allowed_options(name) {
    None => ()
    Some(allowed) =>
      // meta 的字段名本身就是任意 meta 名，不做选项白名单校验（docutils 同）
      if name != "meta" {
        for (k, _) in opts_all {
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
  let block = match name {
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
    "code" | "code-block" => parse_code_directive(arg, body)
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
      // P2：`:backlinks:` 取值校验（渲染层不实现 toc-backref，见允许差异第 1/2 条）
      match option_value(opts, "backlinks") {
        Some(v) =>
          if v != "top" && v != "entry" && v != "none" {
            p.msgs.push(
              "Error in \"contents\" directive: \"backlinks\" must be one of \"top\", \"entry\", or \"none\".",
            )
          }
        None => ()
      }
      p.contents.push({ depth, local_only: lo, title, })
      RstBlock::ContentsPlaceholder(depth, lo, title, class_list(opts))
    }
    "sectnum" => {
      let (opts, _) = split_options(body)
      let spec : SectnumSpec = {
        prefix: option_value(opts, "prefix").unwrap_or(""),
        suffix: option_value(opts, "suffix").unwrap_or(""),
        depth: int_option(opts, "depth", 0),
        start: int_option(opts, "start", 1),
      }
      p.sectnum.push(spec)
      RstBlock::SectnumPlaceholder(spec.depth, spec.prefix, spec.suffix)
    }
    "table" => {
      let (opts, content) = split_options(body)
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
      let res = parse_grid_table(saved)
      match res.error {
        Some(msg) => {
          p.msgs.push(msg)
          directive_error_block("table", arg, body, msg)
        }
        None => {
          let node = res.node
          let caption = if trim_start(arg).is_empty() {
            node.caption
          } else {
            Some(parse_inline(trim_start(arg), p.msgs))
          }
          RstBlock::Table({
            caption,
            head: node.head,
            body: node.body,
            widths: col_widths(opts),
            align: table_align(opts),
            width: table_width(opts),
          })
        }
      }
    }
    "csv-table" => parse_csv_table(p, arg, body)
    "list-table" => parse_list_table(p, arg, body)
    // 阻断项 2（方案 b）：include 是唯一缺失的标准指令。
    // 不做文件系统语义，但也不退化成「未知指令」——用专用诊断说明缺口。
    "include" => {
      let msg = "Error in \"include\" directive: include is not implemented in this release; it is the only missing standard directive (see tests/allowed-differences.md B1)."
      p.msgs.push(msg)
      directive_error_block("include", arg, body, msg)
    }
    // P2-5：给下一个元素加 class（累积到挂起表，由 parse_block_into 消费）
    "class" => {
      for c in trim_start(arg).split(" ") {
        let name = c.to_owned()
        if !name.is_empty() && !p.pending_classes.contains(name) {
          p.pending_classes.push(name)
        }
      }
      RstBlock::Comment
    }
    // P2-5：文档级页眉/页脚，片段输出里不出现
    "header" => {
      if !trim_start(arg).is_empty() {
        p.header.push(parse_inline(trim_start(arg), p.msgs))
      }
      RstBlock::Comment
    }
    "footer" => {
      if !trim_start(arg).is_empty() {
        p.footer.push(parse_inline(trim_start(arg), p.msgs))
      }
      RstBlock::Comment
    }
    // P2-5：显式设置文档标题（不产生正文节点）
    "title" => {
      let text = trim_start(arg)
      if text.is_empty() {
        let msg = "The \"title\" directive requires an argument."
        p.msgs.push(msg)
        RstBlock::SystemMessage(msg)
      } else {
        p.doc_title = Some(parse_inline(text, p.msgs))
        RstBlock::Comment
      }
    }
    // P2-5：date 只能在替换定义里用，正文里按 docutils 报 Invalid context
    "date" => {
      let msg = "Invalid context: the \"date\" directive can only be used within a substitution definition."
      p.msgs.push(msg)
      let lines : Array[SrcLine] = [{ indent: 0, text: ".. date:: " + arg, }]
      for l in body {
        lines.push(l)
      }
      RstBlock::Compound([
        RstBlock::SystemMessage(msg),
        RstBlock::LiteralBlock(join_raw(lines), ["literal-block"]),
      ])
    }
    // P1-4：`.. line-block::`（与 `| line` 行块语法是两回事）
    "line-block" => {
      // body 首尾的空行只是指令与正文的分隔，不参与渲染；内部空行渲染成 <br />
      let texts : Array[String] = []
      for l in body {
        texts.push(trim_start(l.text))
      }
      let mut start = 0
      while start < texts.length() && texts[start].is_empty() {
        start = start + 1
      }
      let mut stop = texts.length()
      while stop > start && texts[stop - 1].is_empty() {
        stop = stop - 1
      }
      let items : Array[LineItem] = []
      for i in start..<stop {
        let text = texts[i]
        items.push({
          text: if text.is_empty() {
            []
          } else {
            parse_inline(text, p.msgs)
          },
          children: [],
        })
      }
      if items.is_empty() {
        RstBlock::Comment
      } else {
        RstBlock::LineBlock(items)
      }
    }
    // P1-4：默认解释文本角色
    "default-role" => {
      let name = trim_start(arg)
      if name.is_empty() {
        default_role.val = ""
        RstBlock::Comment
      } else if !role_known(name) {
        let msg = "Unknown interpreted text role \"" + name + "\"."
        p.msgs.push(msg)
        RstBlock::SystemMessage(msg)
      } else {
        default_role.val = name
        RstBlock::Comment
      }
    }
    // P1-4：自定义角色 `.. role:: name(base)`，选项里的 :class: 挂到元素自身
    "role" => {
      let (opts, _) = split_options(body)
      let spec = trim_start(arg)
      match parse_role_spec(spec) {
        None => {
          let msg = "The \"role\" directive arguments not valid role names: \"" +
            spec +
            "\"."
          p.msgs.push(msg)
          RstBlock::SystemMessage(msg)
        }
        Some((rname, base)) => {
          let before = p.msgs.length()
          define_role(rname, base, class_list(opts), p.msgs)
          if p.msgs.length() > before {
            RstBlock::SystemMessage(p.msgs[p.msgs.length() - 1])
          } else {
            RstBlock::Comment
          }
        }
      }
    }
    "replace" =>
      // 独立使用无意义：保留文本为段落
      RstBlock::Paragraph(parse_inline(trim_start(arg), p.msgs), None)
    "meta" => parse_meta(p, body)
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
  // P3：`:name:` 为元素指定显式 id（docutils 语义）；同时登记为可解析的目标
  if allows_name && wrappable_name(block) {
    match option_value(opts_all, "name") {
      Some(raw) => {
        let nm = trim_start(raw)
        if !nm.is_empty() {
          let id = unique_id(nm, p.used_ids)
          let key = normalize_name(nm)
          if !key.is_empty() {
            p.targets.push({ name: key, id, uri: None, })
          }
          return RstBlock::Named(id, block)
        }
      }
      None => ()
    }
  }
  block
}

///|
/// P3：`:name:` 只对可见块有效；注释/占位类节点没有可挂锚点的元素。
fn wrappable_name(block : RstBlock) -> Bool {
  match block {
    Comment | SystemMessage(_) | TargetNotesPlaceholder => false
    ContentsPlaceholder(_, _, _, _) | SectnumPlaceholder(_, _, _) => false
    _ => true
  }
}

///|
/// F3.10 各指令允许的选项名；返回 None 表示未知指令。
