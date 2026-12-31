///|
/// 覆盖率补强：针对 toc / transform_notes / block_lists / roles_state / node
/// 的深层分支，使用内部函数与公有 API 组合验证行为。
fn render_blocks(blocks : Array[RstBlock]) -> String {
  render_document(
    {
      title: None,
      title_promoted: false,
      meta_title: None,
      subtitle: None,
      body: blocks,
      header: [],
      footer: [],
      meta: [],
      meta_blocks: [],
      messages: [],
    },
    standalone=false,
  )
}

///|
fn count_sub(hay : String, needle : String) -> Int32 {
  let mut n = 0
  let mut i = 0
  while i + needle.length() <= hay.length() {
    if hay[i:i + needle.length()].to_owned() == needle {
      n = n + 1
      i = i + needle.length()
    } else {
      i = i + 1
    }
  }
  n
}

///|
fn sample_image() -> ImageData {
  {
    uri: "img.png",
    alt: Some("alt"),
    width: None,
    height: None,
    scale: None,
    align: None,
    classes: [],
    target: None,
  }
}

///|
fn ref_para() -> RstBlock {
  Paragraph([Ref([Text("x")], "https://example.com/x")], None)
}

///|
fn has_fn_ref(items : Array[Inline]) -> Bool {
  let mut found = false
  for it in items {
    match it {
      FnRef(_, _, _) => found = true
      Emph(kids) | Strong(kids) => if has_fn_ref(kids) { found = true }
      ClassedInline(_, inner) => if has_fn_ref([inner]) { found = true }
      _ => ()
    }
  }
  found
}

///|
test "COV node inline_text 覆盖所有行内节点" {
  let items : Array[Inline] = [
    Text("T"),
    Literal("L"),
    TitleRef("R"),
    Code("C"),
    MathText("M"),
    Raw("W"),
    Subscript("2"),
    Superscript("3"),
    Abbrev("HTML", Some("HyperText")),
    Emph([Text("e")]),
    Strong([Text("s")]),
    Ref([Text("r")], "#"),
    NamedRef([Text("n")], "x"),
    AnonRef([Text("a")]),
    UriRef([Text("u")], "https://u"),
    FnRef("#f", "1", "r1"),
    CiteRef("#c", "[C]", "r2"),
    FootRef("[1]", Numeric, "f"),
    SubstRef("name"),
    ImageInline(sample_image()),
    SectNum("1 "),
    Problematic("p", "msg"),
    RoleEl("span", "t", []),
    TocBackref("#t", [Text("b")]),
    ClassedInline(["c"], Text("ci")),
  ]
  assert_eq(inline_text(items), "TLRCMW23HTMLesrnau1[C][1]namealt1 ptbci")
  assert_eq(inline_text([]), "")
}

///|
test "COV toc number_sections 深度、容器递归与越界层级" {
  let blocks : Array[RstBlock] = [
    Section(1, "one", [Text("One")], [Section(2, "sub", [Text("Sub")], [])]),
    BlockQuote([Section(2, "bq", [Text("BQ")], [])], []),
    Compound([Section(2, "cp", [Text("CP")], [])]),
    Container([Section(2, "ct", [Text("CT")], [])], []),
    Paragraph([Text("plain")], None),
  ]
  let depth1 = number_sections(blocks, [0, 0, 0, 0], 1)
  let html1 = render_blocks(depth1)
  assert_true(html1.contains("<span class=\"sectnum\">1 </span>One"))
  assert_false(html1.contains("1.1 "))
  let full = number_sections(blocks, [0, 0, 0, 0], 0)
  let html2 = render_blocks(full)
  assert_true(html2.contains("1.1 "))
  let deep = number_sections(
    [Section(10, "deep", [Text("Deep")], [])],
    [0, 0, 0],
    0,
  )
  assert_true(render_blocks(deep).contains("Deep"))
}

