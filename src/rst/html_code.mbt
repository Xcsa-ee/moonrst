///|
/// 代码块的类名归一：调用方可能已附带 `literal-block`，补类名时避免重复。
fn code_block_class(classes : Array[String]) -> String {
  if classes.contains("literal-block") {
    join_classes(classes)
  } else if classes.length() == 0 {
    "literal-block"
  } else {
    join_classes(classes) + " literal-block"
  }
}

///|
fn HtmlWriter::literal_block(
  self : HtmlWriter,
  text : String,
  classes : Array[String],
) -> Unit {
  let has_lang = classes.length() > 1
  self.w("<pre class=\"" + esc_attr(code_block_class(classes)) + "\">")
  if has_lang {
    self.w("<code>")
  }
  self.w(esc(text))
  if has_lang {
    self.w("</code>")
  }
  self.w("</pre>\n")
}

///|
/// 缺陷2：`code :number-lines:` 的逐行行号。
/// docutils 的结构是 `<small class="ln">N </small><code data-lineno="N ">行</code>`，
/// 除最后一行外行尾保留换行。
fn HtmlWriter::numbered_code(
  self : HtmlWriter,
  classes : Array[String],
  lines : Array[String],
  start : Int32,
) -> Unit {
  self.w("<pre class=\"" + esc_attr(code_block_class(classes)) + "\">")
  let mut n = start
  let mut idx = 0
  for line in lines {
    let label = n.to_string() + " "
    self.w("<small class=\"ln\">" + label + "</small>")
    self.w("<code data-lineno=\"" + esc_attr(label) + "\">")
    self.w(esc(line))
    if idx + 1 < lines.length() {
      self.w("\n")
    }
    self.w("</code>")
    n = n + 1
    idx = idx + 1
  }
  self.w("</pre>\n")
}
