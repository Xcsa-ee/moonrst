///|
/// 对外入口：解析 reStructuredText 源码为文档树。
pub fn parse(source : String) -> Document {
  parse_with(source)
}

///|
/// 带宿主选项的解析入口（B1 include / B3 raw file / B4 raw url / B5 date）。
pub fn parse_with(
  source : String,
  base_dir~ : String = "",
  clock~ : (() -> DateTime)? = None,
  url_fetcher~ : ((String) -> String?)? = None,
) -> Document {
  reset_roles()
  let lines = preprocess(source)
  let p = Parser::new(lines, LoadCtx::new(base_dir, clock, url_fetcher))
  let raw_body = parse_sequence(p, None)
  // P2-5：文档结束时仍有挂起的 class，说明后面没有可作用的元素
  if p.pending_classes.length() > 0 {
    let msg = "No suitable element following \"class\" directive"
    p.msgs.push(msg)
    raw_body.push(RstBlock::SystemMessage(msg))
    p.pending_classes.clear()
  }
  let (promoted, subtitle, body0) = promote_title(raw_body)
  let body = promote_docinfo(body0)
  // P2-5：`.. title::` 只在没有提升标题时生效（对齐 docutils：节标题优先）
  let title_promoted = promoted is Some(_)
  let title = match promoted {
    Some(_) => promoted
    None => p.doc_title
  }
  let ctx = TransformCtx::new(p.targets, p.anon_uris, p.substs, p.foots, p.msgs)
  for pair in compute_labels(p.foots) {
    ctx.labels.push(pair)
  }
  let mut blocks = transform_blocks(body, ctx)
  if !p.target_notes.is_empty() {
    let note_classes = if p.target_notes[0].length() > 0 {
      p.target_notes[0]
    } else {
      []
    }
    blocks = apply_target_notes(blocks, ctx, p.targets, note_classes)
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
    if p.contents.length() > 0 {
      p.contents[0].backlinks
    } else {
      "entry"
    },
    if p.sectnum.length() > 0 {
      Some(p.sectnum[0])
    } else {
      None
    },
  )
  blocks = attach_targets(blocks)
  {
    title,
    title_promoted,
    meta_title: p.doc_title,
    subtitle,
    body: blocks,
    header: p.header,
    footer: p.footer,
    meta: p.meta,
    meta_blocks: p.meta_blocks,
    messages: p.msgs,
  }
}