///|
test "COV toc build_contents 深度截断与条目编号" {
  let blocks : Array[RstBlock] = [
    Section(1, "one", [Text("One")], [
      Section(2, "one-a", [Text("One A")], [
        Section(3, "one-a-i", [Text("Deep")], []),
      ]),
    ]),
    Paragraph([Text("not a section")], None),
    Section(1, "two", [Text("Two")], []),
  ]
  let counter = [0]
  let entries = build_contents(blocks, 0, 0, counter)
  assert_eq(entries.length(), 2)
  assert_eq(entries[0].id, "one")
  assert_eq(entries[0].toc_id, "toc-entry-1")
  assert_eq(entries[0].children.length(), 1)
  assert_eq(entries[0].children[0].children.length(), 1)
  assert_eq(counter[0], 4)
  let depth2 = build_contents(blocks, 2, 0, [0])
  assert_eq(depth2[0].children.length(), 1)
  assert_eq(depth2[0].children[0].children.length(), 0)
  let local_entries = build_contents(
    [Section(2, "child", [Text("Child")], [])],
    1,
    1,
    [0],
  )
  assert_eq(local_entries.length(), 1)
  assert_eq(local_entries[0].children.length(), 0)
}

///|
test "COV toc 回链条目与 lookup_link" {
  let entries : Array[ContentsEntry] = [
    {
      id: "a",
      toc_id: "toc-entry-1",
      title: [Text("A")],
      children: [
        { id: "b", toc_id: "toc-entry-2", title: [Text("B")], children: [], },
      ],
    },
  ]
  let top : Array[(String, String)] = []
  collect_entry_links(entries, "top", "#contents", top)
  assert_eq(top.length(), 2)
  assert_eq(top[0].1, "#contents")
  assert_eq(top[1].1, "#contents")
  let entry : Array[(String, String)] = []
  collect_entry_links(entries, "entry", "#contents", entry)
  assert_eq(entry[1].1, "#toc-entry-2")
  let none : Array[(String, String)] = []
  collect_entry_links(entries, "none", "#contents", none)
  assert_eq(none.length(), 0)
  match lookup_link(entry, "b") {
    Some(href) => assert_eq(href, "#toc-entry-2")
    None => fail("expected link")
  }
  assert_true(lookup_link(entry, "missing") is None)
}

///|
test "COV toc apply_backlinks 覆盖所有容器分支" {
  let sub : Array[RstBlock] = [Section(1, "target", [Text("T")], [])]
  let blocks : Array[RstBlock] = [
    Section(1, "sec", [Text("Sec")], sub),
    BlockQuote(sub, []),
    Compound(sub),
    Container(sub, []),
    Topic([Text("Topic")], sub),
    Sidebar([Text("Side")], None, sub),
    Admonition("note", [Text("Note")], sub, []),
    Footnote("f", "1", None, sub),
    Citation("c", "[C]", None, sub),
    BulletList([sub], false),
    EnumList([sub], "arabic", false),
    DefList([{ term: [Text("t")], classifier: None, body: sub, }], false),
    FieldList([{ name: [Text("n")], body: sub, }], false),
    OptionList([{ options: [("-a", "")], body: sub, }]),
    Figure(sample_image(), sub, sub, None),
    Paragraph([Text("plain")], None),
  ]
  let links : Array[(String, String)] = [("target", "#toc-entry-1")]
  let out = apply_backlinks(blocks, links)
  let html = render_blocks(out)
  assert_true(html.contains("class=\"toc-backref\""))
  assert_true(html.contains("href=\"#toc-entry-1\""))
}

///|
test "COV toc apply_placeholders 插入全局目录与节编号" {
  let sec : Array[RstBlock] = [
    Section(1, "a", [Text("A")], []),
    Section(1, "b", [Text("B")], []),
  ]
  let plain = apply_placeholders(sec, false, 0, "Contents", "entry", None)
  assert_eq(plain.length(), 2)
  let empty = apply_placeholders([], true, 0, "Contents", "entry", None)
  assert_eq(empty.length(), 0)
  let inserted = apply_placeholders(sec, true, 0, "Contents", "none", None)
  assert_eq(inserted.length(), 3)
  let html = render_blocks(inserted)
  assert_true(html.contains("<nav class=\"contents\""))
  assert_false(html.contains("toc-backref"))
  let top = apply_placeholders(sec, true, 0, "", "top", None)
  let top_html = render_blocks(top)
  assert_true(top_html.contains("href=\"#contents\""))
  let spec : SectnumSpec = { prefix: "", suffix: "", depth: 0, start: 5, }
  let numbered = apply_placeholders(
    sec,
    false,
    0,
    "Contents",
    "entry",
    Some(spec),
  )
  let num_html = render_blocks(numbered)
  assert_true(num_html.contains("<span class=\"sectnum\">5 </span>A"))
  assert_true(num_html.contains("<span class=\"sectnum\">6 </span>B"))
}

