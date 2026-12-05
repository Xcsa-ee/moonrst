///|
/// F6.7 命令行入口：rst2html <in.rst> [-o out.html] [--fragment]
fn usage() -> Unit {
  println("usage: rst2html <in.rst> [-o out.html] [--fragment]")
}

///|
fn main {
  let args = @env.args()
  let mut input = ""
  let mut output = ""
  let mut fragment = false
  let mut i = 1
  while i < args.length() {
    let a = args[i]
    if a == "-o" && i + 1 < args.length() {
      output = args[i + 1]
      i = i + 2
      continue
    }
    if a == "--fragment" {
      fragment = true
      i = i + 1
      continue
    }
    if input == "" {
      input = a
    }
    i = i + 1
  }
  if input == "" {
    usage()
    return
  }
  let src = @fs.read_file_to_string(input) catch { _ => "" }
  if src == "" && !@fs.path_exists(input) {
    println("rst2html: cannot read \"" + input + "\"")
    @env.exit(1)
    return
  }
  let html = @rst.to_html(src, standalone=!fragment)
  if output == "" {
    println(html)
  } else {
    @fs.write_string_to_file(output, html) catch {
      _ => println("rst2html: cannot write \"" + output + "\"")
    }
  }
}
