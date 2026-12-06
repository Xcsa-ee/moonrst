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
fn build_contents(
  blocks : Array[RstBlock],
  depth : Int32,
) -> Array[ContentsEntry] {
  let out : Array[ContentsEntry] = []
  for b in blocks {
    match b {
      Section(level, id, title, kids) => {
        let child = if depth > 0 && level >= depth {
          []
        } else {
          build_contents(kids, depth)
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
  let numbered = match sectnum {
    Some(spec) =>
      number_sections(blocks, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0], spec.depth)
    None => blocks
  }
  let out : Array[RstBlock] = []
  let mut inserted = false
  // P2-6：auto-toc 只在启用节编号（sectnum）时出现，与 docutils 一致
  let auto = sectnum is Some(_)
  for b in numbered {
    match b {
      ContentsPlaceholder(_, _, title) =>
        if !inserted {
          let t = if title.is_empty() { contents_title } else { title }
          out.push(
            ContentsNav(build_contents(numbered, contents_depth), t, auto),
          )
          inserted = true
        }
      SectnumPlaceholder(_, _, _) => ()
      other => out.push(other)
    }
  }
  if has_contents && !inserted {
    out.insert(
      0,
      ContentsNav(
        build_contents(numbered, contents_depth),
        contents_title,
        auto,
      ),
    )
  }
  out
}
