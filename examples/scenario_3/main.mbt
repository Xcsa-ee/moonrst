///|
/// 场景 3（应用内即时渲染）：不启动子进程，直接调用 @rst.to_html(source, standalone=false)，
/// 并用 @rst.parse(source) 返回的 Document.messages 做错误提示。
fn main {
  let mut failed = 0
  let source =
    #|In-app preview
    #|==============
    #|
    #|Render *emphasis* and **strong** locally.
    #|
    #|- fast
    #|- no subprocess
  println("STEP 1: @rst.to_html(source, standalone=false)")
  let fragment = @rst.to_html(source, standalone=false)
  println(fragment)
  if fragment.has_prefix("<!DOCTYPE html>") {
    println("FAIL: fragment unexpectedly starts with <!DOCTYPE html>")
    failed = failed + 1
  } else if !(fragment.contains("<em>emphasis</em>") &&
    fragment.contains("<strong>strong</strong>")) {
    println("FAIL: expected inline rendering missing")
    failed = failed + 1
  } else {
    println("PASS: standalone=false returned a body-only HTML5 fragment")
  }

  println("STEP 2: @rst.parse(source).messages")
  let doc = @rst.parse(source)
  println("messages=" + doc.messages.length().to_string())
  if doc.messages.length() != 0 {
    println("FAIL: valid document produced diagnostics")
    failed = failed + 1
  } else {
    println("PASS: valid document has 0 diagnostics")
  }

  println("STEP 3: @rst.parse(bad_source) diagnostics for error hints")
  let bad = @rst.parse(".. csv-table::\n   :delim: ab\n\n   a,b\n")
  println("messages=" + bad.messages.length().to_string())
  let body = @rst.render_document(bad, standalone=false)
  let has_msg = body.contains("system-message")
  println("rendered system-message=" + has_msg.to_string())
  if bad.messages.length() == 0 || !has_msg {
    println("FAIL: bad document did not expose diagnostics")
    failed = failed + 1
  } else {
    println(
      "PASS: parse() exposes diagnostics and render_document() renders them",
    )
  }

  if failed > 0 {
    @env.exit(1)
  }
}