///|
test "COV toc replace_in_list 覆盖容器递归与占位符分支" {
  let root : Array[RstBlock] = [Section(1, "root", [Text("Root")], [])]
  let ph : RstBlock = ContentsPlaceholder(0, false, "", [], "entry")
  let blocks : Array[RstBlock] = [
    Section(1, "s", [Text("S")], [ph]),
    BlockQuote([ph], []),
    Compound([ph]),
    Container([ph], []),
    Topic([], [ph]),
    Sidebar([], None, [ph]),
    Admonition("note", [Text("N")], [ph], []),
    BulletList([[ph]], false),
    EnumList([[ph]], "arabic", false),
    Footnote("f", "1", None, [ph]),
    Citation("c", "[C]", None, [ph]),
    Paragraph([Text("plain")], None),
    SectnumPlaceholder(0, "", ""),
  ]
  let links : Array[(String, String)] = []
  let (out, inserted) = replace_in_list(
    blocks,
    root,
    0,
    "Contents",
    false,
    true,
    0,
    [0],
    links,
  )
  assert_true(inserted)
  assert_eq(out.length(), 12)
  assert_true(links.length() > 0)
  let local_ph : RstBlock = ContentsPlaceholder(0, true, "", [], "none")
  let (local_out, local_ins) = replace_in_list(
    [local_ph, Section(2, "kid", [Text("Kid")], [])],
    root,
    0,
    "Contents",
    false,
    false,
    1,
    [0],
    [],
  )
  assert_true(local_ins)
  assert_eq(local_out.length(), 2)
  let (empty_out, empty_ins) = replace_in_list(
    [ContentsPlaceholder(0, true, "", [], "entry")],
    root,
    0,
    "Contents",
    false,
    false,
    1,
    [0],
    [],
  )
  assert_false(empty_ins)
  assert_eq(empty_out.length(), 0)
  let titled : RstBlock = ContentsPlaceholder(1, true, "Local", ["x"], "top")
  let (titled_out, titled_ins) = replace_in_list(
    [titled, Section(2, "kid2", [Text("Kid2")], [])],
    root,
    0,
    "Contents",
    false,
    false,
    1,
    [0],
    [],
  )
  assert_true(titled_ins)
  assert_eq(titled_out.length(), 2)
  let global_titled : RstBlock = ContentsPlaceholder(
    0,
    false,
    "My TOC",
    ["c"],
    "none",
  )
  let (gt_out, gt_ins) = replace_in_list(
    [global_titled],
    root,
    0,
    "Contents",
    false,
    true,
    0,
    [0],
    [],
  )
  assert_true(gt_ins)
  assert_eq(gt_out.length(), 1)
}

///|
test "COV transform_notes count_footnotes 覆盖所有容器分支" {
  let fn0 : RstBlock = Footnote("f", "1", None, [])
  let blocks : Array[RstBlock] = [
    fn0,
    Section(1, "s", [], [fn0]),
    BlockQuote([fn0], []),
    Compound([fn0]),
    Container([fn0], []),
    Topic([], [fn0]),
    Sidebar([], None, [fn0]),
    Admonition("note", [], [fn0], []),
    BulletList([[fn0]], false),
    EnumList([[fn0]], "arabic", false),
    DefList([{ term: [], classifier: None, body: [fn0], }], false),
    FieldList([{ name: [], body: [fn0], }], false),
    OptionList([{ options: [], body: [fn0], }]),
    Paragraph([Text("plain")], None),
  ]
  assert_eq(count_footnotes(blocks), 13)
  assert_eq(count_footnotes([]), 0)
}

