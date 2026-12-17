///|
/// 场景 3 最小可运行样例：直接调用 @rst.to_html(source, standalone=false)。
fn main {
  let source =
    #|Hello
    #|=====
    #|
    #|*emphasis* and **strong**.
  let fragment = @rst.to_html(source, standalone=false)
  println("standalone=false output:")
  println(fragment)
  let full = @rst.to_html(source, standalone=true)
  println(
    "fragment is body-only: " +
    (!fragment.has_prefix("<!DOCTYPE html>")).to_string(),
  )
  println(
    "standalone starts with <!DOCTYPE html>: " +
    full.has_prefix("<!DOCTYPE html>").to_string(),
  )
}
