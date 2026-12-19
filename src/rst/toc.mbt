///|
/// F5.5 节编号：为标题前置 "1.2 " 形式编号。
fn number_sections(
  blocks : Array[RstBlock],
  counters : Array[Int32],
  depth : Int32,
) -> Array[RstBlock] {
  let out : Array[RstBlock] = []
  for b in blocks {
    match b {
      Section(level, id, title, kids) => {
        if level < counters.length() {
          counters[level] = counters[level] + 1
          let mut k = level + 1
          while k < counters.length() {
            counters[k] = 0
            k = k + 1
          }
        }
        let num = section_number(counters, level)
        let numbered : Array[Inline] = []
        if depth == 0 || level <= depth {
          numbered.push(SectNum(num + " "))
        }
        for it in title {
          numbered.push(it)
        }
        out.push(
          Section(level, id, numbered, number_sections(kids, counters, depth)),
        )
      }
      BlockQuote(kids, cls) =>
        out.push(BlockQuote(number_sections(kids, counters, depth), cls))
      Compound(kids) =>
        out.push(Compound(number_sections(kids, counters, depth)))
      Container(kids, cls) =>
        out.push(Container(number_sections(kids, counters, depth), cls))
      other => out.push(other)
    }
  }
  out
}

///|
fn section_number(counters : Array[Int32], level : Int32) -> String {
  let parts : Array[String] = []
  let mut i = 1
  while i <= level && i < counters.length() {
    parts.push(counters[i].to_string())
    i = i + 1
  }
  join_dot(parts)
}

///|
fn join_dot(parts : Array[String]) -> String {
  let buf = StringBuilder()
  let mut first = true
  for p in parts {
    if !first {
      buf.write_string(".")
    }
    buf.write_string(p)
    first = false
  }
  buf.to_string()
}

///|
/// F5.4 目录：按节层级生成嵌套条目。
/// `base` 为上层节的层级（全局目录为 0，局部目录为其所在节的层级），
/// `depth` 按相对层级截断（对齐 docutils `:depth:` 语义）。
fn build_contents(
  blocks : Array[RstBlock],
  depth : Int32,
  base : Int32,
  counter : Array[Int32],
) -> Array[ContentsEntry] {
  let out : Array[ContentsEntry] = []
  for b in blocks {
    match b {
      Section(level, id, title, kids) => {
        counter[0] = counter[0] + 1
        let toc_id = "toc-entry-" + counter[0].to_string()
        let child = if depth > 0 && level - base >= depth {
          []
        } else {
          build_contents(kids, depth, base, counter)
        }
        out.push({ id, toc_id, title, children: child, })
        // 同级节由调用方追加；结束当前层时继续扫描后续块
      }
      _ => ()
    }
  }
  out
}

///|
/// B2：把目录条目映射为节标题回链 href。
fn collect_entry_links(
  entries : Array[ContentsEntry],
  mode : String,
  top_href : String,
  out : Array[(String, String)],
) -> Unit {
  for e in entries {
    if mode == "top" {
      out.push((e.id, top_href))
    } else if mode == "entry" {
      out.push((e.id, "#" + e.toc_id))
    }
    collect_entry_links(e.children, mode, top_href, out)
  }
}

///|
fn lookup_link(links : Array[(String, String)], id : String) -> String? {
  let mut found : String? = None
  for (sid, href) in links {
    if sid == id {
      found = Some(href)
    }
  }
  found
}

