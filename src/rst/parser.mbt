///|
priv struct Parser {
  lines : Array[SrcLine]
  n : Int32
  mut pos : Int32
  msgs : Array[String]
  targets : Array[TargetDef]
  anon_uris : Array[String]
  substs : Array[SubstDef]
  foots : Array[FootDef]
  used_ids : Array[String]
  styles : Array[SectionStyle]
  contents : Array[ContentsSpec]
  sectnum : Array[SectnumSpec]
  // 共享可写标记：子解析器与父解析器共用一个数组，写入才能被 api 读到
  target_notes : Array[Array[String]]
  // P2-5：`.. class::` 挂起，等下一个元素
  pending_classes : Array[String]
  // P2-5：`.. header::` / `.. footer::` 的段落，属文档级内容
  header : Array[Array[Inline]]
  footer : Array[Array[Inline]]
  // P2-5：`.. title::` 显式设置的文档标题
  mut doc_title : Array[Inline]?
  // meta 指令：每项是一组按输出顺序排列的属性（content 在首位）
  meta : Array[Array[(String, String)]]
  // 正文之前各 meta 块的 [start, end) 标签下标；渲染时块间逆序、块内正序
  meta_blocks : Array[(Int32, Int32)]
  // 是否已遇到首个非 meta 块
  mut saw_body : Bool
  load : LoadCtx
}

///|
fn Parser::new(lines : Array[SrcLine], load : LoadCtx) -> Parser {
  {
    lines,
    load,
    n: lines.length(),
    pos: 0,
    msgs: [],
    targets: [],
    anon_uris: [],
    substs: [],
    foots: [],
    used_ids: [],
    styles: [],
    contents: [],
    target_notes: [],
    sectnum: [],
    pending_classes: [],
    header: [],
    footer: [],
    doc_title: None,
    meta: [],
    meta_blocks: [],
    saw_body: false,
  }
}

///|
/// 子解析器：共享收集状态（数组为引用类型），行内容独立。
fn Parser::sub(self : Parser, lines : Array[SrcLine]) -> Parser {
  {
    lines,
    n: lines.length(),
    pos: 0,
    msgs: self.msgs,
    targets: self.targets,
    anon_uris: self.anon_uris,
    substs: self.substs,
    foots: self.foots,
    used_ids: self.used_ids,
    styles: self.styles,
    contents: self.contents,
    // 子解析器必须继承 target_notes 标记：指令常出现在嵌套块里
    target_notes: self.target_notes,
    sectnum: self.sectnum,
    pending_classes: [],
    header: self.header,
    footer: self.footer,
    doc_title: self.doc_title,
    meta: self.meta,
    meta_blocks: self.meta_blocks,
    saw_body: self.saw_body,
    load: self.load,
  }
}

///|
fn Parser::skip_blanks(self : Parser) -> Unit {
  while self.pos < self.n && self.lines[self.pos].is_blank() {
    self.pos = self.pos + 1
  }
}

///|
fn Parser::peek(self : Parser) -> SrcLine? {
  if self.pos < self.n {
    Some(self.lines[self.pos])
  } else {
    None
  }
}

///|
fn Parser::line_at(self : Parser, i : Int32) -> SrcLine? {
  if i >= 0 && i < self.n {
    Some(self.lines[i])
  } else {
    None
  }
}

///|
/// 块序列解析；stop 为节层级，遇到同级或更高级标题即返回。
