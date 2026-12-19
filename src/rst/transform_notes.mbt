///|
/// F5.6 `target-notes`：把"被引用过的外部目标"在文档末尾转成脚注列表，
/// 并在各自的引用处追加脚注标记（对齐 docutils 的实际输出：
/// 只对"有 URI 且被引用过"的目标生成，内部目标不生成）。
fn apply_target_notes(
  blocks : Array[RstBlock],
  ctx : TransformCtx,
  targets : Array[TargetDef],
  note_classes : Array[String],
) -> Array[RstBlock] {
  // 1. 挑选：被引用过、有 URI、未重复的目标，按目标表出现顺序
  let picked : Array[TargetDef] = []
  for t in targets {
    if t.uri is Some(_) {
      let mut used = false
      for n in ctx.used_targets {
        if n == t.name {
          used = true
        }
      }
      let mut dup = false
      for p in picked {
        if p.name == t.name {
          dup = true
        }
      }
      if used && !dup {
        picked.push(t)
      }
    }
  }
  if picked.length() == 0 {
    return blocks
  }
  // 2. 编号接在已有脚注之后（docutils 的自动编号是连续的）
  let base_no = count_footnotes(blocks)
  let mut rewritten = blocks
  let mut idx = 0
  for t in picked {
    let shown = (base_no + idx + 1).to_string()
    let fnt_id = "footnote-" + shown
    ctx.fn_ref_count = ctx.fn_ref_count + 1
    let ref_id = "footnote-reference-" + ctx.fn_ref_count.to_string()
    record_backlink(ctx, fnt_id, ref_id)
    let uri = t.uri.unwrap_or("")
    rewritten = mark_ref(rewritten, uri, fnt_id, shown, ref_id, note_classes)
    idx = idx + 1
  }
  // 3. 脚注节点插在占位符位置（docutils 把脚注列表放在指令处，不是文末）
  let notes : Array[RstBlock] = []
  let mut j = 0
  for t in picked {
    let shown = (base_no + j + 1).to_string()
    let fnt_id = "footnote-" + shown
    let uri = t.uri.unwrap_or("")
    notes.push(
      Footnote(fnt_id, shown, lookup_pair(ctx.backlinks, fnt_id), [
        Paragraph([Ref([Text(uri)], uri)], None),
      ]),
    )
    j = j + 1
    let _ = t
  }
  let out : Array[RstBlock] = []
  for b in rewritten {
    match b {
      // 脚注列表插在指令所在位置，而不是文末
      TargetNotesPlaceholder =>
        for n in notes {
          out.push(n)
        }
      _ => out.push(b)
    }
  }
  out
}

///|
/// 统计树中已有的脚注节点数，用于编号衔接。
fn count_footnotes(blocks : Array[RstBlock]) -> Int32 {
  let mut n = 0
  for b in blocks {
    match b {
      Footnote(_, _, _, _) => n = n + 1
      Section(_, _, _, kids) => n = n + count_footnotes(kids)
      BlockQuote(kids, _) => n = n + count_footnotes(kids)
      Compound(kids) => n = n + count_footnotes(kids)
      Container(kids, _) => n = n + count_footnotes(kids)
      Topic(_, kids) => n = n + count_footnotes(kids)
      Sidebar(_, _, kids) => n = n + count_footnotes(kids)
      Admonition(_, _, kids, _) => n = n + count_footnotes(kids)
      BulletList(items, _) =>
        for it in items {
          n = n + count_footnotes(it)
        }
      EnumList(items, _, _) =>
        for it in items {
          n = n + count_footnotes(it)
        }
      DefList(items, _) =>
        for it in items {
          n = n + count_footnotes(it.body)
        }
      FieldList(fields, _) =>
        for f in fields {
          n = n + count_footnotes(f.body)
        }
      OptionList(items) =>
        for it in items {
          n = n + count_footnotes(it.body)
        }
      _ => ()
    }
  }
  n
}