///|
/// B2：给命中的节标题包上 `<a class="toc-backref">`。
fn apply_backlinks(
  blocks : Array[RstBlock],
  links : Array[(String, String)],
) -> Array[RstBlock] {
  let out : Array[RstBlock] = []
  for b in blocks {
    match b {
      Section(level, id, title, kids) => {
        let wrapped : Array[Inline] = match lookup_link(links, id) {
          Some(href) => [TocBackref(href, title)]
          None => title
        }
        out.push(Section(level, id, wrapped, apply_backlinks(kids, links)))
      }
      BlockQuote(kids, cls) =>
        out.push(BlockQuote(apply_backlinks(kids, links), cls))
      Compound(kids) => out.push(Compound(apply_backlinks(kids, links)))
      Container(kids, cls) =>
        out.push(Container(apply_backlinks(kids, links), cls))
      Topic(title, kids) => out.push(Topic(title, apply_backlinks(kids, links)))
      Sidebar(title, sub, kids) =>
        out.push(Sidebar(title, sub, apply_backlinks(kids, links)))
      Admonition(kind, title, kids, cls) =>
        out.push(Admonition(kind, title, apply_backlinks(kids, links), cls))
      Footnote(id, label, backref, kids) =>
        out.push(Footnote(id, label, backref, apply_backlinks(kids, links)))
      Citation(id, label, backref, kids) =>
        out.push(Citation(id, label, backref, apply_backlinks(kids, links)))
      BulletList(items, simple) => {
        let its : Array[Array[RstBlock]] = []
        for it in items {
          its.push(apply_backlinks(it, links))
        }
        out.push(BulletList(its, simple))
      }
      EnumList(items, kind, simple) => {
        let its : Array[Array[RstBlock]] = []
        for it in items {
          its.push(apply_backlinks(it, links))
        }
        out.push(EnumList(its, kind, simple))
      }
      DefList(items, simple) => {
        let its : Array[DefItem] = []
        for it in items {
          its.push({
            term: it.term,
            classifier: it.classifier,
            body: apply_backlinks(it.body, links),
          })
        }
        out.push(DefList(its, simple))
      }
      FieldList(fields, simple) => {
        let fs : Array[Field] = []
        for f in fields {
          fs.push({ name: f.name, body: apply_backlinks(f.body, links), })
        }
        out.push(FieldList(fs, simple))
      }
      OptionList(items) => {
        let its : Array[OptionItem] = []
        for it in items {
          its.push({
            options: it.options,
            body: apply_backlinks(it.body, links),
          })
        }
        out.push(OptionList(its))
      }
      Figure(img, caption, legend, figwidth) =>
        out.push(
          Figure(
            img,
            apply_backlinks(caption, links),
            apply_backlinks(legend, links),
            figwidth,
          ),
        )
      other => out.push(other)
    }
  }
  out
}

///|
/// 把占位块替换为实际内容（目录 / 节编号）。
fn apply_placeholders(
  blocks : Array[RstBlock],
  has_contents : Bool,
  contents_depth : Int32,
  contents_title : String,
  contents_backlinks : String,
  sectnum : SectnumSpec?,
) -> Array[RstBlock] {
  let (numbered, start) = match sectnum {
    Some(spec) =>
      (
        number_sections(
          blocks,
          [0, spec.start - 1, 0, 0, 0, 0, 0, 0, 0, 0],
          spec.depth,
        ),
        spec.start,
      )
    None => (blocks, 1)
  }
  let _ = start // P2-6：auto-toc 只在启用节编号（sectnum）时出现，与 docutils 一致
  let auto = sectnum is Some(_)
  let counter = [0]
  let links : Array[(String, String)] = []
  let (out0, inserted) = replace_in_list(
    numbered, numbered, contents_depth, contents_title, auto, true, 0, counter, links,
  )
  let out = out0
  if has_contents && !inserted {
    let global_entries = build_contents(numbered, contents_depth, 0, counter)
    if global_entries.length() > 0 {
      let shown = if contents_title.is_empty() {
        "Contents"
      } else {
        contents_title
      }
      let nav : RstBlock = ContentsNav(
        global_entries,
        contents_title,
        auto,
        false,
        true,
        [],
      )
      out.insert(0, nav)
      if contents_backlinks != "none" {
        collect_entry_links(
          global_entries,
          contents_backlinks,
          "#" + make_id(shown),
          links,
        )
      }
    }
  }
  if links.length() > 0 {
    apply_backlinks(out, links)
  } else {
    out
  }
}