///|
/// 文档标题提升：首个节为唯一顶层节时提升为 title，子节层级整体上移。
/// P2-4：若该节的唯一子节紧接标题、前面没有正文，则该子节提升为副标题。
fn promote_title(
  body : Array[RstBlock],
) -> (Array[Inline]?, (String, Array[Inline])?, Array[RstBlock]) {
  if body.length() == 0 {
    return (None, None, body)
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
  // P2-5：目标、注释、诊断出现在节标题之前时不阻断提升（docutils 同样不计入）
  // P2：`.. sectnum::` 的占位块不阻断（docutils 的 pending 属 PreBibliographic）；
  // 但 `.. contents::` 会生成 topic，属于普通节点，仍阻断提升（docutils 同）。
  let mut first = 0
  while first < body.length() {
    match body[first] {
      Target(_, _) | Comment | SystemMessage(_) | SectnumPlaceholder(_, _, _) =>
        first = first + 1
      _ => break
    }
  }
  if first >= body.length() {
    return (None, None, body)
  }
  match body[first] {
    Section(1, _, title, kids) => {
      if top_sections != 1 {
        return (None, None, body)
      }
      // 副标题：唯一子节（层级 2）且节内没有其他内容
      let mut subtitle : (String, Array[Inline])? = None
      let mut inner = kids
      if kids.length() == 1 {
        match kids[0] {
          Section(2, sub_id, sub_title, sub_kids) => {
            subtitle = Some((sub_id, sub_title))
            inner = sub_kids
          }
          _ => ()
        }
      }
      let rest : Array[RstBlock] = []
      let mut i = 0
      while i < first {
        rest.push(body[i])
        i = i + 1
      }
      let shifted = shift_levels(inner, 1)
      for s in shifted {
        rest.push(s)
      }
      i = first + 1
      while i < body.length() {
        rest.push(shift_levels([body[i]], 1)[0])
        i = i + 1
      }
      (Some(title), subtitle, rest)
    }
    _ => (None, None, body)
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
/// 行内内容渲染为 HTML 片段（无外层标签）。
fn inlines_html(items : Array[Inline]) -> String {
  let writer = HtmlWriter::new(1)
  writer.render_inlines(items)
  writer.finish()
}

///|
/// meta 标签：属性顺序由指令收集时决定（content 在首位，与 docutils 一致）。
fn render_meta(attrs : Array[(String, String)]) -> String {
  let buf = StringBuilder()
  buf.write_string("<meta")
  for (k, v) in attrs {
    buf.write_string(" " + k + "=\"" + esc_attr(v) + "\"")
  }
  buf.write_string(" />")
  buf.to_string()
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
  // B9：`.. title::` 写入 `<title>` 并优先于节标题；否则用提升的节标题
  let doc_title = match doc.meta_title {
    Some(t) => inline_text(t)
    None =>
      if doc.title_promoted {
        match doc.title {
          Some(t) => inline_text(t)
          None => ""
        }
      } else {
        ""
      }
  }
  let buf = StringBuilder()
  buf.write_string(
    "<!DOCTYPE html>\n<html>\n<head>\n<meta charset=\"utf-8\" />\n",
  )
  // docutils 把"正文之前"的每个 meta 块依次插到 head 最前，因此块间逆序；
  // 块内字段保持源码顺序。正文块之后的 meta 按源码顺序追加。
  let mut bi = doc.meta_blocks.length()
  while bi > 0 {
    bi = bi - 1
    let (s, e) = doc.meta_blocks[bi]
    let mut k = s
    while k < e {
      buf.write_string(render_meta(doc.meta[k]))
      buf.write_string("\n")
      k = k + 1
    }
  }
  let mut mj = 0
  if doc.meta_blocks.length() > 0 {
    mj = doc.meta_blocks[doc.meta_blocks.length() - 1].1
  }
  while mj < doc.meta.length() {
    buf.write_string(render_meta(doc.meta[mj]))
    buf.write_string("\n")
    mj = mj + 1
  }
  buf.write_string("<title>")
  buf.write_string(esc(doc_title))
  buf.write_string("</title>\n</head>\n<body>\n")
  // P2-5：页眉在 main 之前、页脚在 main 之后（对齐 docutils html5）
  if doc.header.length() > 0 {
    buf.write_string("<header>\n")
    for para in doc.header {
      buf.write_string("<p>" + inlines_html(para) + "</p>\n")
    }
    buf.write_string("</header>\n")
  }
  buf.write_string("<main>\n")
  // P2-4：标题与副标题属于文档头，只在 standalone 中渲染
  // P0-1：只有从节标题提升来的标题才占 <h1 class="title">，`.. title::` 只进 <title>
  if doc.title_promoted {
    match doc.title {
      Some(t) => {
        buf.write_string("<h1 class=\"title\">")
        buf.write_string(inlines_html(t))
        buf.write_string("</h1>\n")
      }
      None => ()
    }
  }
  match doc.subtitle {
    Some((id, sub)) => {
      buf.write_string("<p class=\"subtitle\" id=\"" + esc_attr(id) + "\">")
      buf.write_string(inlines_html(sub))
      buf.write_string("</p>\n")
    }
    None => ()
  }
  buf.write_string(inner)
  buf.write_string("</main>\n")
  if doc.footer.length() > 0 {
    buf.write_string("<footer>\n")
    for para in doc.footer {
      buf.write_string("<p>" + inlines_html(para) + "</p>\n")
    }
    buf.write_string("</footer>\n")
  }
  buf.write_string("</body>\n</html>\n")
  buf.to_string()
}

///|
/// 便捷入口：源码 → HTML。
pub fn to_html(source : String, standalone~ : Bool = true) -> String {
  render_document(parse(source), standalone~)
}

///|
/// 带宿主选项的便捷入口。
pub fn to_html_with(
  source : String,
  standalone~ : Bool = true,
  base_dir~ : String = "",
  clock~ : (() -> DateTime)? = None,
  url_fetcher~ : ((String) -> String?)? = None,
) -> String {
  render_document(
    parse_with(source, base_dir~, clock~, url_fetcher~),
    standalone~,
  )
}
