///|
/// 变换上下文（L3）：替换表、目标表、脚注表与运行时计数。
priv struct TransformCtx {
  targets : Array[TargetDef]
  anon_uris : Array[String]
  substs : Array[SubstDef]
  foots : Array[FootDef]
  msgs : Array[String]
  mut anon_index : Int32
  mut auto_ref_index : Int32
  mut sym_ref_index : Int32
  mut fn_ref_count : Int32
  mut cite_ref_count : Int32
  mut subst_depth : Int32
  backlinks : Array[(String, String)]
  labels : Array[(String, String)]
  // F5.6：已被引用过的目标名（归一化后），供 target-notes 使用
  used_targets : Array[String]
}

///|
fn TransformCtx::new(
  targets : Array[TargetDef],
  anon_uris : Array[String],
  substs : Array[SubstDef],
  foots : Array[FootDef],
  msgs : Array[String],
) -> TransformCtx {
  {
    targets,
    anon_uris,
    substs,
    foots,
    msgs,
    anon_index: 0,
    auto_ref_index: 0,
    sym_ref_index: 0,
    fn_ref_count: 0,
    cite_ref_count: 0,
    subst_depth: 0,
    backlinks: [],
    labels: [],
    used_targets: [],
  }
}

///|
/// F5.3 脚注编号：`[#]`/`[#name]` 顺序编号，`[*]` 用符号序列。
fn compute_labels(foots : Array[FootDef]) -> Array[(String, String)] {
  let out : Array[(String, String)] = []
  let symbols = ["*", "†", "‡", "§", "¶", "#", "♠", "♥", "♦", "♣"]
  let mut auto = 0
  let mut sym = 0
  for f in foots {
    let label = if f.kind == Auto || f.kind == AutoNamed {
      auto = auto + 1
      auto.to_string()
    } else if f.kind == Symbol {
      let s = if sym < symbols.length() { symbols[sym] } else { "*" }
      sym = sym + 1
      s
    } else {
      f.label
    }
    out.push((f.id, label))
  }
  out
}

///|
fn lookup_pair(pairs : Array[(String, String)], key : String) -> String? {
  let mut found : String? = None
  for (k, v) in pairs {
    if k == key {
      found = Some(v)
    }
  }
  found
}

///|
/// 递归变换块树：替换展开（F5.1）+ 引用解析（F5.2）+ 脚注编号（F5.3）。
fn transform_blocks(
  blocks : Array[RstBlock],
  ctx : TransformCtx,
) -> Array[RstBlock] {
  let out : Array[RstBlock] = []
  for b in blocks {
    out.push(transform_block(b, ctx))
  }
  out
}