///|
/// 在"最后一次引用该 URI"的位置后插入脚注标记。找不到则原样返回。
fn mark_ref(
  blocks : Array[RstBlock],
  uri : String,
  foot_id : String,
  shown : String,
  ref_id : String,
  classes : Array[String],
) -> Array[RstBlock] {
  let out : Array[RstBlock] = []
  let mut done = false
  for b in blocks {
    if done {
      out.push(b)
      continue
    }
    match b {
      Paragraph(kids, cls) => {
        let (nw, ok) = mark_in_inlines(
          kids, uri, foot_id, shown, ref_id, classes,
        )
        done = ok
        out.push(Paragraph(nw, cls))
      }
      Section(level, id, title, kids) => {
        let nk = mark_ref(kids, uri, foot_id, shown, ref_id, classes)
        out.push(Section(level, id, title, nk))
      }
      BlockQuote(kids, cls) =>
        out.push(
          BlockQuote(mark_ref(kids, uri, foot_id, shown, ref_id, classes), cls),
        )
      Compound(kids) =>
        out.push(Compound(mark_ref(kids, uri, foot_id, shown, ref_id, classes)))
      Container(kids, cls) =>
        out.push(
          Container(mark_ref(kids, uri, foot_id, shown, ref_id, classes), cls),
        )
      Topic(title, kids) =>
        out.push(
          Topic(title, mark_ref(kids, uri, foot_id, shown, ref_id, classes)),
        )
      Sidebar(title, sub, kids) =>
        out.push(
          Sidebar(
            title,
            sub,
            mark_ref(kids, uri, foot_id, shown, ref_id, classes),
          ),
        )
      Admonition(kind, title, kids, cls) =>
        out.push(
          Admonition(
            kind,
            title,
            mark_ref(kids, uri, foot_id, shown, ref_id, classes),
            cls,
          ),
        )
      BulletList(items, simple) => {
        let its : Array[Array[RstBlock]] = []
        for it in items {
          its.push(mark_ref(it, uri, foot_id, shown, ref_id, classes))
        }
        out.push(BulletList(its, simple))
      }
      EnumList(items, kind, simple) => {
        let its : Array[Array[RstBlock]] = []
        for it in items {
          its.push(mark_ref(it, uri, foot_id, shown, ref_id, classes))
        }
        out.push(EnumList(its, kind, simple))
      }
      _ => out.push(b)
    }
  }
  out
}

///|
/// 行内层：在最后一次匹配 URI 的引用后追加脚注标记。
fn mark_in_inlines(
  items : Array[Inline],
  uri : String,
  foot_id : String,
  shown : String,
  ref_id : String,
  classes : Array[String],
) -> (Array[Inline], Bool) {
  let mut last = -1
  let mut i = 0
  for it in items {
    match it {
      Ref(_, href) => if href == uri { last = i }
      _ => ()
    }
    i = i + 1
  }
  if last >= 0 {
    let out : Array[Inline] = []
    let mut j = 0
    for it in items {
      out.push(it)
      if j == last {
        let space : Inline = Text(" ")
        let marker : Inline = FnRef("#" + foot_id, shown, ref_id)
        if classes.is_empty() {
          out.push(space)
          out.push(marker)
        } else {
          out.push(ClassedInline(classes, space))
          out.push(ClassedInline(classes, marker))
        }
      }
      j = j + 1
    }
    return (out, true)
  }
  // 顶层没命中：递归进强调类容器
  let out : Array[Inline] = []
  let mut ok = false
  for it in items {
    match it {
      Emph(kids) => {
        let (nw, hit) = if ok {
          (kids, false)
        } else {
          mark_in_inlines(kids, uri, foot_id, shown, ref_id, classes)
        }
        ok = ok || hit
        out.push(Emph(nw))
      }
      Strong(kids) => {
        let (nw, hit) = if ok {
          (kids, false)
        } else {
          mark_in_inlines(kids, uri, foot_id, shown, ref_id, classes)
        }
        ok = ok || hit
        out.push(Strong(nw))
      }
      _ => out.push(it)
    }
  }
  (out, ok)
}