///|
test "COV transform_notes mark_ref 覆盖容器分支与 done 短路" {
  let uri = "https://example.com/x"
  let variants : Array[RstBlock] = [
    ref_para(),
    Section(1, "s", [Text("S")], [ref_para()]),
    BlockQuote([ref_para()], []),
    Compound([ref_para()]),
    Container([ref_para()], []),
    Topic([], [ref_para()]),
    Sidebar([], None, [ref_para()]),
    Admonition("note", [], [ref_para()], []),
    BulletList([[ref_para()]], false),
    EnumList([[ref_para()]], "arabic", false),
  ]
  for b in variants {
    let out = mark_ref([b], uri, "footnote-1", "1", "footnote-reference-1", [])
    let html = render_blocks(out)
    assert_true(html.contains("footnote-reference-1"))
  }
  let other = mark_ref(
    [Transition],
    uri,
    "footnote-1",
    "1",
    "footnote-reference-1",
    [],
  )
  assert_false(render_blocks(other).contains("footnote-reference-1"))
  let done = mark_ref(
    [ref_para(), ref_para()],
    uri,
    "footnote-1",
    "1",
    "footnote-reference-1",
    [],
  )
  let html_done = render_blocks(done)
  assert_eq(count_sub(html_done, "footnote-reference-1"), 1)
}

///|
test "COV transform_notes mark_in_inlines 顶层、嵌套与 class" {
  let uri = "https://example.com/x"
  let top : Array[Inline] = [Ref([Text("a")], uri), Text(" tail")]
  let (out1, ok1) = mark_in_inlines(
    top,
    uri,
    "footnote-1",
    "1",
    "footnote-reference-1",
    [],
  )
  assert_true(ok1)
  assert_true(has_fn_ref(out1))
  assert_true(inlines_html(out1).contains("footnote-reference-1"))
  let nested : Array[Inline] = [
    Emph([Ref([Text("e")], uri)]),
    Strong([Ref([Text("s")], uri)]),
    Text("none"),
  ]
  let (out2, ok2) = mark_in_inlines(
    nested,
    uri,
    "footnote-1",
    "1",
    "footnote-reference-1",
    ["special"],
  )
  assert_true(ok2)
  let html2 = inlines_html(out2)
  assert_true(html2.contains("special"))
  assert_true(has_fn_ref(out2))
  let (out3, ok3) = mark_in_inlines(
    [Text("no ref")],
    uri,
    "footnote-1",
    "1",
    "footnote-reference-1",
    [],
  )
  assert_false(ok3)
  assert_false(has_fn_ref(out3))
  let (out4, ok4) = mark_in_inlines(
    [Strong([Ref([Text("s")], uri)])],
    uri,
    "footnote-1",
    "1",
    "footnote-reference-1",
    [],
  )
  assert_true(ok4)
  assert_true(has_fn_ref(out4))
}

///|
test "COV transform_notes 与已有脚注编号衔接、重复目标只生成一次" {
  let html = frag(
    "T\n==\n\nSee ext_ and ext_ and other_ and [#f]_.\n\n.. _ext: https://example.com/x\n.. _other: https://example.com/y\n\n.. [#f] existing\n\n.. target-notes::\n",
  )
  assert_true(html.contains("id=\"footnote-2\""))
  assert_true(html.contains("id=\"footnote-3\""))
  assert_true(html.contains("https://example.com/x"))
  assert_true(html.contains("https://example.com/y"))
}

///|
test "COV block_lists 定义/字段/选项/列表边界" {
  let def = frag(
    "term : classifier\n   definition\n\nterm2 : c2\n   para1\n\n   para2\n",
  )
  assert_true(def.contains("classifier"))
  assert_true(def.contains("definition"))
  assert_true(def.contains("para2"))
  let bullet = frag(
    "- one\n\n  continuation\n\n  - nested\n\n- two\n  lazy line\n* other marker\n",
  )
  assert_true(bullet.contains("nested"))
  assert_true(bullet.contains("other marker"))
  let enum_html = frag("1. first\n\n   second para\n2. next\n")
  assert_true(enum_html.contains("second para"))
  assert_true(enum_html.contains("next"))
  let fields = frag("Intro.\n\n:Empty:\n:Multi: line1\n\n   line2\n")
  assert_true(fields.contains("field-list"))
  assert_true(fields.contains("line2"))
  let options = frag("--long\n\n  option body\n\n-a  short\n")
  assert_true(options.contains("option-list"))
  assert_true(options.contains("option body"))
  assert_true(options.contains("short"))
}