///|
fn transform_block(b : RstBlock, ctx : TransformCtx) -> RstBlock {
  match b {
    Section(level, id, title, kids) =>
      Section(
        level,
        id,
        resolve_inlines(title, ctx),
        transform_blocks(kids, ctx),
      )
    Paragraph(inlines, cls) => Paragraph(resolve_inlines(inlines, ctx), cls)
    Docinfo(fields, simple) => {
      let out : Array[Field] = []
      for f in fields {
        out.push({
          name: resolve_inlines(f.name, ctx),
          body: transform_blocks(f.body, ctx),
        })
      }
      Docinfo(out, simple)
    }
    BlockGroup(kids) => BlockGroup(transform_blocks(kids, ctx))
    // P2-5：class:: 包裹的节点要递归进去
    Classed(classes, inner) => Classed(classes, transform_block(inner, ctx))
    // P3：`:name:` 包裹的节点同样递归
    Named(id, inner) => Named(id, transform_block(inner, ctx))
    BulletList(items, simple) => {
      let out : Array[Array[RstBlock]] = []
      for it in items {
        out.push(transform_blocks(it, ctx))
      }
      BulletList(out, simple)
    }
    EnumList(items, kind, simple) => {
      let out : Array[Array[RstBlock]] = []
      for it in items {
        out.push(transform_blocks(it, ctx))
      }
      EnumList(out, kind, simple)
    }
    DefList(items, simple) => {
      let out : Array[DefItem] = []
      for it in items {
        out.push({
          term: resolve_inlines(it.term, ctx),
          classifier: match it.classifier {
            Some(c) => Some(resolve_inlines(c, ctx))
            None => None
          },
          body: transform_blocks(it.body, ctx),
        })
      }
      DefList(out, simple)
    }
    FieldList(fields, simple) => {
      let out : Array[Field] = []
      for f in fields {
        out.push({
          name: resolve_inlines(f.name, ctx),
          body: transform_blocks(f.body, ctx),
        })
      }
      FieldList(out, simple)
    }
    OptionList(items) => {
      let out : Array[OptionItem] = []
      for it in items {
        out.push({ options: it.options, body: transform_blocks(it.body, ctx), })
      }
      OptionList(out)
    }
    BlockQuote(kids, cls) => BlockQuote(transform_blocks(kids, ctx), cls)
    LineBlock(items) => LineBlock(transform_lines(items, ctx))
    Table(node) =>
      Table({
        caption: match node.caption {
          Some(c) => Some(resolve_inlines(c, ctx))
          None => None
        },
        head: transform_rows(node.head, ctx),
        body: transform_rows(node.body, ctx),
        widths: node.widths,
        align: node.align,
        width: node.width,
      })
    Admonition(kind, title, kids, classes) =>
      Admonition(
        kind,
        resolve_inlines(title, ctx),
        transform_blocks(kids, ctx),
        classes,
      )
    Figure(img, caption, legend, figwidth) =>
      Figure(
        img,
        transform_blocks(caption, ctx),
        transform_blocks(legend, ctx),
        figwidth,
      )
    Topic(title, kids) =>
      Topic(resolve_inlines(title, ctx), transform_blocks(kids, ctx))
    Sidebar(title, sub, kids) =>
      Sidebar(
        resolve_inlines(title, ctx),
        match sub {
          Some(s) => Some(resolve_inlines(s, ctx))
          None => None
        },
        transform_blocks(kids, ctx),
      )
    Rubric(inlines) => Rubric(resolve_inlines(inlines, ctx))
    Container(kids, classes) => Container(transform_blocks(kids, ctx), classes)
    Compound(kids) => Compound(transform_blocks(kids, ctx))
    Footnote(id, label, backref, kids) =>
      Footnote(id, label, backref, transform_blocks(kids, ctx))
    Citation(id, label, backref, kids) =>
      Citation(id, label, backref, transform_blocks(kids, ctx))
    other => other
  }
}

///|
fn transform_rows(
  rows : Array[TableRow],
  ctx : TransformCtx,
) -> Array[TableRow] {
  let out : Array[TableRow] = []
  for row in rows {
    let cells : Array[TableCell] = []
    for cell in row.cells {
      cells.push({
        colspan: cell.colspan,
        rowspan: cell.rowspan,
        is_head: cell.is_head,
        is_stub: cell.is_stub,
        body: transform_blocks(cell.body, ctx),
      })
    }
    out.push({ cells, })
  }
  out
}

///|
fn transform_lines(
  items : Array[LineItem],
  ctx : TransformCtx,
) -> Array[LineItem] {
  let out : Array[LineItem] = []
  for it in items {
    out.push({
      text: resolve_inlines(it.text, ctx),
      children: transform_lines(it.children, ctx),
    })
  }
  out
}

///|
/// 行内变换主函数。
fn resolve_inlines(items : Array[Inline], ctx : TransformCtx) -> Array[Inline] {
  let out : Array[Inline] = []
  for it in items {
    resolve_inline(it, ctx, out)
  }
  out
}