///|
/// 递归替换占位块：`root` 是文档正文（全局目录条目来源），
/// `blocks` 是当前块列表（局部目录看当前容器/父链的直接子节）。
fn replace_in_list(
  blocks : Array[RstBlock],
  root : Array[RstBlock],
  depth : Int32,
  default_title : String,
  auto : Bool,
  is_top : Bool,
  parent_level : Int32,
  counter : Array[Int32],
  links : Array[(String, String)],
) -> (Array[RstBlock], Bool) {
  let out : Array[RstBlock] = []
  let mut inserted = false
  for b in blocks {
    match b {
      ContentsPlaceholder(ph_depth, is_local, title, classes, backlinks) => {
        let use_depth = if ph_depth > 0 { ph_depth } else { depth }
        let entries = if is_local {
          // B6：局部目录按真实父链层级取直接子节
          build_contents(blocks, use_depth, parent_level, counter)
        } else {
          build_contents(root, use_depth, 0, counter)
        }
        if entries.length() > 0 {
          let shown = if is_local && title.is_empty() {
            ""
          } else if title.is_empty() {
            default_title
          } else {
            title
          }
          out.push(ContentsNav(entries, shown, auto, is_local, is_top, classes))
          inserted = true
          if backlinks != "none" {
            let nav_name = if shown.is_empty() { "Contents" } else { shown }
            collect_entry_links(
              entries,
              backlinks,
              "#" + make_id(nav_name),
              links,
            )
          }
        }
      }
      SectnumPlaceholder(_, _, _) => ()
      Section(level, id, title, kids) => {
        let (new_kids, kid_inserted) = replace_in_list(
          kids, root, depth, default_title, auto, false, level, counter, links,
        )
        if kid_inserted {
          inserted = true
        }
        out.push(Section(level, id, title, new_kids))
      }
      BlockQuote(kids, cls) => {
        let (nk, ins) = replace_in_list(
          kids, root, depth, default_title, auto, false, parent_level, counter, links,
        )
        if ins {
          inserted = true
        }
        out.push(BlockQuote(nk, cls))
      }
      Compound(kids) => {
        let (nk, ins) = replace_in_list(
          kids, root, depth, default_title, auto, false, parent_level, counter, links,
        )
        if ins {
          inserted = true
        }
        out.push(Compound(nk))
      }
      Container(kids, cls) => {
        let (nk, ins) = replace_in_list(
          kids, root, depth, default_title, auto, false, parent_level, counter, links,
        )
        if ins {
          inserted = true
        }
        out.push(Container(nk, cls))
      }
      Topic(title, kids) => {
        let (nk, ins) = replace_in_list(
          kids, root, depth, default_title, auto, false, parent_level, counter, links,
        )
        if ins {
          inserted = true
        }
        out.push(Topic(title, nk))
      }
      Sidebar(title, sub, kids) => {
        let (nk, ins) = replace_in_list(
          kids, root, depth, default_title, auto, false, parent_level, counter, links,
        )
        if ins {
          inserted = true
        }
        out.push(Sidebar(title, sub, nk))
      }
      Admonition(kind, title, kids, cls) => {
        let (nk, ins) = replace_in_list(
          kids, root, depth, default_title, auto, false, parent_level, counter, links,
        )
        if ins {
          inserted = true
        }
        out.push(Admonition(kind, title, nk, cls))
      }
      BulletList(items, simple) => {
        let its : Array[Array[RstBlock]] = []
        for it in items {
          let (ni, ins) = replace_in_list(
            it, root, depth, default_title, auto, false, parent_level, counter, links,
          )
          if ins {
            inserted = true
          }
          its.push(ni)
        }
        out.push(BulletList(its, simple))
      }
      EnumList(items, kind, simple) => {
        let its : Array[Array[RstBlock]] = []
        for it in items {
          let (ni, ins) = replace_in_list(
            it, root, depth, default_title, auto, false, parent_level, counter, links,
          )
          if ins {
            inserted = true
          }
          its.push(ni)
        }
        out.push(EnumList(its, kind, simple))
      }
      Footnote(id, label, backref, kids) => {
        let (nk, ins) = replace_in_list(
          kids, root, depth, default_title, auto, false, parent_level, counter, links,
        )
        if ins {
          inserted = true
        }
        out.push(Footnote(id, label, backref, nk))
      }
      Citation(id, label, backref, kids) => {
        let (nk, ins) = replace_in_list(
          kids, root, depth, default_title, auto, false, parent_level, counter, links,
        )
        if ins {
          inserted = true
        }
        out.push(Citation(id, label, backref, nk))
      }
      other => out.push(other)
    }
  }
  (out, inserted)
}
