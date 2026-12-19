///|
fn resolve_foot(
  label : String,
  kind : FootKind,
  name : String,
  ctx : TransformCtx,
  out : Array[Inline],
) -> Unit {
  match kind {
    Numeric => {
      for f in ctx.foots {
        if f.kind == Numeric && f.label == label {
          emit_fn_ref(f.id, label, ctx, out)
          return
        }
      }
      unresolved_foot(label, ctx, out)
    }
    Auto => {
      let autos : Array[FootDef] = []
      for f in ctx.foots {
        if f.kind == Auto || f.kind == AutoNamed {
          autos.push(f)
        }
      }
      if ctx.auto_ref_index < autos.length() {
        let f = autos[ctx.auto_ref_index]
        ctx.auto_ref_index = ctx.auto_ref_index + 1
        let shown = lookup_pair(ctx.labels, f.id).unwrap_or(f.label)
        emit_fn_ref(f.id, shown, ctx, out)
      } else {
        unresolved_foot(label, ctx, out)
      }
    }
    Symbol => {
      let syms : Array[FootDef] = []
      for f in ctx.foots {
        if f.kind == Symbol {
          syms.push(f)
        }
      }
      if ctx.sym_ref_index < syms.length() {
        let f = syms[ctx.sym_ref_index]
        ctx.sym_ref_index = ctx.sym_ref_index + 1
        let shown = lookup_pair(ctx.labels, f.id).unwrap_or("*")
        emit_fn_ref(f.id, shown, ctx, out)
      } else {
        unresolved_foot(label, ctx, out)
      }
    }
    AutoNamed => {
      for f in ctx.foots {
        if f.kind == AutoNamed && f.name == name {
          let shown = lookup_pair(ctx.labels, f.id).unwrap_or(f.label)
          emit_fn_ref(f.id, shown, ctx, out)
          return
        }
      }
      unresolved_foot(label, ctx, out)
    }
    Citation => {
      for f in ctx.foots {
        if f.kind == Citation && f.name == name {
          ctx.cite_ref_count = ctx.cite_ref_count + 1
          let ref_id = "citation-reference-" + ctx.cite_ref_count.to_string()
          record_backlink(ctx, f.id, ref_id)
          out.push(CiteRef("#" + f.id, f.label, ref_id))
          return
        }
      }
      ctx.msgs.push("Unknown target name: \"" + label + "\".")
      out.push(Text("[" + label + "]_"))
    }
  }
}

///|
fn unresolved_foot(
  label : String,
  ctx : TransformCtx,
  out : Array[Inline],
) -> Unit {
  ctx.msgs.push("Unknown target name: \"" + label + "\".")
  out.push(Text("[" + label + "]_"))
}

///|
fn emit_fn_ref(
  foot_id : String,
  shown : String,
  ctx : TransformCtx,
  out : Array[Inline],
) -> Unit {
  ctx.fn_ref_count = ctx.fn_ref_count + 1
  let ref_id = "footnote-reference-" + ctx.fn_ref_count.to_string()
  record_backlink(ctx, foot_id, ref_id)
  out.push(FnRef("#" + foot_id, shown, ref_id))
}

///|
fn record_backlink(
  ctx : TransformCtx,
  foot_id : String,
  ref_id : String,
) -> Unit {
  if lookup_pair(ctx.backlinks, foot_id) is None {
    ctx.backlinks.push((foot_id, ref_id))
  }
}

///|
/// 用显示标签与回链 id 重建脚注节点。
fn relabel_footnotes(
  blocks : Array[RstBlock],
  ctx : TransformCtx,
) -> Array[RstBlock] {
  let out : Array[RstBlock] = []
  for b in blocks {
    let node = match b {
      Footnote(id, label, _, kids) => {
        let shown = lookup_pair(ctx.labels, id).unwrap_or(label)
        Footnote(
          id,
          shown,
          lookup_pair(ctx.backlinks, id),
          relabel_footnotes(kids, ctx),
        )
      }
      Citation(id, label, _, kids) =>
        Citation(id, label, lookup_pair(ctx.backlinks, id), kids)
      Section(level, id, title, kids) =>
        Section(level, id, title, relabel_footnotes(kids, ctx))
      BlockQuote(kids, cls) => BlockQuote(relabel_footnotes(kids, ctx), cls)
      Compound(kids) => Compound(relabel_footnotes(kids, ctx))
      Container(kids, cls) => Container(relabel_footnotes(kids, ctx), cls)
      Topic(title, kids) => Topic(title, relabel_footnotes(kids, ctx))
      Sidebar(title, sub, kids) =>
        Sidebar(title, sub, relabel_footnotes(kids, ctx))
      Admonition(kind, title, kids, cls) =>
        Admonition(kind, title, relabel_footnotes(kids, ctx), cls)
      BulletList(items, simple) => {
        let its : Array[Array[RstBlock]] = []
        for it in items {
          its.push(relabel_footnotes(it, ctx))
        }
        BulletList(its, simple)
      }
      EnumList(items, kind, simple) => {
        let its : Array[Array[RstBlock]] = []
        for it in items {
          its.push(relabel_footnotes(it, ctx))
        }
        EnumList(its, kind, simple)
      }
      DefList(items, simple) => {
        let its : Array[DefItem] = []
        for it in items {
          its.push({
            term: it.term,
            classifier: it.classifier,
            body: relabel_footnotes(it.body, ctx),
          })
        }
        DefList(its, simple)
      }
      FieldList(fields, simple) => {
        let fs : Array[Field] = []
        for f in fields {
          fs.push({ name: f.name, body: relabel_footnotes(f.body, ctx), })
        }
        FieldList(fs, simple)
      }
      OptionList(items) => {
        let its : Array[OptionItem] = []
        for it in items {
          its.push({
            options: it.options,
            body: relabel_footnotes(it.body, ctx),
          })
        }
        OptionList(its)
      }
      other => other
    }
    out.push(node)
  }
  out
}
