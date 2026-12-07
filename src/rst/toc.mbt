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
) -> Array[ContentsEntry] {
  let out : Array[ContentsEntry] = []
  for b in blocks {
    match b {
      Section(level, id, title, kids) => {
        let child = if depth > 0 && level - base >= depth {
          []
        } else {
          build_contents(kids, depth, base)
        }
        out.push({ id, title, children: child, })
        // 同级节由调用方追加；结束当前层时继续扫描后续块
      }
      _ => ()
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
  // 全局目录的条目来源：整篇文档的顶层节（docutils 的 non-local 语义）
  let global_entries = build_contents(numbered, contents_depth, 0)
  let (out, inserted) = replace_in_list(
    numbered, numbered, contents_depth, contents_title, auto, true,
  )
  if has_contents && !inserted && global_entries.length() > 0 {
    let nav : RstBlock = ContentsNav(
      global_entries,
      contents_title,
      auto,
      false,
      true,
      [],
    )
    out.insert(0, nav)
  }
  out
}

///|
/// 递归替换占位块：`root` 是文档正文（全局目录条目来源），
/// `container` 是当前块列表（局部目录只看该容器的直接子节）。
fn replace_in_list(
  blocks : Array[RstBlock],
  root : Array[RstBlock],
  depth : Int32,
  default_title : String,
  auto : Bool,
  is_top : Bool,
) -> (Array[RstBlock], Bool) {
  let out : Array[RstBlock] = []
  let mut inserted = false
  for b in blocks {
    match b {
      ContentsPlaceholder(ph_depth, is_local, title, classes) => {
        // 每个占位块自带 `:depth:`，缺省 0 表示不限
        let use_depth = if ph_depth > 0 { ph_depth } else { depth }
        let entries = if is_local {
          // `:local:`：只看当前容器的直接子节（含占位块之前的节，docutils 同）
          let base = container_level(blocks)
          build_contents(blocks, use_depth, base)
        } else {
          build_contents(root, use_depth, 0)
        }
        if entries.length() > 0 {
          // 局部目录默认不显示标题；显式给了标题才输出 topic-title
          let shown = if is_local && title.is_empty() {
            ""
          } else if title.is_empty() {
            default_title
          } else {
            title
          }
          out.push(ContentsNav(entries, shown, auto, is_local, is_top, classes))
          inserted = true
        }
        // 条目为空时整块丢弃（docutils 会移除整个 topic）
      }
      SectnumPlaceholder(_, _, _) => ()
      Section(level, id, title, kids) => {
        let (new_kids, kid_inserted) = replace_in_list(
          kids, root, depth, default_title, auto, false,
        )
        if kid_inserted {
          inserted = true
        }
        out.push(Section(level, id, title, new_kids))
      }
      other => out.push(other)
    }
  }
  (out, inserted)
}

///|
/// 当前块列表所属容器的层级：顶层节为 1，节的子列表为其层级。
/// 这里只能从列表内节的层级反推（占位块本身不带层级）。
fn container_level(blocks : Array[RstBlock]) -> Int32 {
  for b in blocks {
    match b {
      Section(level, _, _, _) => return level - 1
      _ => ()
    }
  }
  0
}
