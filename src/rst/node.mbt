///|
/// 行内节点。渲染层与变换层共用；不可变数组，变换返回新节点。
pub enum Inline {
  Text(String)
  Emph(Array[Inline])
  Strong(Array[Inline])
  Literal(String)
  TitleRef(String)
  Code(String)
  MathText(String)
  Subscript(String)
  Superscript(String)
  Abbrev(String, String?)
  Raw(String)
  // 未解析引用：显示内容, 目标名
  NamedRef(Array[Inline], String)
  // 匿名引用：显示内容（配对后绑定 href）
  AnonRef(Array[Inline])
  // 内联 URL 引用
  UriRef(Array[Inline], String)
  // 变换后：显示内容, href
  Ref(Array[Inline], String)
  // 替换引用：名字
  SubstRef(String)
  // 脚注/引文引用：标签原文, 类型, 名字
  FootRef(String, FootKind, String)
  // 变换后：href, 显示标签, 引用节点 id
  FnRef(String, String, String)
  CiteRef(String, String, String)
  // 替换引用展开后的图片（行内）
  ImageInline(ImageData)
  // 未能解析的标记：原文, 诊断信息
  SectNum(String)
  Problematic(String, String)
  // P1-4：`.. role::` 定义的自定义角色：标签, 纯文本内容, class 列表
  RoleEl(String, String, Array[String])
  // B2：目录回链包裹（href, 标题内容）
  TocBackref(String, Array[Inline])
  // B7：给行内元素挂 class（例如 target-notes 的 bracket 引用）
  ClassedInline(Array[String], Inline)
}

///|
#derive(Eq)
pub enum FootKind {
  Numeric
  Auto
  Symbol
  AutoNamed
  Citation
}

///|
pub extend FootKind with Eq::{not_equal, equal}

///|
pub struct DefItem {
  term : Array[Inline]
  classifier : Array[Inline]?
  body : Array[RstBlock]
}

///|
pub struct Field {
  name : Array[Inline]
  body : Array[RstBlock]
}

///|
/// F2.8 选项列表项：options 为 (选项名, 参数) 序列，参数为空表示无参数。
pub struct OptionItem {
  options : Array[(String, String)]
  body : Array[RstBlock]
}

///|
pub struct LineItem {
  text : Array[Inline]
  children : Array[LineItem]
}

///|
pub struct TableCell {
  colspan : Int32
  rowspan : Int32
  is_head : Bool
  // P1：`:stub-columns:` 命中的行首单元格（渲染成 <th class="stub">）
  is_stub : Bool
  body : Array[RstBlock]
}

///|
pub struct TableRow {
  cells : Array[TableCell]
}

///|
pub struct TableNode {
  caption : Array[Inline]?
  head : Array[TableRow]
  body : Array[TableRow]
  // 缺陷2：`:widths:` 换算后的列宽百分比（如 "33.3%"），空数组表示不输出 colgroup
  widths : Array[String]
  // P1：`:align:` → align-left/center/right；`:width:` → style="width: …;"
  align : String?
  width : String?
}

///|
pub struct ImageData {
  uri : String
  alt : String?
  width : String?
  height : String?
  scale : String?
  align : String?
  classes : Array[String]
  target : String?
}

