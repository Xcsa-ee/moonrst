///|
/// 对外入口：解析 reStructuredText 源码为文档树。
pub fn parse(source : String) -> Document {
  let lines = preprocess(source)
  let p = Parser::new(lines)
  let raw_body = parse_sequence(p, None)
  let (title, body) = promote_title(raw_body)
  let ctx = TransformCtx::new(p.targets, p.anon_uris, p.substs, p.foots, p.msgs)
  for pair in compute_labels(p.foots) {
    ctx.labels.push(pair)
  }
  let mut blocks = transform_blocks(body, ctx)
  if !p.target_notes.is_empty() {
    blocks = apply_target_notes(blocks, ctx, p.targets)
  }
  blocks = relabel_footnotes(blocks, ctx)
  blocks = apply_placeholders(
    blocks,
    p.contents.length() > 0,
    if p.contents.length() > 0 {
      p.contents[0].depth
    } else {
      0
    },
    if p.contents.length() > 0 {
      p.contents[0].title
    } else {
      "Contents"
    },
    if p.sectnum.length() > 0 {
      Some(p.sectnum[0])
    } else {
      None
    },
  )
  blocks = attach_targets(blocks)
  { title, body: blocks, messages: p.msgs, }
}

///|
/// 文档标题提升：首个节为唯一顶层节时提升为 title，子节层级整体上移。
fn promote_title(body : Array[RstBlock]) -> (Array[Inline]?, Array[RstBlock]) {
  if body.length() == 0 {
    return (None, body)
  }
  let mut top_sections = 0
  for b in body {
    match b {
      Section(level, _, _, _) =>
        if level == 1 {
          top_sections = top_sections + 1
        }
      _ => ()
    }
  }
  match body[0] {
    Section(1, _, title, kids) => {
      if top_sections != 1 {
        return (None, body)
      }
      let rest : Array[RstBlock] = []
      let shifted = shift_levels(kids, 1)
      for s in shifted {
        rest.push(s)
      }
      let mut i = 1
      while i < body.length() {
        rest.push(shift_levels([body[i]], 1)[0])
        i = i + 1
      }
      (Some(title), rest)
    }
    _ => (None, body)
  }
}

///|
fn shift_levels(blocks : Array[RstBlock], delta : Int32) -> Array[RstBlock] {
  let out : Array[RstBlock] = []
  for b in blocks {
    match b {
      Section(level, id, title, kids) => {
        let new_level = if level > delta { level - delta } else { 1 }
        out.push(Section(new_level, id, title, shift_levels(kids, delta)))
      }
      other => out.push(other)
    }
  }
  out
}

///|
/// 内部目标（无 URI）挂到紧随其后的段落上，对齐 docutils 的 id 归属。
fn attach_targets(blocks : Array[RstBlock]) -> Array[RstBlock] {
  let out : Array[RstBlock] = []
  let mut i = 0
  while i < blocks.length() {
    match blocks[i] {
      Target(id, None) => {
        if i + 1 < blocks.length() {
          match blocks[i + 1] {
            Paragraph(inlines, None) => {
              out.push(Paragraph(inlines, Some(id)))
              i = i + 2
              continue
            }
            _ => ()
          }
        }
        out.push(blocks[i])
      }
      other => out.push(other)
    }
    i = i + 1
  }
  out
}

///|
/// F6.3：standalone 输出完整文档，否则只输出 body 片段。
pub fn render_document(doc : Document, standalone~ : Bool = true) -> String {
  // docutils html5 writer：顶层小节恒为 h2，文档标题不参与标题层级
  let writer = HtmlWriter::new(1)
  writer.render_blocks(doc.body)
  let inner = writer.finish()
  if !standalone {
    return inner
  }
  let doc_title = match doc.title {
    Some(t) => inline_text(t)
    None => ""
  }
  let buf = StringBuilder()
  buf.write_string(
    "<!DOCTYPE html>\n<html>\n<head>\n<meta charset=\"utf-8\" />\n<title>",
  )
  buf.write_string(esc(doc_title))
  buf.write_string("</title>\n</head>\n<body>\n<main>\n")
  buf.write_string(inner)
  buf.write_string("</main>\n</body>\n</html>\n")
  buf.to_string()
}

///|
/// 便捷入口：源码 → HTML。
pub fn to_html(source : String, standalone~ : Bool = true) -> String {
  render_document(parse(source), standalone~)
}