///|
fn resolve_inline(it : Inline, ctx : TransformCtx, out : Array[Inline]) -> Unit {
  match it {
    Text(_)
    | Literal(_)
    | TitleRef(_)
    | Code(_)
    | MathText(_)
    | Raw(_)
    | Subscript(_)
    | Superscript(_)
    | Abbrev(_, _)
    | Problematic(_, _)
    | ImageInline(_)
    | SectNum(_) => out.push(it)
    RoleEl(_, _, _) => out.push(it)
    Emph(kids) => out.push(Emph(resolve_inlines(kids, ctx)))
    Strong(kids) => out.push(Strong(resolve_inlines(kids, ctx)))
    Ref(_, _) | FnRef(_, _, _) | CiteRef(_, _, _) => out.push(it)
    TocBackref(href, kids) =>
      out.push(TocBackref(href, resolve_inlines(kids, ctx)))
    ClassedInline(classes, inner) => {
      let tmp : Array[Inline] = []
      resolve_inline(inner, ctx, tmp)
      match tmp {
        [one] => out.push(ClassedInline(classes, one))
        _ =>
          for x in tmp {
            out.push(x)
          }
      }
    }
    NamedRef(kids, name) => out.push(resolve_named(kids, name, ctx))
    AnonRef(kids) => out.push(resolve_anon(kids, ctx))
    UriRef(kids, uri) => out.push(Ref(resolve_inlines(kids, ctx), uri))
    SubstRef(name) => expand_substitution(name, ctx, out)
    FootRef(label, kind, name) => resolve_foot(label, kind, name, ctx, out)
  }
}

///|
/// F5.1 替换展开：replace 文本再次行内解析，image 直接成图。
fn expand_substitution(
  name : String,
  ctx : TransformCtx,
  out : Array[Inline],
) -> Unit {
  let key = normalize_name(name)
  let mut found : SubstValue? = None
  for d in ctx.substs {
    if d.name == key {
      found = Some(d.value)
    }
  }
  if ctx.subst_depth > 8 {
    ctx.msgs.push("Circular substitution definition for \"" + name + "\".")
    out.push(Problematic("|" + name + "|", "Circular substitution"))
    return
  }
  match found {
    None => {
      ctx.msgs.push("Undefined substitution referenced: \"" + name + "\".")
      out.push(Problematic("|" + name + "|", "Undefined substitution"))
    }
    Some(SubText(text)) => {
      ctx.subst_depth = ctx.subst_depth + 1
      let kids = parse_inline(text, ctx.msgs)
      for k in resolve_inlines(kids, ctx) {
        out.push(k)
      }
      ctx.subst_depth = ctx.subst_depth - 1
    }
    Some(SubImage(img)) => out.push(ImageInline(img))
  }
}

///|
/// P0-1 间接目标：`.. _a: b_` 里的 URI 若指向另一个目标名，继续解析。
/// depth 为跳数上限，防止 `a_ → b_ → a_` 之类循环引用。
fn deref_uri(uri : String, ctx : TransformCtx, depth : Int32) -> String {
  if depth >= 8 || uri.length() < 2 {
    return uri
  }
  if uri.at(uri.length() - 1).to_int() != 95 {
    return uri
  }
  let name = normalize_name(sub(uri, 0, uri.length() - 1))
  for t in ctx.targets {
    if t.name == name {
      match t.uri {
        Some(next) => return deref_uri(next, ctx, depth + 1)
        None => return "#" + t.id
      }
    }
  }
  uri
}

///|
/// F5.2 命名引用解析。
fn resolve_named(
  kids : Array[Inline],
  name : String,
  ctx : TransformCtx,
) -> Inline {
  let key = normalize_name(name)
  for t in ctx.targets {
    if t.name == key {
      // F5.6：记录被引用过的目标，供 target-notes 收集
      ctx.used_targets.push(key)
      match t.uri {
        Some(uri) =>
          return Ref(resolve_inlines(kids, ctx), deref_uri(uri, ctx, 0))
        None => return Ref(resolve_inlines(kids, ctx), "#" + t.id)
      }
    }
  }
  ctx.msgs.push("Unknown target name: \"" + name + "\".")
  match kids {
    [Text(label)] => Text(label + "_")
    _ => Text(name + "_")
  }
}

///|
/// F5.2 匿名引用：按出现顺序与匿名目标 FIFO 配对。
fn resolve_anon(kids : Array[Inline], ctx : TransformCtx) -> Inline {
  if ctx.anon_index < ctx.anon_uris.length() {
    let uri = ctx.anon_uris[ctx.anon_index]
    ctx.anon_index = ctx.anon_index + 1
    Ref(resolve_inlines(kids, ctx), uri)
  } else {
    ctx.msgs.push("Anonymous hyperlink mismatch: reference without target.")
    Problematic(inline_text(kids) + "__", "Anonymous hyperlink mismatch")
  }
}

///|
/// F5.3 脚注/引文引用绑定。