///|
/// 块级节点。Section 保存层级、id、标题行内内容与子节点。
pub enum RstBlock {
  Section(Int32, String, Array[Inline], Array[RstBlock])
  Paragraph(Array[Inline], String?)
  BulletList(Array[Array[RstBlock]], Bool)
  EnumList(Array[Array[RstBlock]], String, Bool)
  DefList(Array[DefItem], Bool)
  FieldList(Array[Field], Bool)
  OptionList(Array[OptionItem])
  BlockQuote(Array[RstBlock], Array[String])
  LineBlock(Array[LineItem])
  LiteralBlock(String, Array[String])
  // 缺陷2：带行号的代码块：classes, 各行文本, 起始行号
  NumberedCode(Array[String], Array[String], Int32)
  ParsedLiteral(Array[Array[Inline]])
  Doctest(String)
  Transition
  Table(TableNode)
  // kind, 标题, 正文, 附加 class
  Admonition(String, Array[Inline], Array[RstBlock], Array[String])
  Image(ImageData)
  Figure(ImageData, Array[RstBlock], Array[RstBlock], String?)
  Topic(Array[Inline], Array[RstBlock])
  // title, subtitle?, kids
  Sidebar(Array[Inline], Array[Inline]?, Array[RstBlock])
  Rubric(Array[Inline])
  Container(Array[RstBlock], Array[String])
  Compound(Array[RstBlock])
  // id, 显示标签, 回链 id, 正文
  Footnote(String, String, String?, Array[RstBlock])
  // id, 显示标签, 回链 id, 正文
  Citation(String, String, String?, Array[RstBlock])
  // id, uri
  Target(String, String?)
  SystemMessage(String)
  Comment
  // P2-5：`.. class::` 给下一个元素加的 class；渲染期尽量合并到元素自身标签
  Classed(Array[String], RstBlock)
  // P3：指令 `:name:` 指定的显式 id（复用内部目标的锚点语义）
  Named(String, RstBlock)
  // format, 原样内容：`.. raw::` 的原文，渲染期按格式决定是否直出
  RawBlock(String, String)
  // include 展开后的多个块（在 parse_block_into 中展开，不作为包装容器）
  BlockGroup(Array[RstBlock])
  // B8：文首字段列表提升的 docinfo（字段列表, 是否 simple）
  Docinfo(Array[Field], Bool)
  // `.. target-notes::` 占位：变换期在原位置替换为脚注列表
  TargetNotesPlaceholder
  // 目录 / 节编号指令占位，变换期替换
  // depth, local, title, classes, backlinks
  ContentsPlaceholder(Int32, Bool, String, Array[String], String)
  SectnumPlaceholder(Int32, String, String)
  ContentsNav(Array[ContentsEntry], String, Bool, Bool, Bool, Array[String])
}

///|
pub struct ContentsEntry {
  id : String
  toc_id : String
  title : Array[Inline]
  children : Array[ContentsEntry]
}

///|
/// 文档：title 为提升后的文档标题，subtitle 为紧随其后的副标题，body 为正文块。
pub struct Document {
  title : Array[Inline]?
  // P0-1：标题是否来自节标题提升；`.. title::` 来的只进 <title>，不占 <h1>
  title_promoted : Bool
  // B9：`.. title::` 显式设置的文档标题（用于 <title>，优先于节标题）
  meta_title : Array[Inline]?
  // 副标题：(section id, 行内内容)
  subtitle : (String, Array[Inline])?
  body : Array[RstBlock]
  // P2-5：文档级页眉/页脚（每项为一个段落）
  header : Array[Array[Inline]]
  footer : Array[Array[Inline]]
  // meta 指令：standalone 渲染到 <head>，fragment 丢弃；每项为有序属性表
  meta : Array[Array[(String, String)]]
  // 正文之前各 meta 块的 [start, end) 下标；head 输出时块间逆序、块内正序
  meta_blocks : Array[(Int32, Int32)]
  messages : Array[String]
}

///|
pub fn inline_text(items : Array[Inline]) -> String {
  let buf = StringBuilder()
  inline_text_into(items, buf)
  buf.to_string()
}

///|
fn inline_text_into(items : Array[Inline], buf : StringBuilder) -> Unit {
  for item in items {
    match item {
      Text(s) | Literal(s) | TitleRef(s) | Code(s) | MathText(s) | Raw(s) =>
        buf.write_string(s)
      Subscript(s) | Superscript(s) => buf.write_string(s)
      Abbrev(s, _) => buf.write_string(s)
      Emph(kids)
      | Strong(kids)
      | Ref(kids, _)
      | NamedRef(kids, _)
      | AnonRef(kids)
      | UriRef(kids, _) => inline_text_into(kids, buf)
      FnRef(_, label, _) | CiteRef(_, label, _) => buf.write_string(label)
      FootRef(label, _, _) => buf.write_string(label)
      SubstRef(name) => buf.write_string(name)
      ImageInline(img) => buf.write_string(img.alt.unwrap_or(img.uri))
      SectNum(s) => buf.write_string(s)
      Problematic(s, _) => buf.write_string(s)
      RoleEl(_, t, _) => buf.write_string(t)
      TocBackref(_, kids) => inline_text_into(kids, buf)
      ClassedInline(_, inner) => inline_text_into([inner], buf)
    }
  }
}

///|
/// 单行行内内容（用于指令标题等）便捷构造。
pub fn plain_inline(s : String) -> Array[Inline] {
  if s.is_empty() {
    []
  } else {
    [Text(s)]
  }
}
