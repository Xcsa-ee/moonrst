///|
fn count_occurrences(s : String, pat : String) -> Int32 {
  let mut n = 0
  let mut i = 0
  while i < s.length() {
    match s[i:].find(pat) {
      Some(j) => {
        n = n + 1
        i = i + j + pat.length()
      }
      None => break
    }
  }
  n
}

///|
/// 场景 3 的最小可运行证据：parse() 返回的 Document 携带诊断消息，
/// 渲染结果里对应位置是 system-message 节点。
/// 用法：moon run examples/diagnostics [file.rst]
fn main {
  let args = @env.args()
  let path = if args.length() > 1 {
    args[1]
  } else {
    "examples/diagnostics/bad.rst"
  }
  let src = @fs.read_file_to_string(path) catch { _ => "" }
  if src == "" {
    println("cannot read \"" + path + "\"")
    return
  }
  println("input: " + path)
  let doc = @rst.parse(src)
  println("Document.messages: " + doc.messages.length().to_string())
  for i = 0; i < doc.messages.length(); i = i + 1 {
    println("  [" + (i + 1).to_string() + "] " + doc.messages[i])
  }
  let body = @rst.render_document(doc, standalone=false)
  let nodes = count_occurrences(body, "<div class=\"system-message\">")
  println("system-message nodes in body: " + nodes.to_string())
  println("body contains <table>: " + body.contains("<table").to_string())
}