///|
test "COV block_lists 私有辅助分支" {
  let (term, classifier) = split_classifier("a : b")
  assert_eq(term, "a")
  assert_eq(classifier, "b")
  let (plain, empty) = split_classifier("plain")
  assert_eq(plain, "plain")
  assert_eq(empty, "")
  let simple_item : Array[Array[RstBlock]] = [
    [Paragraph([Text("p")], None)],
    [
      Paragraph([Text("p")], None),
      BulletList([[Paragraph([Text("n")], None)]], true),
    ],
    [
      Paragraph([Text("p")], None),
      EnumList([[Paragraph([Text("n")], None)]], "arabic", true),
    ],
  ]
  assert_true(list_simple(simple_item))
  assert_false(
    list_simple([[Paragraph([Text("a")], None), Paragraph([Text("b")], None)]]),
  )
  assert_false(list_simple([[BulletList([], false)]]))
  assert_false(
    list_simple([[Paragraph([Text("p")], None), BulletList([], false)]]),
  )
  assert_false(list_simple([[BlockQuote([], [])]]))
  assert_false(list_simple([[]]))
  assert_false(
    list_simple([
      [
        Paragraph([Text("p")], None),
        BulletList([], true),
        Paragraph([Text("extra")], None),
      ],
    ]),
  )
  let def_simple : Array[DefItem] = [
    {
      term: [Text("t")],
      classifier: None,
      body: [Paragraph([Text("d")], None)],
    },
  ]
  assert_true(def_list_simple(def_simple))
  assert_false(
    def_list_simple([
      { term: [Text("t")], classifier: None, body: [BlockQuote([], [])], },
    ]),
  )
  assert_false(
    def_list_simple([{ term: [Text("t")], classifier: None, body: [], }]),
  )
  let fields : Array[Field] = [
    { name: [Text("n")], body: [Paragraph([Text("v")], None)], },
  ]
  assert_true(field_list_simple(fields))
  assert_false(field_list_simple([{ name: [Text("n")], body: [], }]))
  let p = Parser::new(preprocess("term\n\n"), LoadCtx::new("", None, None))
  let empty_def = parse_def_list(p, "term")
  let html = render_blocks([empty_def])
  assert_true(html.contains("term"))
}

///|
test "COV roles_state 全基角色、literal/code 组合与重置" {
  let cases : Array[(String, String)] = [
    ("emphasis", "<em"),
    ("strong", "<strong"),
    ("code", "<code"),
    ("literal", "docutils literal"),
    ("title-reference", "<cite"),
    ("title", "<cite"),
    ("subscript", "<sub"),
    ("superscript", "<sup"),
    ("sub", "<sub"),
    ("sup", "<sup"),
  ]
  for (base, expect) in cases {
    let src = ".. role:: r(" + base + ")\n\n:r:`x`\n"
    let html = frag(src)
    assert_true(html.contains(expect))
  }
  let lit_classes = frag(
    ".. role:: lit(literal)\n   :class: custom\n\n:lit:`x`\n",
  )
  assert_true(lit_classes.contains("custom"))
  assert_true(lit_classes.contains("docutils"))
  let code_name = frag(".. role:: codey(code)\n\n:codey:`x`\n")
  assert_true(code_name.contains("codey"))
  let plain_role = frag(".. role:: plain\n\n:plain:`x`\n")
  assert_true(plain_role.contains("class=\"plain\""))
  let custom_default = frag(
    ".. role:: myrole(strong)\n\n.. default-role:: myrole\n\n`x`\n",
  )
  assert_true(custom_default.contains("<strong class=\"myrole\">x</strong>"))
  let reset = frag("`x`\n")
  assert_true(reset.contains("<cite>x</cite>"))
  for
    name in [
      "emphasis", "strong", "literal", "code", "math", "subscript", "sub", "superscript",
      "sup", "title-reference", "title", "abbreviation", "acronym", "raw",
    ] {
    assert_true(role_known(name))
  }
  assert_false(role_known("not-a-role"))
  assert_false(role_known("myrole"))
  let msgs : Array[String] = []
  define_role("badrole", "no-such-base", [], msgs)
  assert_eq(msgs.length(), 1)
  let msgs2 : Array[String] = []
  define_role("generic", "", ["extra"], msgs2)
  assert_eq(msgs2.length(), 0)
  reset_roles()
}
